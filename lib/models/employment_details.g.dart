// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employment_details.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$EmploymentDetailsImpl _$$EmploymentDetailsImplFromJson(
  Map<String, dynamic> json,
) => _$EmploymentDetailsImpl(
  country: $enumDecode(_$CountryEnumMap, json['country']),
  startDate: DateTime.parse(json['startDate'] as String),
  annualSalary: (json['annualSalary'] as num).toDouble(),
  weeklyPay: (json['weeklyPay'] as num).toDouble(),
  accruedHolidayDays: (json['accruedHolidayDays'] as num?)?.toDouble() ?? 0,
  contractualNoticeDays: (json['contractualNoticeDays'] as num?)?.toInt() ?? 0,
  dateOfBirth: json['dateOfBirth'] == null
      ? null
      : DateTime.parse(json['dateOfBirth'] as String),
  redundancyDate: json['redundancyDate'] == null
      ? null
      : DateTime.parse(json['redundancyDate'] as String),
  unusedPTODays: (json['unusedPTODays'] as num?)?.toDouble() ?? 0,
  pendingBonus: (json['pendingBonus'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$$EmploymentDetailsImplToJson(
  _$EmploymentDetailsImpl instance,
) => <String, dynamic>{
  'country': _$CountryEnumMap[instance.country]!,
  'startDate': instance.startDate.toIso8601String(),
  'annualSalary': instance.annualSalary,
  'weeklyPay': instance.weeklyPay,
  'accruedHolidayDays': instance.accruedHolidayDays,
  'contractualNoticeDays': instance.contractualNoticeDays,
  'dateOfBirth': instance.dateOfBirth?.toIso8601String(),
  'redundancyDate': instance.redundancyDate?.toIso8601String(),
  'unusedPTODays': instance.unusedPTODays,
  'pendingBonus': instance.pendingBonus,
};

const _$CountryEnumMap = {Country.uk: 'uk', Country.us: 'us'};
