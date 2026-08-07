// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'employment_details.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

EmploymentDetails _$EmploymentDetailsFromJson(Map<String, dynamic> json) {
  return _EmploymentDetails.fromJson(json);
}

/// @nodoc
mixin _$EmploymentDetails {
  Country get country => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  double get annualSalary => throw _privateConstructorUsedError;
  double get weeklyPay => throw _privateConstructorUsedError;
  double get accruedHolidayDays => throw _privateConstructorUsedError;
  int get contractualNoticeDays => throw _privateConstructorUsedError;
  DateTime? get dateOfBirth => throw _privateConstructorUsedError;
  DateTime? get redundancyDate =>
      throw _privateConstructorUsedError; // US specific
  double get unusedPTODays => throw _privateConstructorUsedError;
  double get pendingBonus => throw _privateConstructorUsedError;

  /// Serializes this EmploymentDetails to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EmploymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EmploymentDetailsCopyWith<EmploymentDetails> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EmploymentDetailsCopyWith<$Res> {
  factory $EmploymentDetailsCopyWith(
    EmploymentDetails value,
    $Res Function(EmploymentDetails) then,
  ) = _$EmploymentDetailsCopyWithImpl<$Res, EmploymentDetails>;
  @useResult
  $Res call({
    Country country,
    DateTime startDate,
    double annualSalary,
    double weeklyPay,
    double accruedHolidayDays,
    int contractualNoticeDays,
    DateTime? dateOfBirth,
    DateTime? redundancyDate,
    double unusedPTODays,
    double pendingBonus,
  });
}

