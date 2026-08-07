// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calculation_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

CalculationResult _$CalculationResultFromJson(Map<String, dynamic> json) {
  return _CalculationResult.fromJson(json);
}

/// @nodoc
mixin _$CalculationResult {
  Country get country => throw _privateConstructorUsedError;
  DateTime get calculatedAt => throw _privateConstructorUsedError;
  List<CalculationLineItem> get lineItems => throw _privateConstructorUsedError;
  double get totalAmount => throw _privateConstructorUsedError;
  double get taxFreeAmount => throw _privateConstructorUsedError;
  double get taxableAmount => throw _privateConstructorUsedError;
  double get estimatedTax => throw _privateConstructorUsedError;
  double get netAmount =>
      throw _privateConstructorUsedError; // Comparison fields (for enhanced vs statutory)
  double get statutoryRedundancyAmount => throw _privateConstructorUsedError;
  double get enhancedRedundancyAmount => throw _privateConstructorUsedError;
  bool get hasEnhancedComparison =>
      throw _privateConstructorUsedError; // Detailed tax breakdown
  TaxBreakdown? get taxBreakdown => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  /// Serializes this CalculationResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CalculationResultCopyWith<CalculationResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CalculationResultCopyWith<$Res> {
  factory $CalculationResultCopyWith(
    CalculationResult value,
    $Res Function(CalculationResult) then,
  ) = _$CalculationResultCopyWithImpl<$Res, CalculationResult>;
  @useResult
  $Res call({
    Country country,
    DateTime calculatedAt,
    List<CalculationLineItem> lineItems,
    double totalAmount,
    double taxFreeAmount,
    double taxableAmount,
    double estimatedTax,
    double netAmount,
    double statutoryRedundancyAmount,
    double enhancedRedundancyAmount,
    bool hasEnhancedComparison,
    TaxBreakdown? taxBreakdown,
    String? notes,
  });

  $TaxBreakdownCopyWith<$Res>? get taxBreakdown;
}

