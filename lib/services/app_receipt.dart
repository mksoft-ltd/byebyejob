import 'dart:convert';
import 'dart:typed_data';

/// Reads the one field this app needs out of an App Store receipt: the version
/// of ByeByeJob the user originally downloaded.
///
/// The receipt is a PKCS#7 SignedData container whose payload is a DER SET of
/// `(type, version, value)` attributes. Field 19 is
/// `original_application_version`, and **on iOS that is `CFBundleVersion` — the
/// build number — not `CFBundleShortVersionString`.** So a user who first
/// downloaded 1.0.0+4 has "4" here, forever, across every later update.
///
/// **The signature is deliberately not verified.** Verifying it means shipping
/// Apple's root, an X.509 chain walk and a PKCS#7 digest check, and the thing
/// being protected is a £4.99 unlock that the user in question has already
/// paid for once. A forged receipt buys an attacker the same thing sideloading
/// already would. Everything here is therefore a *parse*, and every failure
/// path returns null so the caller simply does not grant.
class AppReceipt {
  const AppReceipt._();

  /// `original_application_version`.
  static const int _originalAppVersionField = 19;

  /// DER content bytes of the OID `1.2.840.113549.1.7.1` (PKCS#7 `data`), which
  /// tags the encapsulated content holding the receipt payload.
  static const List<int> _pkcs7DataOid = [
    0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x07, 0x01,
  ];

  /// The `original_application_version` string, or null if the receipt is
  /// absent, truncated, not a receipt, or simply does not carry the field.
  static String? originalAppVersionFromBase64(String base64Receipt) {
    Uint8List bytes;
    try {
      bytes = base64.decode(base64Receipt.trim());
    } on FormatException {
      return null;
    }
    return _originalAppVersion(bytes);
  }

  /// The build number [originalAppVersionFromBase64] should be compared on, or
  /// null if the string is not one this app could ever have shipped.
  ///
  /// **Only a bare integer counts.** ByeByeJob's `CFBundleVersion` is
  /// `$(FLUTTER_BUILD_NUMBER)`, which is the integer after the `+` in
  /// `pubspec.yaml` — it has only ever been `4` and now `5`. So a dotted value
  /// is never a real ByeByeJob build, and taking its leading component would
  /// be reading a number this app never had.
  ///
  /// That distinction is load-bearing rather than pedantic. **The StoreKit
  /// sandbox reports `"1.0"` for every receipt**, including App Review's own.
  /// Reading that as build 1 would grant Pro to the reviewer, hide the buy
  /// button, and leave them unable to exercise the in-app purchase the review
  /// notes ask them to test — a Guideline 2.1 rejection. Refusing dotted values
  /// costs the real buyer nothing, because their receipt says `"4"`.
  static int? buildNumberOf(String originalAppVersion) {
    final value = int.tryParse(originalAppVersion.trim());
    if (value == null || value < 0) return null;
    return value;
  }

