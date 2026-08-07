import 'dart:convert';
import 'dart:typed_data';

/// Builds App Store receipts for tests.
///
/// The point of encoding a real PKCS#7 SignedData container, rather than
/// handing the parser the attribute SET on its own, is that the parser's job is
/// mostly *navigation*: it has to walk past a version integer, a digest
/// algorithm set, a decoy content type, a certificate blob and a signer info
/// set to reach the payload. A fixture that skipped all that would agree with
/// the parser about a structure neither of them had to handle.
///
/// Layout follows Apple's documented receipt: the payload is a SET of
/// `SEQUENCE { INTEGER type, INTEGER version, OCTET STRING value }`, field 19
/// is `original_application_version` and field 3 is the *current*
/// `application_version` — deliberately different in these fixtures so a parser
/// that grabbed the wrong one would be caught.
class FakeReceipt {
  const FakeReceipt._();

  static const List<int> _signedDataOid = [
    0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x07, 0x02,
  ];
  static const List<int> _dataOid = [
    0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x07, 0x01,
  ];

  /// A receipt whose `original_application_version` is [originalAppVersion] and
  /// whose current `application_version` is always "5".
  static String base64Receipt(String originalAppVersion) {
    return base64.encode(
      _container(
        _payload([
          _attribute(2, 'com.froggyeye.byebyejob'),
          _attribute(3, '5'),
          _attribute(19, originalAppVersion),
        ]),
      ),
    );
  }

  /// A structurally valid receipt that simply does not carry field 19 — what an
  /// older or unexpected receipt format looks like from here.
  static String base64ReceiptWithoutOriginalVersion() {
    return base64.encode(
      _container(
        _payload([
          _attribute(2, 'com.froggyeye.byebyejob'),
          _attribute(3, '5'),
        ]),
      ),
    );
  }

  /// Well-formed base64 that is not DER at all.
  static String base64Garbage() =>
      base64.encode(List<int>.filled(64, 0x41));

  /// A real receipt with its tail cut off mid-element.
  static String base64Truncated() {
    final bytes = _container(_payload([_attribute(19, '4')]));
    return base64.encode(bytes.sublist(0, bytes.length ~/ 2));
  }

  static Uint8List _container(List<int> payload) {
    final encapContentInfo = _tlv(0x30, [
      ..._tlv(0x06, _dataOid),
      ..._tlv(0xA0, _tlv(0x04, payload)),
    ]);

    // Noise the walk has to get past, in the order a real receipt carries it.
    final decoyContentInfo = _tlv(0x30, [
      ..._tlv(0x06, _signedDataOid),
      ..._tlv(0x04, List<int>.filled(8, 0xEE)),
    ]);
    final digestAlgorithms = _tlv(0x31, _tlv(0x30, _tlv(0x06, const [
      0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x01, // sha-256
    ])));
    final certificates = _tlv(0xA0, List<int>.filled(200, 0xAB));
    final signerInfos = _tlv(0x31, _tlv(0x30, _tlv(0x02, const [0x01])));

    final signedData = _tlv(0x30, [
      ..._tlv(0x02, const [0x01]), // version
      ...digestAlgorithms,
      ...decoyContentInfo,
      ...encapContentInfo,
      ...certificates,
      ...signerInfos,
    ]);

    return _tlv(0x30, [
      ..._tlv(0x06, _signedDataOid),
      ..._tlv(0xA0, signedData),
    ]);
  }

  static List<int> _payload(List<List<int>> attributes) =>
      _tlv(0x31, attributes.expand((a) => a).toList());

  static List<int> _attribute(int type, String value) {
    return _tlv(0x30, [
      ..._tlv(0x02, _integerBytes(type)),
      ..._tlv(0x02, const [0x01]), // attribute version
      ..._tlv(0x04, _tlv(0x0C, utf8.encode(value))),
    ]);
  }

  static List<int> _integerBytes(int value) {
    if (value == 0) return const [0x00];
    final out = <int>[];
    var n = value;
    while (n > 0) {
      out.insert(0, n & 0xFF);
      n >>= 8;
    }
    // DER integers are signed; a leading high bit needs a zero pad.
    if (out.first & 0x80 != 0) out.insert(0, 0x00);
    return out;
  }

  static Uint8List _tlv(int tag, List<int> content) {
    final out = <int>[tag];
    final length = content.length;
    if (length < 0x80) {
      out.add(length);
    } else {
      final lengthBytes = <int>[];
      var n = length;
      while (n > 0) {
        lengthBytes.insert(0, n & 0xFF);
        n >>= 8;
      }
      out.add(0x80 | lengthBytes.length);
      out.addAll(lengthBytes);
    }
    out.addAll(content);
    return Uint8List.fromList(out);
  }
}
