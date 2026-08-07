import 'package:freezed_annotation/freezed_annotation.dart';
import 'country.dart';

part 'employment_details.freezed.dart';
part 'employment_details.g.dart';

@freezed
class EmploymentDetails with _$EmploymentDetails {
  const factory EmploymentDetails({
    required Country country,
    required DateTime startDate,
    required double annualSalary,
    required double weeklyPay,
    @Default(0) double accruedHolidayDays,
    @Default(0) int contractualNoticeDays,
    DateTime? dateOfBirth,
    DateTime? redundancyDate,
    // US specific
    @Default(0) double unusedPTODays,
    @Default(0) double pendingBonus,
  }) = _EmploymentDetails;

  factory EmploymentDetails.fromJson(Map<String, dynamic> json) =>
      _$EmploymentDetailsFromJson(json);
}