/// @nodoc
class _$CalculationResultCopyWithImpl<$Res, $Val extends CalculationResult>
    implements $CalculationResultCopyWith<$Res> {
  _$CalculationResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? country = null,
    Object? calculatedAt = null,
    Object? lineItems = null,
    Object? totalAmount = null,
    Object? taxFreeAmount = null,
    Object? taxableAmount = null,
    Object? estimatedTax = null,
    Object? netAmount = null,
    Object? statutoryRedundancyAmount = null,
    Object? enhancedRedundancyAmount = null,
    Object? hasEnhancedComparison = null,
    Object? taxBreakdown = freezed,
    Object? notes = freezed,
  }) {
    return _then(
      _value.copyWith(
            country: null == country
                ? _value.country
                : country // ignore: cast_nullable_to_non_nullable
                      as Country,
            calculatedAt: null == calculatedAt
                ? _value.calculatedAt
                : calculatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            lineItems: null == lineItems
                ? _value.lineItems
                : lineItems // ignore: cast_nullable_to_non_nullable
                      as List<CalculationLineItem>,
            totalAmount: null == totalAmount
                ? _value.totalAmount
                : totalAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            taxFreeAmount: null == taxFreeAmount
                ? _value.taxFreeAmount
                : taxFreeAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            taxableAmount: null == taxableAmount
                ? _value.taxableAmount
                : taxableAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            estimatedTax: null == estimatedTax
                ? _value.estimatedTax
                : estimatedTax // ignore: cast_nullable_to_non_nullable
                      as double,
            netAmount: null == netAmount
                ? _value.netAmount
                : netAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            statutoryRedundancyAmount: null == statutoryRedundancyAmount
                ? _value.statutoryRedundancyAmount
                : statutoryRedundancyAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            enhancedRedundancyAmount: null == enhancedRedundancyAmount
                ? _value.enhancedRedundancyAmount
                : enhancedRedundancyAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            hasEnhancedComparison: null == hasEnhancedComparison
                ? _value.hasEnhancedComparison
                : hasEnhancedComparison // ignore: cast_nullable_to_non_nullable
                      as bool,
            taxBreakdown: freezed == taxBreakdown
                ? _value.taxBreakdown
                : taxBreakdown // ignore: cast_nullable_to_non_nullable
                      as TaxBreakdown?,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }

  /// Create a copy of CalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TaxBreakdownCopyWith<$Res>? get taxBreakdown {
    if (_value.taxBreakdown == null) {
      return null;
    }

    return $TaxBreakdownCopyWith<$Res>(_value.taxBreakdown!, (value) {
      return _then(_value.copyWith(taxBreakdown: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CalculationResultImplCopyWith<$Res>
    implements $CalculationResultCopyWith<$Res> {
  factory _$$CalculationResultImplCopyWith(
    _$CalculationResultImpl value,
    $Res Function(_$CalculationResultImpl) then,
  ) = __$$CalculationResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    Country country,
    DateTime calculatedAt,
    List<CalculationLineItem> lineItems,
    double totalAmount,
    double taxFreeAmount,
    double taxableAmount,
    double estimatedTax,
    double netAmount,
    double statutoryRedundancyAmount,
    double enhancedRedundancyAmount,
    bool hasEnhancedComparison,
    TaxBreakdown? taxBreakdown,
    String? notes,
  });

  @override
  $TaxBreakdownCopyWith<$Res>? get taxBreakdown;
}

/// @nodoc
class __$$CalculationResultImplCopyWithImpl<$Res>
    extends _$CalculationResultCopyWithImpl<$Res, _$CalculationResultImpl>
    implements _$$CalculationResultImplCopyWith<$Res> {
  __$$CalculationResultImplCopyWithImpl(
    _$CalculationResultImpl _value,
    $Res Function(_$CalculationResultImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? country = null,
    Object? calculatedAt = null,
    Object? lineItems = null,
    Object? totalAmount = null,
    Object? taxFreeAmount = null,
    Object? taxableAmount = null,
    Object? estimatedTax = null,
    Object? netAmount = null,
    Object? statutoryRedundancyAmount = null,
    Object? enhancedRedundancyAmount = null,
    Object? hasEnhancedComparison = null,
    Object? taxBreakdown = freezed,
    Object? notes = freezed,
  }) {
    return _then(
      _$CalculationResultImpl(
        country: null == country
            ? _value.country
            : country // ignore: cast_nullable_to_non_nullable
                  as Country,
        calculatedAt: null == calculatedAt
            ? _value.calculatedAt
            : calculatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lineItems: null == lineItems
            ? _value._lineItems
            : lineItems // ignore: cast_nullable_to_non_nullable
                  as List<CalculationLineItem>,
        totalAmount: null == totalAmount
            ? _value.totalAmount
            : totalAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        taxFreeAmount: null == taxFreeAmount
            ? _value.taxFreeAmount
            : taxFreeAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        taxableAmount: null == taxableAmount
            ? _value.taxableAmount
            : taxableAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        estimatedTax: null == estimatedTax
            ? _value.estimatedTax
            : estimatedTax // ignore: cast_nullable_to_non_nullable
                  as double,
        netAmount: null == netAmount
            ? _value.netAmount
            : netAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        statutoryRedundancyAmount: null == statutoryRedundancyAmount
            ? _value.statutoryRedundancyAmount
            : statutoryRedundancyAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        enhancedRedundancyAmount: null == enhancedRedundancyAmount
            ? _value.enhancedRedundancyAmount
            : enhancedRedundancyAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        hasEnhancedComparison: null == hasEnhancedComparison
            ? _value.hasEnhancedComparison
            : hasEnhancedComparison // ignore: cast_nullable_to_non_nullable
                  as bool,
        taxBreakdown: freezed == taxBreakdown
            ? _value.taxBreakdown
            : taxBreakdown // ignore: cast_nullable_to_non_nullable
                  as TaxBreakdown?,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CalculationResultImpl implements _CalculationResult {
  const _$CalculationResultImpl({
    required this.country,
    required this.calculatedAt,
    required final List<CalculationLineItem> lineItems,
    required this.totalAmount,
    required this.taxFreeAmount,
    required this.taxableAmount,
    this.estimatedTax = 0,
    this.netAmount = 0,
    this.statutoryRedundancyAmount = 0,
    this.enhancedRedundancyAmount = 0,
    this.hasEnhancedComparison = false,
    this.taxBreakdown,
    this.notes,
  }) : _lineItems = lineItems;

  factory _$CalculationResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$CalculationResultImplFromJson(json);

  @override
  final Country country;
  @override
  final DateTime calculatedAt;
  final List<CalculationLineItem> _lineItems;
  @override
  List<CalculationLineItem> get lineItems {
    if (_lineItems is EqualUnmodifiableListView) return _lineItems;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_lineItems);
  }

  @override
  final double totalAmount;
  @override
  final double taxFreeAmount;
  @override
  final double taxableAmount;
  @override
  @JsonKey()
  final double estimatedTax;
  @override
  @JsonKey()
  final double netAmount;
  // Comparison fields (for enhanced vs statutory)
  @override
  @JsonKey()
  final double statutoryRedundancyAmount;
  @override
  @JsonKey()
  final double enhancedRedundancyAmount;
  @override
  @JsonKey()
  final bool hasEnhancedComparison;
  // Detailed tax breakdown
  @override
  final TaxBreakdown? taxBreakdown;
  @override
  final String? notes;

  @override
  String toString() {
    return 'CalculationResult(country: $country, calculatedAt: $calculatedAt, lineItems: $lineItems, totalAmount: $totalAmount, taxFreeAmount: $taxFreeAmount, taxableAmount: $taxableAmount, estimatedTax: $estimatedTax, netAmount: $netAmount, statutoryRedundancyAmount: $statutoryRedundancyAmount, enhancedRedundancyAmount: $enhancedRedundancyAmount, hasEnhancedComparison: $hasEnhancedComparison, taxBreakdown: $taxBreakdown, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CalculationResultImpl &&
            (identical(other.country, country) || other.country == country) &&
            (identical(other.calculatedAt, calculatedAt) ||
                other.calculatedAt == calculatedAt) &&
            const DeepCollectionEquality().equals(
              other._lineItems,
              _lineItems,
            ) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.taxFreeAmount, taxFreeAmount) ||
                other.taxFreeAmount == taxFreeAmount) &&
            (identical(other.taxableAmount, taxableAmount) ||
                other.taxableAmount == taxableAmount) &&
            (identical(other.estimatedTax, estimatedTax) ||
                other.estimatedTax == estimatedTax) &&
            (identical(other.netAmount, netAmount) ||
                other.netAmount == netAmount) &&
            (identical(
                  other.statutoryRedundancyAmount,
                  statutoryRedundancyAmount,
                ) ||
                other.statutoryRedundancyAmount == statutoryRedundancyAmount) &&
            (identical(
                  other.enhancedRedundancyAmount,
                  enhancedRedundancyAmount,
                ) ||
                other.enhancedRedundancyAmount == enhancedRedundancyAmount) &&
            (identical(other.hasEnhancedComparison, hasEnhancedComparison) ||
                other.hasEnhancedComparison == hasEnhancedComparison) &&
            (identical(other.taxBreakdown, taxBreakdown) ||
                other.taxBreakdown == taxBreakdown) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    country,
    calculatedAt,
    const DeepCollectionEquality().hash(_lineItems),
    totalAmount,
    taxFreeAmount,
    taxableAmount,
    estimatedTax,
    netAmount,
    statutoryRedundancyAmount,
    enhancedRedundancyAmount,
    hasEnhancedComparison,
    taxBreakdown,
    notes,
  );

  /// Create a copy of CalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CalculationResultImplCopyWith<_$CalculationResultImpl> get copyWith =>
      __$$CalculationResultImplCopyWithImpl<_$CalculationResultImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CalculationResultImplToJson(this);
  }
}

abstract class _CalculationResult implements CalculationResult {
  const factory _CalculationResult({
    required final Country country,
    required final DateTime calculatedAt,
    required final List<CalculationLineItem> lineItems,
    required final double totalAmount,
    required final double taxFreeAmount,
    required final double taxableAmount,
    final double estimatedTax,
    final double netAmount,
    final double statutoryRedundancyAmount,
    final double enhancedRedundancyAmount,
    final bool hasEnhancedComparison,
    final TaxBreakdown? taxBreakdown,
    final String? notes,
  }) = _$CalculationResultImpl;

  factory _CalculationResult.fromJson(Map<String, dynamic> json) =
      _$CalculationResultImpl.fromJson;

  @override
  Country get country;
  @override
  DateTime get calculatedAt;
  @override
  List<CalculationLineItem> get lineItems;
  @override
  double get totalAmount;
  @override
  double get taxFreeAmount;
  @override
  double get taxableAmount;
  @override
  double get estimatedTax;
  @override
  double get netAmount; // Comparison fields (for enhanced vs statutory)
  @override
  double get statutoryRedundancyAmount;
  @override
  double get enhancedRedundancyAmount;
  @override
  bool get hasEnhancedComparison; // Detailed tax breakdown
  @override
  TaxBreakdown? get taxBreakdown;
  @override
  String? get notes;

  /// Create a copy of CalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CalculationResultImplCopyWith<_$CalculationResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaxBreakdown _$TaxBreakdownFromJson(Map<String, dynamic> json) {
  return _TaxBreakdown.fromJson(json);
}

/// @nodoc
mixin _$TaxBreakdown {
  double get incomeToDate => throw _privateConstructorUsedError;
  double get redundancyTaxable => throw _privateConstructorUsedError;
  double get totalTaxableIncome => throw _privateConstructorUsedError;
  double get personalAllowance => throw _privateConstructorUsedError;
  double get taxAtBasicRate => throw _privateConstructorUsedError;
  double get taxAtHigherRate => throw _privateConstructorUsedError;
  double get taxAtAdditionalRate => throw _privateConstructorUsedError;
  double get totalIncomeTax => throw _privateConstructorUsedError;
  double get nationalInsurance => throw _privateConstructorUsedError;
  double get totalDeductions =>
      throw _privateConstructorUsedError; // Income bands breakdown (UK uses 3 bands)
  double get incomeInBasicBand => throw _privateConstructorUsedError;
  double get incomeInHigherBand => throw _privateConstructorUsedError;
  double get incomeInAdditionalBand =>
      throw _privateConstructorUsedError; // US specific fields
  double get socialSecurityTax => throw _privateConstructorUsedError;
  double get medicareTax => throw _privateConstructorUsedError;
  double get standardDeduction =>
      throw _privateConstructorUsedError; // US tax bracket breakdown (up to 7 brackets)
  List<double> get taxByBracket => throw _privateConstructorUsedError;
  List<double> get incomeByBracket => throw _privateConstructorUsedError;
  String get filingStatus => throw _privateConstructorUsedError;

  /// Serializes this TaxBreakdown to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaxBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaxBreakdownCopyWith<TaxBreakdown> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaxBreakdownCopyWith<$Res> {
  factory $TaxBreakdownCopyWith(
    TaxBreakdown value,
    $Res Function(TaxBreakdown) then,
  ) = _$TaxBreakdownCopyWithImpl<$Res, TaxBreakdown>;
  @useResult
  $Res call({
    double incomeToDate,
    double redundancyTaxable,
    double totalTaxableIncome,
    double personalAllowance,
    double taxAtBasicRate,
    double taxAtHigherRate,
    double taxAtAdditionalRate,
    double totalIncomeTax,
    double nationalInsurance,
    double totalDeductions,
    double incomeInBasicBand,
    double incomeInHigherBand,
    double incomeInAdditionalBand,
    double socialSecurityTax,
    double medicareTax,
    double standardDeduction,
    List<double> taxByBracket,
    List<double> incomeByBracket,
    String filingStatus,
  });
}

/// @nodoc
class _$TaxBreakdownCopyWithImpl<$Res, $Val extends TaxBreakdown>
    implements $TaxBreakdownCopyWith<$Res> {
  _$TaxBreakdownCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaxBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? incomeToDate = null,
    Object? redundancyTaxable = null,
    Object? totalTaxableIncome = null,
    Object? personalAllowance = null,
    Object? taxAtBasicRate = null,
    Object? taxAtHigherRate = null,
    Object? taxAtAdditionalRate = null,
    Object? totalIncomeTax = null,
    Object? nationalInsurance = null,
    Object? totalDeductions = null,
    Object? incomeInBasicBand = null,
    Object? incomeInHigherBand = null,
    Object? incomeInAdditionalBand = null,
    Object? socialSecurityTax = null,
    Object? medicareTax = null,
    Object? standardDeduction = null,
    Object? taxByBracket = null,
    Object? incomeByBracket = null,
    Object? filingStatus = null,
  }) {
    return _then(
      _value.copyWith(
            incomeToDate: null == incomeToDate
                ? _value.incomeToDate
                : incomeToDate // ignore: cast_nullable_to_non_nullable
                      as double,
            redundancyTaxable: null == redundancyTaxable
                ? _value.redundancyTaxable
                : redundancyTaxable // ignore: cast_nullable_to_non_nullable
                      as double,
            totalTaxableIncome: null == totalTaxableIncome
                ? _value.totalTaxableIncome
                : totalTaxableIncome // ignore: cast_nullable_to_non_nullable
                      as double,
            personalAllowance: null == personalAllowance
                ? _value.personalAllowance
                : personalAllowance // ignore: cast_nullable_to_non_nullable
                      as double,
            taxAtBasicRate: null == taxAtBasicRate
                ? _value.taxAtBasicRate
                : taxAtBasicRate // ignore: cast_nullable_to_non_nullable
                      as double,
            taxAtHigherRate: null == taxAtHigherRate
                ? _value.taxAtHigherRate
                : taxAtHigherRate // ignore: cast_nullable_to_non_nullable
                      as double,
            taxAtAdditionalRate: null == taxAtAdditionalRate
                ? _value.taxAtAdditionalRate
                : taxAtAdditionalRate // ignore: cast_nullable_to_non_nullable
                      as double,
            totalIncomeTax: null == totalIncomeTax
                ? _value.totalIncomeTax
                : totalIncomeTax // ignore: cast_nullable_to_non_nullable
                      as double,
            nationalInsurance: null == nationalInsurance
                ? _value.nationalInsurance
                : nationalInsurance // ignore: cast_nullable_to_non_nullable
                      as double,
            totalDeductions: null == totalDeductions
                ? _value.totalDeductions
                : totalDeductions // ignore: cast_nullable_to_non_nullable
                      as double,
            incomeInBasicBand: null == incomeInBasicBand
                ? _value.incomeInBasicBand
                : incomeInBasicBand // ignore: cast_nullable_to_non_nullable
                      as double,
            incomeInHigherBand: null == incomeInHigherBand
                ? _value.incomeInHigherBand
                : incomeInHigherBand // ignore: cast_nullable_to_non_nullable
                      as double,
            incomeInAdditionalBand: null == incomeInAdditionalBand
                ? _value.incomeInAdditionalBand
                : incomeInAdditionalBand // ignore: cast_nullable_to_non_nullable
                      as double,
            socialSecurityTax: null == socialSecurityTax
                ? _value.socialSecurityTax
                : socialSecurityTax // ignore: cast_nullable_to_non_nullable
                      as double,
            medicareTax: null == medicareTax
                ? _value.medicareTax
                : medicareTax // ignore: cast_nullable_to_non_nullable
                      as double,
            standardDeduction: null == standardDeduction
                ? _value.standardDeduction
                : standardDeduction // ignore: cast_nullable_to_non_nullable
                      as double,
            taxByBracket: null == taxByBracket
                ? _value.taxByBracket
                : taxByBracket // ignore: cast_nullable_to_non_nullable
                      as List<double>,
            incomeByBracket: null == incomeByBracket
                ? _value.incomeByBracket
                : incomeByBracket // ignore: cast_nullable_to_non_nullable
                      as List<double>,
            filingStatus: null == filingStatus
                ? _value.filingStatus
                : filingStatus // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaxBreakdownImplCopyWith<$Res>
    implements $TaxBreakdownCopyWith<$Res> {
  factory _$$TaxBreakdownImplCopyWith(
    _$TaxBreakdownImpl value,
    $Res Function(_$TaxBreakdownImpl) then,
  ) = __$$TaxBreakdownImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    double incomeToDate,
    double redundancyTaxable,
    double totalTaxableIncome,
    double personalAllowance,
    double taxAtBasicRate,
    double taxAtHigherRate,
    double taxAtAdditionalRate,
    double totalIncomeTax,
    double nationalInsurance,
    double totalDeductions,
    double incomeInBasicBand,
    double incomeInHigherBand,
    double incomeInAdditionalBand,
    double socialSecurityTax,
    double medicareTax,
    double standardDeduction,
    List<double> taxByBracket,
    List<double> incomeByBracket,
    String filingStatus,
  });
}

/// @nodoc
class __$$TaxBreakdownImplCopyWithImpl<$Res>
    extends _$TaxBreakdownCopyWithImpl<$Res, _$TaxBreakdownImpl>
    implements _$$TaxBreakdownImplCopyWith<$Res> {
  __$$TaxBreakdownImplCopyWithImpl(
    _$TaxBreakdownImpl _value,
    $Res Function(_$TaxBreakdownImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaxBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? incomeToDate = null,
    Object? redundancyTaxable = null,
    Object? totalTaxableIncome = null,
    Object? personalAllowance = null,
    Object? taxAtBasicRate = null,
    Object? taxAtHigherRate = null,
    Object? taxAtAdditionalRate = null,
    Object? totalIncomeTax = null,
    Object? nationalInsurance = null,
    Object? totalDeductions = null,
    Object? incomeInBasicBand = null,
    Object? incomeInHigherBand = null,
    Object? incomeInAdditionalBand = null,
    Object? socialSecurityTax = null,
    Object? medicareTax = null,
    Object? standardDeduction = null,
    Object? taxByBracket = null,
    Object? incomeByBracket = null,
    Object? filingStatus = null,
  }) {
    return _then(
      _$TaxBreakdownImpl(
        incomeToDate: null == incomeToDate
            ? _value.incomeToDate
            : incomeToDate // ignore: cast_nullable_to_non_nullable
                  as double,
        redundancyTaxable: null == redundancyTaxable
            ? _value.redundancyTaxable
            : redundancyTaxable // ignore: cast_nullable_to_non_nullable
                  as double,
        totalTaxableIncome: null == totalTaxableIncome
            ? _value.totalTaxableIncome
            : totalTaxableIncome // ignore: cast_nullable_to_non_nullable
                  as double,
        personalAllowance: null == personalAllowance
            ? _value.personalAllowance
            : personalAllowance // ignore: cast_nullable_to_non_nullable
                  as double,
        taxAtBasicRate: null == taxAtBasicRate
            ? _value.taxAtBasicRate
            : taxAtBasicRate // ignore: cast_nullable_to_non_nullable
                  as double,
        taxAtHigherRate: null == taxAtHigherRate
            ? _value.taxAtHigherRate
            : taxAtHigherRate // ignore: cast_nullable_to_non_nullable
                  as double,
        taxAtAdditionalRate: null == taxAtAdditionalRate
            ? _value.taxAtAdditionalRate
            : taxAtAdditionalRate // ignore: cast_nullable_to_non_nullable
                  as double,
        totalIncomeTax: null == totalIncomeTax
            ? _value.totalIncomeTax
            : totalIncomeTax // ignore: cast_nullable_to_non_nullable
                  as double,
        nationalInsurance: null == nationalInsurance
            ? _value.nationalInsurance
            : nationalInsurance // ignore: cast_nullable_to_non_nullable
                  as double,
        totalDeductions: null == totalDeductions
            ? _value.totalDeductions
            : totalDeductions // ignore: cast_nullable_to_non_nullable
                  as double,
        incomeInBasicBand: null == incomeInBasicBand
            ? _value.incomeInBasicBand
            : incomeInBasicBand // ignore: cast_nullable_to_non_nullable
                  as double,
        incomeInHigherBand: null == incomeInHigherBand
            ? _value.incomeInHigherBand
            : incomeInHigherBand // ignore: cast_nullable_to_non_nullable
                  as double,
        incomeInAdditionalBand: null == incomeInAdditionalBand
            ? _value.incomeInAdditionalBand
            : incomeInAdditionalBand // ignore: cast_nullable_to_non_nullable
                  as double,
        socialSecurityTax: null == socialSecurityTax
            ? _value.socialSecurityTax
            : socialSecurityTax // ignore: cast_nullable_to_non_nullable
                  as double,
        medicareTax: null == medicareTax
            ? _value.medicareTax
            : medicareTax // ignore: cast_nullable_to_non_nullable
                  as double,
        standardDeduction: null == standardDeduction
            ? _value.standardDeduction
            : standardDeduction // ignore: cast_nullable_to_non_nullable
                  as double,
        taxByBracket: null == taxByBracket
            ? _value._taxByBracket
            : taxByBracket // ignore: cast_nullable_to_non_nullable
                  as List<double>,
        incomeByBracket: null == incomeByBracket
            ? _value._incomeByBracket
            : incomeByBracket // ignore: cast_nullable_to_non_nullable
                  as List<double>,
        filingStatus: null == filingStatus
            ? _value.filingStatus
            : filingStatus // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaxBreakdownImpl implements _TaxBreakdown {
  const _$TaxBreakdownImpl({
    required this.incomeToDate,
    required this.redundancyTaxable,
    required this.totalTaxableIncome,
    required this.personalAllowance,
    required this.taxAtBasicRate,
    required this.taxAtHigherRate,
    required this.taxAtAdditionalRate,
    required this.totalIncomeTax,
    required this.nationalInsurance,
    required this.totalDeductions,
    this.incomeInBasicBand = 0,
    this.incomeInHigherBand = 0,
    this.incomeInAdditionalBand = 0,
    this.socialSecurityTax = 0,
    this.medicareTax = 0,
    this.standardDeduction = 0,
    final List<double> taxByBracket = const [],
    final List<double> incomeByBracket = const [],
    this.filingStatus = '',
  }) : _taxByBracket = taxByBracket,
       _incomeByBracket = incomeByBracket;

  factory _$TaxBreakdownImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaxBreakdownImplFromJson(json);

  @override
  final double incomeToDate;
  @override
  final double redundancyTaxable;
  @override
  final double totalTaxableIncome;
  @override
  final double personalAllowance;
  @override
  final double taxAtBasicRate;
  @override
  final double taxAtHigherRate;
  @override
  final double taxAtAdditionalRate;
  @override
  final double totalIncomeTax;
  @override
  final double nationalInsurance;
  @override
  final double totalDeductions;
  // Income bands breakdown (UK uses 3 bands)
  @override
  @JsonKey()
  final double incomeInBasicBand;
  @override
  @JsonKey()
  final double incomeInHigherBand;
  @override
  @JsonKey()
  final double incomeInAdditionalBand;
  // US specific fields
  @override
  @JsonKey()
  final double socialSecurityTax;
  @override
  @JsonKey()
  final double medicareTax;
  @override
  @JsonKey()
  final double standardDeduction;
  // US tax bracket breakdown (up to 7 brackets)
  final List<double> _taxByBracket;
  // US tax bracket breakdown (up to 7 brackets)
  @override
  @JsonKey()
  List<double> get taxByBracket {
    if (_taxByBracket is EqualUnmodifiableListView) return _taxByBracket;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_taxByBracket);
  }

  final List<double> _incomeByBracket;
  @override
  @JsonKey()
  List<double> get incomeByBracket {
    if (_incomeByBracket is EqualUnmodifiableListView) return _incomeByBracket;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_incomeByBracket);
  }

  @override
  @JsonKey()
  final String filingStatus;

  @override
  String toString() {
    return 'TaxBreakdown(incomeToDate: $incomeToDate, redundancyTaxable: $redundancyTaxable, totalTaxableIncome: $totalTaxableIncome, personalAllowance: $personalAllowance, taxAtBasicRate: $taxAtBasicRate, taxAtHigherRate: $taxAtHigherRate, taxAtAdditionalRate: $taxAtAdditionalRate, totalIncomeTax: $totalIncomeTax, nationalInsurance: $nationalInsurance, totalDeductions: $totalDeductions, incomeInBasicBand: $incomeInBasicBand, incomeInHigherBand: $incomeInHigherBand, incomeInAdditionalBand: $incomeInAdditionalBand, socialSecurityTax: $socialSecurityTax, medicareTax: $medicareTax, standardDeduction: $standardDeduction, taxByBracket: $taxByBracket, incomeByBracket: $incomeByBracket, filingStatus: $filingStatus)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaxBreakdownImpl &&
            (identical(other.incomeToDate, incomeToDate) ||
                other.incomeToDate == incomeToDate) &&
            (identical(other.redundancyTaxable, redundancyTaxable) ||
                other.redundancyTaxable == redundancyTaxable) &&
            (identical(other.totalTaxableIncome, totalTaxableIncome) ||
                other.totalTaxableIncome == totalTaxableIncome) &&
            (identical(other.personalAllowance, personalAllowance) ||
                other.personalAllowance == personalAllowance) &&
            (identical(other.taxAtBasicRate, taxAtBasicRate) ||
                other.taxAtBasicRate == taxAtBasicRate) &&
            (identical(other.taxAtHigherRate, taxAtHigherRate) ||
                other.taxAtHigherRate == taxAtHigherRate) &&
            (identical(other.taxAtAdditionalRate, taxAtAdditionalRate) ||
                other.taxAtAdditionalRate == taxAtAdditionalRate) &&
            (identical(other.totalIncomeTax, totalIncomeTax) ||
                other.totalIncomeTax == totalIncomeTax) &&
            (identical(other.nationalInsurance, nationalInsurance) ||
                other.nationalInsurance == nationalInsurance) &&
            (identical(other.totalDeductions, totalDeductions) ||
                other.totalDeductions == totalDeductions) &&
            (identical(other.incomeInBasicBand, incomeInBasicBand) ||
                other.incomeInBasicBand == incomeInBasicBand) &&
            (identical(other.incomeInHigherBand, incomeInHigherBand) ||
                other.incomeInHigherBand == incomeInHigherBand) &&
            (identical(other.incomeInAdditionalBand, incomeInAdditionalBand) ||
                other.incomeInAdditionalBand == incomeInAdditionalBand) &&
            (identical(other.socialSecurityTax, socialSecurityTax) ||
                other.socialSecurityTax == socialSecurityTax) &&
            (identical(other.medicareTax, medicareTax) ||
                other.medicareTax == medicareTax) &&
            (identical(other.standardDeduction, standardDeduction) ||
                other.standardDeduction == standardDeduction) &&
            const DeepCollectionEquality().equals(
              other._taxByBracket,
              _taxByBracket,
            ) &&
            const DeepCollectionEquality().equals(
              other._incomeByBracket,
              _incomeByBracket,
            ) &&
            (identical(other.filingStatus, filingStatus) ||
                other.filingStatus == filingStatus));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    incomeToDate,
    redundancyTaxable,
    totalTaxableIncome,
    personalAllowance,
    taxAtBasicRate,
    taxAtHigherRate,
    taxAtAdditionalRate,
    totalIncomeTax,
    nationalInsurance,
    totalDeductions,
    incomeInBasicBand,
    incomeInHigherBand,
    incomeInAdditionalBand,
    socialSecurityTax,
    medicareTax,
    standardDeduction,
    const DeepCollectionEquality().hash(_taxByBracket),
    const DeepCollectionEquality().hash(_incomeByBracket),
    filingStatus,
  ]);

  /// Create a copy of TaxBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaxBreakdownImplCopyWith<_$TaxBreakdownImpl> get copyWith =>
      __$$TaxBreakdownImplCopyWithImpl<_$TaxBreakdownImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaxBreakdownImplToJson(this);
  }
}

abstract class _TaxBreakdown implements TaxBreakdown {
  const factory _TaxBreakdown({
    required final double incomeToDate,
    required final double redundancyTaxable,
    required final double totalTaxableIncome,
    required final double personalAllowance,
    required final double taxAtBasicRate,
    required final double taxAtHigherRate,
    required final double taxAtAdditionalRate,
    required final double totalIncomeTax,
    required final double nationalInsurance,
    required final double totalDeductions,
    final double incomeInBasicBand,
    final double incomeInHigherBand,
    final double incomeInAdditionalBand,
    final double socialSecurityTax,
    final double medicareTax,
    final double standardDeduction,
    final List<double> taxByBracket,
    final List<double> incomeByBracket,
    final String filingStatus,
  }) = _$TaxBreakdownImpl;

  factory _TaxBreakdown.fromJson(Map<String, dynamic> json) =
      _$TaxBreakdownImpl.fromJson;

  @override
  double get incomeToDate;
  @override
  double get redundancyTaxable;
  @override
  double get totalTaxableIncome;
  @override
  double get personalAllowance;
  @override
  double get taxAtBasicRate;
  @override
  double get taxAtHigherRate;
  @override
  double get taxAtAdditionalRate;
  @override
  double get totalIncomeTax;
  @override
  double get nationalInsurance;
  @override
  double get totalDeductions; // Income bands breakdown (UK uses 3 bands)
  @override
  double get incomeInBasicBand;
  @override
  double get incomeInHigherBand;
  @override
  double get incomeInAdditionalBand; // US specific fields
  @override
  double get socialSecurityTax;
  @override
  double get medicareTax;
  @override
  double get standardDeduction; // US tax bracket breakdown (up to 7 brackets)
  @override
  List<double> get taxByBracket;
  @override
  List<double> get incomeByBracket;
  @override
  String get filingStatus;

  /// Create a copy of TaxBreakdown
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaxBreakdownImplCopyWith<_$TaxBreakdownImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CalculationLineItem _$CalculationLineItemFromJson(Map<String, dynamic> json) {
  return _CalculationLineItem.fromJson(json);
}

/// @nodoc
mixin _$CalculationLineItem {
  String get label => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  bool get isTaxFree => throw _privateConstructorUsedError;
  String? get formula => throw _privateConstructorUsedError;
  String? get sourceUrl => throw _privateConstructorUsedError;

  /// Serializes this CalculationLineItem to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CalculationLineItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CalculationLineItemCopyWith<CalculationLineItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CalculationLineItemCopyWith<$Res> {
  factory $CalculationLineItemCopyWith(
    CalculationLineItem value,
    $Res Function(CalculationLineItem) then,
  ) = _$CalculationLineItemCopyWithImpl<$Res, CalculationLineItem>;
  @useResult
  $Res call({
    String label,
    double amount,
    String description,
    bool isTaxFree,
    String? formula,
    String? sourceUrl,
  });
}

/// @nodoc
class _$CalculationLineItemCopyWithImpl<$Res, $Val extends CalculationLineItem>
    implements $CalculationLineItemCopyWith<$Res> {
  _$CalculationLineItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CalculationLineItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? amount = null,
    Object? description = null,
    Object? isTaxFree = null,
    Object? formula = freezed,
    Object? sourceUrl = freezed,
  }) {
    return _then(
      _value.copyWith(
            label: null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                      as String,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            isTaxFree: null == isTaxFree
                ? _value.isTaxFree
                : isTaxFree // ignore: cast_nullable_to_non_nullable
                      as bool,
            formula: freezed == formula
                ? _value.formula
                : formula // ignore: cast_nullable_to_non_nullable
                      as String?,
            sourceUrl: freezed == sourceUrl
                ? _value.sourceUrl
                : sourceUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CalculationLineItemImplCopyWith<$Res>
    implements $CalculationLineItemCopyWith<$Res> {
  factory _$$CalculationLineItemImplCopyWith(
    _$CalculationLineItemImpl value,
    $Res Function(_$CalculationLineItemImpl) then,
  ) = __$$CalculationLineItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String label,
    double amount,
    String description,
    bool isTaxFree,
    String? formula,
    String? sourceUrl,
  });
}

/// @nodoc
class __$$CalculationLineItemImplCopyWithImpl<$Res>
    extends _$CalculationLineItemCopyWithImpl<$Res, _$CalculationLineItemImpl>
    implements _$$CalculationLineItemImplCopyWith<$Res> {
  __$$CalculationLineItemImplCopyWithImpl(
    _$CalculationLineItemImpl _value,
    $Res Function(_$CalculationLineItemImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CalculationLineItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? amount = null,
    Object? description = null,
    Object? isTaxFree = null,
    Object? formula = freezed,
    Object? sourceUrl = freezed,
  }) {
    return _then(
      _$CalculationLineItemImpl(
        label: null == label
            ? _value.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        isTaxFree: null == isTaxFree
            ? _value.isTaxFree
            : isTaxFree // ignore: cast_nullable_to_non_nullable
                  as bool,
        formula: freezed == formula
            ? _value.formula
            : formula // ignore: cast_nullable_to_non_nullable
                  as String?,
        sourceUrl: freezed == sourceUrl
            ? _value.sourceUrl
            : sourceUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CalculationLineItemImpl implements _CalculationLineItem {
  const _$CalculationLineItemImpl({
    required this.label,
    required this.amount,
    required this.description,
    this.isTaxFree = false,
    this.formula,
    this.sourceUrl,
  });

  factory _$CalculationLineItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$CalculationLineItemImplFromJson(json);

  @override
  final String label;
  @override
  final double amount;
  @override
  final String description;
  @override
  @JsonKey()
  final bool isTaxFree;
  @override
  final String? formula;
  @override
  final String? sourceUrl;

  @override
  String toString() {
    return 'CalculationLineItem(label: $label, amount: $amount, description: $description, isTaxFree: $isTaxFree, formula: $formula, sourceUrl: $sourceUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CalculationLineItemImpl &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.isTaxFree, isTaxFree) ||
                other.isTaxFree == isTaxFree) &&
            (identical(other.formula, formula) || other.formula == formula) &&
            (identical(other.sourceUrl, sourceUrl) ||
                other.sourceUrl == sourceUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    label,
    amount,
    description,
    isTaxFree,
    formula,
    sourceUrl,
  );

  /// Create a copy of CalculationLineItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CalculationLineItemImplCopyWith<_$CalculationLineItemImpl> get copyWith =>
      __$$CalculationLineItemImplCopyWithImpl<_$CalculationLineItemImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CalculationLineItemImplToJson(this);
  }
}

abstract class _CalculationLineItem implements CalculationLineItem {
  const factory _CalculationLineItem({
    required final String label,
    required final double amount,
    required final String description,
    final bool isTaxFree,
    final String? formula,
    final String? sourceUrl,
  }) = _$CalculationLineItemImpl;

  factory _CalculationLineItem.fromJson(Map<String, dynamic> json) =
      _$CalculationLineItemImpl.fromJson;

  @override
  String get label;
  @override
  double get amount;
  @override
  String get description;
  @override
  bool get isTaxFree;
  @override
  String? get formula;
  @override
  String? get sourceUrl;

  /// Create a copy of CalculationLineItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CalculationLineItemImplCopyWith<_$CalculationLineItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
