import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/reminder.dart';
import '../../../providers/country_provider.dart';

const _remindersKey = 'reminders';

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, List<Reminder>>((ref) {
  return RemindersNotifier(ref.watch(settingsBoxProvider));
});

/// The user's list of dates that matter.
///
/// These are deadlines with legal weight — the end of a consultation period,
/// the date a settlement agreement has to be signed by, when notice runs out.
/// The list used to live in memory only, so every one of them was lost the
/// next time the app was opened. Someone who typed in their consultation
/// deadline and came back the following morning found an empty screen.
///
/// Stored as JSON in the same `settings` box as the country and onboarding
/// flags rather than in a box of its own: it is a short list, `Reminder`
/// already has generated codecs, and one box means one thing to open at
/// launch.
///
/// Nothing here schedules a notification — the app has no notification plugin
/// by design, and this is an in-app list of dates. See `docs/PRODUCT_SPEC.md`.
class RemindersNotifier extends StateNotifier<List<Reminder>> {
  RemindersNotifier(this._box) : super(_load(_box));

  final Box<String> _box;

  static List<Reminder> _load(Box<String> box) {
    final stored = box.get(_remindersKey);
    if (stored == null || stored.isEmpty) return const [];
    try {
      final decoded = jsonDecode(stored) as List<dynamic>;
      return decoded
          .map((e) => Reminder.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    } catch (e) {
      // A list this app cannot read is not worth taking the screen down for,
      // and it is not worth deleting either — leave it on disk in case a later
      // version can make sense of it, and start the session empty.
      debugPrint('could not read stored reminders: $e');
      return const [];
    }
  }

  void addReminder(Reminder reminder) {
    _commit([...state, reminder]..sort((a, b) => a.dueDate.compareTo(b.dueDate)));
  }

  void removeReminder(String id) {
    _commit(state.where((r) => r.id != id).toList());
  }

  void toggleComplete(String id) {
    _commit([
      for (final r in state)
        if (r.id == id) r.copyWith(isCompleted: !r.isCompleted) else r,
    ]);
  }

  void _commit(List<Reminder> reminders) {
    state = reminders;
    _box.put(
      _remindersKey,
      jsonEncode([for (final r in reminders) r.toJson()]),
    );
  }
}

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(remindersProvider);
    final upcoming =
        reminders.where((r) => !r.isCompleted).toList();
    final completed =
        reminders.where((r) => r.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.reminders),
      ),
      body: reminders.isEmpty
          ? _EmptyState(
              onAdd: () => _showAddDialog(context, ref),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Someone with dates saved never sees the empty state, so the
                // disclosure has to live here too.
                const _NoAlertsNote(),
                const SizedBox(height: 16),
                if (upcoming.isNotEmpty) ...[
                  Text(
                    'Upcoming',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ...upcoming.map((r) => _ReminderCard(
                        reminder: r,
                        onToggle: () => ref
                            .read(remindersProvider.notifier)
                            .toggleComplete(r.id),
                        onDelete: () => ref
                            .read(remindersProvider.notifier)
                            .removeReminder(r.id),
                      )),
                  const SizedBox(height: 24),
                ],
                if (completed.isNotEmpty) ...[
                  Text(
                    'Completed',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ...completed.map((r) => _ReminderCard(
                        reminder: r,
                        onToggle: () => ref
                            .read(remindersProvider.notifier)
                            .toggleComplete(r.id),
                        onDelete: () => ref
                            .read(remindersProvider.notifier)
                            .removeReminder(r.id),
                      )),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    ReminderType selectedType = ReminderType.custom;
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text(AppStrings.addReminder),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descriptionController,
                  decoration:
                      const InputDecoration(labelText: 'Description (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ReminderType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: ReminderType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.displayName),
                    );
                  }).toList(),
                  onChanged: (type) {
                    if (type != null) {
                      setState(() => selectedType = type);
                      if (type != ReminderType.custom) {
                        titleController.text = type.displayName;
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Due Date',
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      selectedDate != null
                          ? AppDateUtils.formatFull(selectedDate!)
                          : 'Select date',
                      style: TextStyle(
                        color: selectedDate != null
                            ? AppColors.textPrimary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty || selectedDate == null) {
                  return;
                }
                final reminder = Reminder(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  description: descriptionController.text.isEmpty
                      ? 'Reminder for ${selectedType.displayName}'
                      : descriptionController.text,
                  type: selectedType,
                  dueDate: selectedDate!,
                );
                ref.read(remindersProvider.notifier).addReminder(reminder);
                Navigator.pop(context);
              },
              child: const Text(AppStrings.save),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      // Controllers made for a dialog outlive it unless something says
      // otherwise, and this dialog is opened once per reminder added.
      titleController.dispose();
      descriptionController.dispose();
    });
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // A bell is a promise of a notification, and this screen never
            // sends one. A calendar is what it actually is.
            Icon(
              Icons.event_note,
              size: 80,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.noReminders,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Keep track of deadlines that matter — the end of a consultation '
              'period, when notice runs out, the date an agreement has to be '
              'signed by.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 16),
            const _NoAlertsNote(),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text(AppStrings.addReminder),
            ),
          ],
        ),
      ),
    );
  }
}

/// Says plainly that nothing is scheduled.
///
/// Uses `info` rather than `warning`: not sending alerts is how the app is
/// built, not a fault the user needs to worry about.
class _NoAlertsNote extends StatelessWidget {
  const _NoAlertsNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.info),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.remindersNoAlertsNote,
              style: const TextStyle(fontSize: 13, color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.onToggle,
    required this.onDelete,
  });

  final Reminder reminder;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isOverdue =
        !reminder.isCompleted && AppDateUtils.isPast(reminder.dueDate);
    final isUpcoming =
        !reminder.isCompleted && AppDateUtils.isWithinDays(reminder.dueDate, 3);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: reminder.isCompleted
          ? AppColors.surfaceVariant
          : isOverdue
              ? AppColors.error.withValues(alpha: 0.1)
              : isUpcoming
                  ? AppColors.warning.withValues(alpha: 0.1)
                  : null,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: reminder.isCompleted
                        ? AppColors.success
                        : isOverdue
                            ? AppColors.error
                            : AppColors.primary,
                    width: 2,
                  ),
                  color: reminder.isCompleted ? AppColors.success : null,
                ),
                child: reminder.isCompleted
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: reminder.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: reminder.isCompleted
                            ? AppColors.textTertiary
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: isOverdue
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppDateUtils.formatShort(reminder.dueDate),
                          style: TextStyle(
                            fontSize: 13,
                            color: isOverdue
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (isOverdue) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'OVERDUE',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ] else if (isUpcoming && !reminder.isCompleted) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${AppDateUtils.daysUntil(reminder.dueDate)} days',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warning,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: AppColors.textTertiary,
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
