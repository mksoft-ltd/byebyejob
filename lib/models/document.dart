import 'package:freezed_annotation/freezed_annotation.dart';

part 'document.freezed.dart';
part 'document.g.dart';

enum DocumentType {
  contract('Employment Contract'),
  redundancyLetter('Redundancy Letter'),
  settlementAgreement('Settlement Agreement'),
  severanceOffer('Severance Offer'),
  consultationNotes('Consultation Notes'),
  other('Other Document');

  const DocumentType(this.displayName);
  final String displayName;
}

@freezed
class StoredDocument with _$StoredDocument {
  const factory StoredDocument({
    required String id,

    /// What the user sees: the file's original name when they attached it.
    required String name,
    required DocumentType type,

    /// The file's name inside the app's own documents directory, never an
    /// absolute path — see `DocumentStore` for why the container path is
    /// resolved fresh at launch instead of being stored.
    required String storedFileName,
    required DateTime uploadedAt,
    String? notes,
    DateTime? eventDate,
    @Default([]) List<String> tags,
  }) = _StoredDocument;

  factory StoredDocument.fromJson(Map<String, dynamic> json) =>
      _$StoredDocumentFromJson(json);
}
