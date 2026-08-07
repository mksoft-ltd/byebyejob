// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculation_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CalculationResultImpl _$$CalculationResultImplFromJson(
  Map<String, dynamic> json,
) => _$CalculationResultImpl(
  country: $enumDecode(_$CountryEnumMap, json['country']),
  calculatedAt: DateTime.parse(json['calculatedAt'] as String),
  lineItems: (json['lineItems'] as List<dynamic>)
      .map((e) => CalculationLineItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalAmount: (json['totalAmount'] as num).toDouble(),
  taxFreeAmount: (json['taxFreeAmount'] as num).toDouble(),
  taxableAmount: (json['taxableAmount'] as num).toDouble(),
  estimatedTax: (json['estimatedTax'] as num?)?.toDouble() ?? 0,
  netAmount: (json['netAmount'] as num?)?.toDouble() ?? 0,
  statutoryRedundancyAmount:
      (json['statutoryRedundancyAmount'] as num?)?.toDouble() ?? 0,
  enhancedRedundancyAmount:
      (json['enhancedRedundancyAmount'] as num?)?.toDouble() ?? 0,
  hasEnhancedComparison: json['hasEnhancedComparison'] as bool? ?? false,
  taxBreakdown: json['taxBreakdown'] == null
      ? null
      : TaxBreakdown.fromJson(json['taxBreakdown'] as Map<String, dynamic>),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$$CalculationResultImplToJson(
  _$CalculationResultImpl instance,
) => <String, dynamic>{
  'country': _$CountryEnumMap[instance.country]!,
  'calculatedAt': instance.calculatedAt.toIso8601String(),
  'lineItems': instance.lineItems,
  'totalAmount': instance.totalAmount,
  'taxFreeAmount': instance.taxFreeAmount,
  'taxableAmount': instance.taxableAmount,
  'estimatedTax': instance.estimatedTax,
  'netAmount': instance.netAmount,
  'statutoryRedundancyAmount': instance.statutoryRedundancyAmount,
  'enhancedRedundancyAmount': instance.enhancedRedundancyAmount,
  'hasEnhancedComparison': instance.hasEnhancedComparison,
  'taxBreakdown': instance.taxBreakdown,
  'notes': instance.notes,
};

const _$CountryEnumMap = {Country.uk: 'uk', Country.us: 'us'};

_$TaxBreakdownImpl _$$TaxBreakdownImplFromJson(Map<String, dynamic> json) =>
    _$TaxBreakdownImpl(
      incomeToDate: (json['incomeToDate'] as num).toDouble(),
      redundancyTaxable: (json['redundancyTaxable'] as num).toDouble(),
      totalTaxableIncome: (json['totalTaxableIncome'] as num).toDouble(),
      personalAllowance: (json['personalAllowance'] as num).toDouble(),
      taxAtBasicRate: (json['taxAtBasicRate'] as num).toDouble(),
      taxAtHigherRate: (json['taxAtHigherRate'] as num).toDouble(),
      taxAtAdditionalRate: (json['taxAtAdditionalRate'] as num).toDouble(),
      totalIncomeTax: (json['totalIncomeTax'] as num).toDouble(),
      nationalInsurance: (json['nationalInsurance'] as num).toDouble(),
      totalDeductions: (json['totalDeductions'] as num).toDouble(),
      incomeInBasicBand: (json['incomeInBasicBand'] as num?)?.toDouble() ?? 0,
      incomeInHigherBand: (json['incomeInHigherBand'] as num?)?.toDouble() ?? 0,
      incomeInAdditionalBand:
          (json['incomeInAdditionalBand'] as num?)?.toDouble() ?? 0,
      socialSecurityTax: (json['socialSecurityTax'] as num?)?.toDouble() ?? 0,
      medicareTax: (json['medicareTax'] as num?)?.toDouble() ?? 0,
      standardDeduction: (json['standardDeduction'] as num?)?.toDouble() ?? 0,
      taxByBracket:
          (json['taxByBracket'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [],
      incomeByBracket:
          (json['incomeByBracket'] as List<dynamic>?)
              ?.map((e) => (e as num).toDouble())
              .toList() ??
          const [],
      filingStatus: json['filingStatus'] as String? ?? '',
    );

Map<String, dynamic> _$$TaxBreakdownImplToJson(_$TaxBreakdownImpl instance) =>
    <String, dynamic>{
      'incomeToDate': instance.incomeToDate,
      'redundancyTaxable': instance.redundancyTaxable,
      'totalTaxableIncome': instance.totalTaxableIncome,
      'personalAllowance': instance.personalAllowance,
      'taxAtBasicRate': instance.taxAtBasicRate,
      'taxAtHigherRate': instance.taxAtHigherRate,
      'taxAtAdditionalRate': instance.taxAtAdditionalRate,
      'totalIncomeTax': instance.totalIncomeTax,
      'nationalInsurance': instance.nationalInsurance,
      'totalDeductions': instance.totalDeductions,
      'incomeInBasicBand': instance.incomeInBasicBand,
      'incomeInHigherBand': instance.incomeInHigherBand,
      'incomeInAdditionalBand': instance.incomeInAdditionalBand,
      'socialSecurityTax': instance.socialSecurityTax,
      'medicareTax': instance.medicareTax,
      'standardDeduction': instance.standardDeduction,
      'taxByBracket': instance.taxByBracket,
      'incomeByBracket': instance.incomeByBracket,
      'filingStatus': instance.filingStatus,
    };

_$CalculationLineItemImpl _$$CalculationLineItemImplFromJson(
  Map<String, dynamic> json,
) => _$CalculationLineItemImpl(
  label: json['label'] as String,
  amount: (json['amount'] as num).toDouble(),
  description: json['description'] as String,
  isTaxFree: json['isTaxFree'] as bool? ?? false,
  formula: json['formula'] as String?,
  sourceUrl: json['sourceUrl'] as String?,
);

Map<String, dynamic> _$$CalculationLineItemImplToJson(
  _$CalculationLineItemImpl instance,
) => <String, dynamic>{
  'label': instance.label,
  'amount': instance.amount,
  'description': instance.description,
  'isTaxFree': instance.isTaxFree,
  'formula': instance.formula,
  'sourceUrl': instance.sourceUrl,
};