/// @nodoc
class _$EmploymentDetailsCopyWithImpl<$Res, $Val extends EmploymentDetails>
    implements $EmploymentDetailsCopyWith<$Res> {
  _$EmploymentDetailsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EmploymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? country = null,
    Object? startDate = null,
    Object? annualSalary = null,
    Object? weeklyPay = null,
    Object? accruedHolidayDays = null,
    Object? contractualNoticeDays = null,
    Object? dateOfBirth = freezed,
    Object? redundancyDate = freezed,
    Object? unusedPTODays = null,
    Object? pendingBonus = null,
  }) {
    return _then(
      _value.copyWith(
            country: null == country
                ? _value.country
                : country // ignore: cast_nullable_to_non_nullable
                      as Country,
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            annualSalary: null == annualSalary
                ? _value.annualSalary
                : annualSalary // ignore: cast_nullable_to_non_nullable
                      as double,
            weeklyPay: null == weeklyPay
                ? _value.weeklyPay
                : weeklyPay // ignore: cast_nullable_to_non_nullable
                      as double,
            accruedHolidayDays: null == accruedHolidayDays
                ? _value.accruedHolidayDays
                : accruedHolidayDays // ignore: cast_nullable_to_non_nullable
                      as double,
            contractualNoticeDays: null == contractualNoticeDays
                ? _value.contractualNoticeDays
                : contractualNoticeDays // ignore: cast_nullable_to_non_nullable
                      as int,
            dateOfBirth: freezed == dateOfBirth
                ? _value.dateOfBirth
                : dateOfBirth // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            redundancyDate: freezed == redundancyDate
                ? _value.redundancyDate
                : redundancyDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            unusedPTODays: null == unusedPTODays
                ? _value.unusedPTODays
                : unusedPTODays // ignore: cast_nullable_to_non_nullable
                      as double,
            pendingBonus: null == pendingBonus
                ? _value.pendingBonus
                : pendingBonus // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EmploymentDetailsImplCopyWith<$Res>
    implements $EmploymentDetailsCopyWith<$Res> {
  factory _$$EmploymentDetailsImplCopyWith(
    _$EmploymentDetailsImpl value,
    $Res Function(_$EmploymentDetailsImpl) then,
  ) = __$$EmploymentDetailsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    Country country,
    DateTime startDate,
    double annualSalary,
    double weeklyPay,
    double accruedHolidayDays,
    int contractualNoticeDays,
    DateTime? dateOfBirth,
    DateTime? redundancyDate,
    double unusedPTODays,
    double pendingBonus,
  });
}

/// @nodoc
class __$$EmploymentDetailsImplCopyWithImpl<$Res>
    extends _$EmploymentDetailsCopyWithImpl<$Res, _$EmploymentDetailsImpl>
    implements _$$EmploymentDetailsImplCopyWith<$Res> {
  __$$EmploymentDetailsImplCopyWithImpl(
    _$EmploymentDetailsImpl _value,
    $Res Function(_$EmploymentDetailsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EmploymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? country = null,
    Object? startDate = null,
    Object? annualSalary = null,
    Object? weeklyPay = null,
    Object? accruedHolidayDays = null,
    Object? contractualNoticeDays = null,
    Object? dateOfBirth = freezed,
    Object? redundancyDate = freezed,
    Object? unusedPTODays = null,
    Object? pendingBonus = null,
  }) {
    return _then(
      _$EmploymentDetailsImpl(
        country: null == country
            ? _value.country
            : country // ignore: cast_nullable_to_non_nullable
                  as Country,
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        annualSalary: null == annualSalary
            ? _value.annualSalary
            : annualSalary // ignore: cast_nullable_to_non_nullable
                  as double,
        weeklyPay: null == weeklyPay
            ? _value.weeklyPay
            : weeklyPay // ignore: cast_nullable_to_non_nullable
                  as double,
        accruedHolidayDays: null == accruedHolidayDays
            ? _value.accruedHolidayDays
            : accruedHolidayDays // ignore: cast_nullable_to_non_nullable
                  as double,
        contractualNoticeDays: null == contractualNoticeDays
            ? _value.contractualNoticeDays
            : contractualNoticeDays // ignore: cast_nullable_to_non_nullable
                  as int,
        dateOfBirth: freezed == dateOfBirth
            ? _value.dateOfBirth
            : dateOfBirth // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        redundancyDate: freezed == redundancyDate
            ? _value.redundancyDate
            : redundancyDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        unusedPTODays: null == unusedPTODays
            ? _value.unusedPTODays
            : unusedPTODays // ignore: cast_nullable_to_non_nullable
                  as double,
        pendingBonus: null == pendingBonus
            ? _value.pendingBonus
            : pendingBonus // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$EmploymentDetailsImpl implements _EmploymentDetails {
  const _$EmploymentDetailsImpl({
    required this.country,
    required this.startDate,
    required this.annualSalary,
    required this.weeklyPay,
    this.accruedHolidayDays = 0,
    this.contractualNoticeDays = 0,
    this.dateOfBirth,
    this.redundancyDate,
    this.unusedPTODays = 0,
    this.pendingBonus = 0,
  });

  factory _$EmploymentDetailsImpl.fromJson(Map<String, dynamic> json) =>
      _$$EmploymentDetailsImplFromJson(json);

  @override
  final Country country;
  @override
  final DateTime startDate;
  @override
  final double annualSalary;
  @override
  final double weeklyPay;
  @override
  @JsonKey()
  final double accruedHolidayDays;
  @override
  @JsonKey()
  final int contractualNoticeDays;
  @override
  final DateTime? dateOfBirth;
  @override
  final DateTime? redundancyDate;
  // US specific
  @override
  @JsonKey()
  final double unusedPTODays;
  @override
  @JsonKey()
  final double pendingBonus;

  @override
  String toString() {
    return 'EmploymentDetails(country: $country, startDate: $startDate, annualSalary: $annualSalary, weeklyPay: $weeklyPay, accruedHolidayDays: $accruedHolidayDays, contractualNoticeDays: $contractualNoticeDays, dateOfBirth: $dateOfBirth, redundancyDate: $redundancyDate, unusedPTODays: $unusedPTODays, pendingBonus: $pendingBonus)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EmploymentDetailsImpl &&
            (identical(other.country, country) || other.country == country) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.annualSalary, annualSalary) ||
                other.annualSalary == annualSalary) &&
            (identical(other.weeklyPay, weeklyPay) ||
                other.weeklyPay == weeklyPay) &&
            (identical(other.accruedHolidayDays, accruedHolidayDays) ||
                other.accruedHolidayDays == accruedHolidayDays) &&
            (identical(other.contractualNoticeDays, contractualNoticeDays) ||
                other.contractualNoticeDays == contractualNoticeDays) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            (identical(other.redundancyDate, redundancyDate) ||
                other.redundancyDate == redundancyDate) &&
            (identical(other.unusedPTODays, unusedPTODays) ||
                other.unusedPTODays == unusedPTODays) &&
            (identical(other.pendingBonus, pendingBonus) ||
                other.pendingBonus == pendingBonus));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    country,
    startDate,
    annualSalary,
    weeklyPay,
    accruedHolidayDays,
    contractualNoticeDays,
    dateOfBirth,
    redundancyDate,
    unusedPTODays,
    pendingBonus,
  );

  /// Create a copy of EmploymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EmploymentDetailsImplCopyWith<_$EmploymentDetailsImpl> get copyWith =>
      __$$EmploymentDetailsImplCopyWithImpl<_$EmploymentDetailsImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$EmploymentDetailsImplToJson(this);
  }
}

abstract class _EmploymentDetails implements EmploymentDetails {
  const factory _EmploymentDetails({
    required final Country country,
    required final DateTime startDate,
    required final double annualSalary,
    required final double weeklyPay,
    final double accruedHolidayDays,
    final int contractualNoticeDays,
    final DateTime? dateOfBirth,
    final DateTime? redundancyDate,
    final double unusedPTODays,
    final double pendingBonus,
  }) = _$EmploymentDetailsImpl;

  factory _EmploymentDetails.fromJson(Map<String, dynamic> json) =
      _$EmploymentDetailsImpl.fromJson;

  @override
  Country get country;
  @override
  DateTime get startDate;
  @override
  double get annualSalary;
  @override
  double get weeklyPay;
  @override
  double get accruedHolidayDays;
  @override
  int get contractualNoticeDays;
  @override
  DateTime? get dateOfBirth;
  @override
  DateTime? get redundancyDate; // US specific
  @override
  double get unusedPTODays;
  @override
  double get pendingBonus;

  /// Create a copy of EmploymentDetails
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EmploymentDetailsImplCopyWith<_$EmploymentDetailsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
