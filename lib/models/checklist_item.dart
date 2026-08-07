import 'package:freezed_annotation/freezed_annotation.dart';

part 'checklist_item.freezed.dart';
part 'checklist_item.g.dart';

enum ChecklistStage {
  atRisk('At Risk'),
  consultation('Consultation'),
  noticeReceived('Notice Received'),
  postExit('Post-Exit');

  const ChecklistStage(this.displayName);
  final String displayName;
}

@freezed
class ChecklistItem with _$ChecklistItem {
  const factory ChecklistItem({
    required String id,
    required String title,
    required String description,
    required ChecklistStage stage,
    @Default(false) bool isCompleted,
    DateTime? deadline,
    String? sourceUrl,
    @Default([]) List<String> tips,
  }) = _ChecklistItem;

  factory ChecklistItem.fromJson(Map<String, dynamic> json) =>
      _$ChecklistItemFromJson(json);
}