  static String? _originalAppVersion(Uint8List bytes) {
    final payload = _receiptPayload(bytes);
    if (payload == null) return null;

    // The payload is a SET OF SEQUENCE { INTEGER type, INTEGER version,
    // OCTET STRING value }.
    if (payload.tag != _Der.set) return null;
    for (final attribute in _Der.children(bytes, payload)) {
      if (attribute.tag != _Der.sequence) continue;
      final parts = _Der.children(bytes, attribute).toList();
      if (parts.length < 3) continue;
      if (parts[0].tag != _Der.integer || parts[2].tag != _Der.octetString) {
        continue;
      }
      if (_Der.readInt(bytes, parts[0]) != _originalAppVersionField) continue;

      // The value octets are themselves DER — a UTF8String for this field.
      final inner = _Der.read(bytes, parts[2].start, parts[2].end);
      if (inner == null || inner.tag != _Der.utf8String) return null;
      try {
        return utf8.decode(bytes.sublist(inner.start, inner.end));
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  /// Walks ContentInfo → SignedData → encapContentInfo → the OCTET STRING that
  /// holds the receipt attributes.
  static _Element? _receiptPayload(Uint8List bytes) {
    final contentInfo = _Der.read(bytes, 0, bytes.length);
    if (contentInfo == null || contentInfo.tag != _Der.sequence) return null;

    // ContentInfo = { OID signedData, [0] EXPLICIT SignedData }.
    final signedDataHolder = _Der.firstChildWithTag(
      bytes,
      contentInfo,
      _Der.contextConstructed0,
    );
    if (signedDataHolder == null) return null;

    final signedData = _Der.firstChildWithTag(
      bytes,
      signedDataHolder,
      _Der.sequence,
    );
    if (signedData == null) return null;

    // SignedData holds several SEQUENCEs; the encapsulated content is the one
    // whose first child is the PKCS#7 `data` OID. Searching for it by content
    // rather than by position keeps this working if Apple ever adds a field.
    for (final child in _Der.children(bytes, signedData)) {
      if (child.tag != _Der.sequence) continue;
      final parts = _Der.children(bytes, child).toList();
      if (parts.isEmpty || parts.first.tag != _Der.objectIdentifier) continue;
      if (!_Der.contentEquals(bytes, parts.first, _pkcs7DataOid)) continue;

      final holder = parts.length > 1 &&
              parts[1].tag == _Der.contextConstructed0
          ? parts[1]
          : null;
      if (holder == null) return null;

      final octets = _Der.firstChildWithTag(bytes, holder, _Der.octetString);
      if (octets == null) return null;
      return _Der.read(bytes, octets.start, octets.end);
    }
    return null;
  }
}

/// One DER element: its tag, and where its *content* sits in the buffer.
class _Element {
  const _Element(this.tag, this.start, this.end);

  final int tag;

  /// Offset of the first content byte.
  final int start;

  /// Offset one past the last content byte.
  final int end;
}

/// Just enough DER to walk a receipt. Every method returns null rather than
/// throwing, because the input is a file this app did not write.
class _Der {
  const _Der._();

  static const int integer = 0x02;
  static const int octetString = 0x04;
  static const int objectIdentifier = 0x06;
  static const int utf8String = 0x0C;
  static const int sequence = 0x30;
  static const int set = 0x31;
  static const int contextConstructed0 = 0xA0;

  /// Reads the element starting at [offset], refusing anything this parser
  /// cannot represent: high-tag-number form, indefinite length, a length that
  /// would not fit in an int, or a length that runs past [limit].
  static _Element? read(Uint8List bytes, int offset, int limit) {
    if (offset + 2 > limit) return null;
    final tag = bytes[offset];
    if (tag & 0x1F == 0x1F) return null;

    var cursor = offset + 1;
    final first = bytes[cursor++];
    int length;
    if (first < 0x80) {
      length = first;
    } else {
      final count = first & 0x7F;
      // 0 is indefinite length, which DER forbids; more than 4 bytes is a
      // length no receipt has and this parser will not size a buffer for.
      if (count == 0 || count > 4) return null;
      if (cursor + count > limit) return null;
      length = 0;
      for (var i = 0; i < count; i++) {
        length = (length << 8) | bytes[cursor++];
      }
    }
    final end = cursor + length;
    if (end > limit || end < cursor) return null;
    return _Element(tag, cursor, end);
  }

  /// The elements directly inside [parent].
  static Iterable<_Element> children(Uint8List bytes, _Element parent) sync* {
    var offset = parent.start;
    while (offset < parent.end) {
      final child = read(bytes, offset, parent.end);
      if (child == null) return;
      yield child;
      // A zero-length element would leave the cursor where it was and spin
      // forever; the header is at least two bytes, so this always advances.
      offset = child.end;
    }
  }

  static _Element? firstChildWithTag(
    Uint8List bytes,
    _Element parent,
    int tag,
  ) {
    for (final child in children(bytes, parent)) {
      if (child.tag == tag) return child;
    }
    return null;
  }

  /// Small non-negative INTEGERs only — receipt field ids are all under 100.
  static int? readInt(Uint8List bytes, _Element element) {
    final length = element.end - element.start;
    if (length == 0 || length > 4) return null;
    if (bytes[element.start] & 0x80 != 0) return null; // negative
    var value = 0;
    for (var i = element.start; i < element.end; i++) {
      value = (value << 8) | bytes[i];
    }
    return value;
  }

  static bool contentEquals(
    Uint8List bytes,
    _Element element,
    List<int> expected,
  ) {
    if (element.end - element.start != expected.length) return false;
    for (var i = 0; i < expected.length; i++) {
      if (bytes[element.start + i] != expected[i]) return false;
    }
    return true;
  }
}
