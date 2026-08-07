// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReminderImpl _$$ReminderImplFromJson(Map<String, dynamic> json) =>
    _$ReminderImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      type: $enumDecode(_$ReminderTypeEnumMap, json['type']),
      dueDate: DateTime.parse(json['dueDate'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
      notificationEnabled: json['notificationEnabled'] as bool? ?? true,
    );

Map<String, dynamic> _$$ReminderImplToJson(_$ReminderImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'type': _$ReminderTypeEnumMap[instance.type]!,
      'dueDate': instance.dueDate.toIso8601String(),
      'isCompleted': instance.isCompleted,
      'notificationEnabled': instance.notificationEnabled,
    };

const _$ReminderTypeEnumMap = {
  ReminderType.consultationDeadline: 'consultationDeadline',
  ReminderType.noticePeriodEnd: 'noticePeriodEnd',
  ReminderType.settlementDeadline: 'settlementDeadline',
  ReminderType.benefitEndDate: 'benefitEndDate',
  ReminderType.custom: 'custom',
};
