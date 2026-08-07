// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checklist_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChecklistItemImpl _$$ChecklistItemImplFromJson(Map<String, dynamic> json) =>
    _$ChecklistItemImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      stage: $enumDecode(_$ChecklistStageEnumMap, json['stage']),
      isCompleted: json['isCompleted'] as bool? ?? false,
      deadline: json['deadline'] == null
          ? null
          : DateTime.parse(json['deadline'] as String),
      sourceUrl: json['sourceUrl'] as String?,
      tips:
          (json['tips'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const [],
    );

Map<String, dynamic> _$$ChecklistItemImplToJson(_$ChecklistItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'stage': _$ChecklistStageEnumMap[instance.stage]!,
      'isCompleted': instance.isCompleted,
      'deadline': instance.deadline?.toIso8601String(),
      'sourceUrl': instance.sourceUrl,
      'tips': instance.tips,
    };

const _$ChecklistStageEnumMap = {
  ChecklistStage.atRisk: 'atRisk',
  ChecklistStage.consultation: 'consultation',
  ChecklistStage.noticeReceived: 'noticeReceived',
  ChecklistStage.postExit: 'postExit',
};
