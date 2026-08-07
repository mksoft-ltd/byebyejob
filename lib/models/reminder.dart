import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';
part 'reminder.g.dart';

enum ReminderType {
  consultationDeadline('Consultation Deadline'),
  noticePeriodEnd('Notice Period End'),
  settlementDeadline('Settlement Agreement Deadline'),
  benefitEndDate('Benefit End Date'),
  custom('Custom Reminder');

  const ReminderType(this.displayName);
  final String displayName;
}

@freezed
class Reminder with _$Reminder {
  const factory Reminder({
    required String id,
    required String title,
    required String description,
    required ReminderType type,
    required DateTime dueDate,
    @Default(false) bool isCompleted,
    @Default(true) bool notificationEnabled,
  }) = _Reminder;

  factory Reminder.fromJson(Map<String, dynamic> json) =>
      _$ReminderFromJson(json);
}
