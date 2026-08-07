import 'package:freezed_annotation/freezed_annotation.dart';
import 'country.dart';

part 'calculation_result.freezed.dart';
part 'calculation_result.g.dart';

@freezed
class CalculationResult with _$CalculationResult {
  const factory CalculationResult({
    required Country country,
    required DateTime calculatedAt,
    required List<CalculationLineItem> lineItems,
    required double totalAmount,
    required double taxFreeAmount,
    required double taxableAmount,
    @Default(0) double estimatedTax,
    @Default(0) double netAmount,
    // Comparison fields (for enhanced vs statutory)
    @Default(0) double statutoryRedundancyAmount,
    @Default(0) double enhancedRedundancyAmount,
    @Default(false) bool hasEnhancedComparison,
    // Detailed tax breakdown
    TaxBreakdown? taxBreakdown,
    String? notes,
  }) = _CalculationResult;

  factory CalculationResult.fromJson(Map<String, dynamic> json) =>
      _$CalculationResultFromJson(json);
}

@freezed
class TaxBreakdown with _$TaxBreakdown {
  const factory TaxBreakdown({
    required double incomeToDate,
    required double redundancyTaxable,
    required double totalTaxableIncome,
    required double personalAllowance,
    required double taxAtBasicRate,
    required double taxAtHigherRate,
    required double taxAtAdditionalRate,
    required double totalIncomeTax,
    required double nationalInsurance,
    required double totalDeductions,
    // Income bands breakdown (UK uses 3 bands)
    @Default(0) double incomeInBasicBand,
    @Default(0) double incomeInHigherBand,
    @Default(0) double incomeInAdditionalBand,
    // US specific fields
    @Default(0) double socialSecurityTax,
    @Default(0) double medicareTax,
    @Default(0) double standardDeduction,
    // US tax bracket breakdown (up to 7 brackets)
    @Default([]) List<double> taxByBracket,
    @Default([]) List<double> incomeByBracket,
    @Default('') String filingStatus,
  }) = _TaxBreakdown;

  factory TaxBreakdown.fromJson(Map<String, dynamic> json) =>
      _$TaxBreakdownFromJson(json);
}

@freezed
class CalculationLineItem with _$CalculationLineItem {
  const factory CalculationLineItem({
    required String label,
    required double amount,
    required String description,
    @Default(false) bool isTaxFree,
    String? formula,
    String? sourceUrl,
  }) = _CalculationLineItem;

  factory CalculationLineItem.fromJson(Map<String, dynamic> json) =>
      _$CalculationLineItemFromJson(json);
}
