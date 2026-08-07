// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StoredDocumentImpl _$$StoredDocumentImplFromJson(Map<String, dynamic> json) =>
    _$StoredDocumentImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      type: $enumDecode(_$DocumentTypeEnumMap, json['type']),
      storedFileName: json['storedFileName'] as String,
      uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      notes: json['notes'] as String?,
      eventDate: json['eventDate'] == null
          ? null
          : DateTime.parse(json['eventDate'] as String),
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
    );

Map<String, dynamic> _$$StoredDocumentImplToJson(
  _$StoredDocumentImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': _$DocumentTypeEnumMap[instance.type]!,
  'storedFileName': instance.storedFileName,
  'uploadedAt': instance.uploadedAt.toIso8601String(),
  'notes': instance.notes,
  'eventDate': instance.eventDate?.toIso8601String(),
  'tags': instance.tags,
};

const _$DocumentTypeEnumMap = {
  DocumentType.contract: 'contract',
  DocumentType.redundancyLetter: 'redundancyLetter',
  DocumentType.settlementAgreement: 'settlementAgreement',
  DocumentType.severanceOffer: 'severanceOffer',
  DocumentType.consultationNotes: 'consultationNotes',
  DocumentType.other: 'other',
};
