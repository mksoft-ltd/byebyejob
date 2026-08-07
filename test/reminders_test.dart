import 'dart:convert';
import 'dart:io';

import 'package:byebyejob/core/constants/app_strings.dart';
import 'package:byebyejob/features/reminders/screens/reminders_screen.dart';
import 'package:byebyejob/models/reminder.dart';
import 'package:byebyejob/providers/country_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Reminders, which used to be lost on every app restart.
///
/// The list held nothing but a `super([])` and a comment saying Hive would be
/// used "in production". What the user puts in it is deadlines with legal
/// weight — the end of a consultation period, the date a settlement agreement
/// has to be signed by — so losing them silently is the worst kind of data
/// loss this app could have: the user does not find out until the date has
/// passed.
///
/// The restart tests below are the point of the file. Everything else is
/// there so a future refactor cannot pass them by accident.
void main() {
  late Directory tempDir;
  late Box<String> box;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('byebyejob_reminders');
    Hive.init(tempDir.path);
    box = await Hive.openBox<String>('settings_reminders');
  });

  tearDown(() async {
    await box.deleteFromDisk();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  Reminder reminder({
    String id = 'r1',
    String title = 'Consultation ends',
    ReminderType type = ReminderType.consultationDeadline,
    DateTime? dueDate,
    bool isCompleted = false,
  }) =>
      Reminder(
        id: id,
        title: title,
        description: 'Reminder for ${type.displayName}',
        type: type,
        dueDate: dueDate ?? DateTime(2026, 9, 14),
        isCompleted: isCompleted,
      );

  /// A fresh notifier over the same box: what happens when the app is killed
  /// and reopened.
  RemindersNotifier restart() => RemindersNotifier(box);

  group('surviving a restart', () {
    test('an added reminder is still there next launch', () {
      restart().addReminder(reminder(title: 'Settlement deadline'));

      final afterRestart = restart();

      expect(afterRestart.state, hasLength(1));
      expect(afterRestart.state.single.title, 'Settlement deadline');
    });

    test('every field survives the round trip', () {
      // A deadline is worthless without its date, and the type drives the card
      // the user recognises it by.
      final original = reminder(
        id: 'settlement-1',
        title: 'Sign by',
        type: ReminderType.settlementDeadline,
        dueDate: DateTime(2026, 11, 3),
      );
      restart().addReminder(original);

      final restored = restart().state.single;

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.type, ReminderType.settlementDeadline);
      expect(restored.dueDate, DateTime(2026, 11, 3));
      expect(restored.isCompleted, isFalse);
    });

    test('completing one sticks', () {
      final first = restart();
      first.addReminder(reminder());
      first.toggleComplete('r1');

      expect(restart().state.single.isCompleted, isTrue);
    });

    test('deleting one sticks', () {
      final first = restart();
      first.addReminder(reminder(id: 'a', title: 'Keep'));
      first.addReminder(reminder(id: 'b', title: 'Drop'));
      first.removeReminder('b');

      final afterRestart = restart();

      expect(afterRestart.state.map((r) => r.title), ['Keep']);
    });

    test('a list ordered by date stays ordered', () {
      final first = restart();
      first.addReminder(reminder(id: 'late', dueDate: DateTime(2026, 12, 1)));
      first.addReminder(reminder(id: 'early', dueDate: DateTime(2026, 7, 1)));
      first.addReminder(reminder(id: 'mid', dueDate: DateTime(2026, 9, 1)));

      expect(first.state.map((r) => r.id), ['early', 'mid', 'late']);
      expect(restart().state.map((r) => r.id), ['early', 'mid', 'late'],
          reason: 'the soonest deadline has to be at the top after a restart '
              'too, not just in the session that created it');
    });

    test('every reminder type round-trips', () {
      // The enum is serialised by name. A renamed constant would throw on
      // decode and silently empty the whole list.
      final first = restart();
      for (final type in ReminderType.values) {
        first.addReminder(reminder(id: type.name, type: type));
      }

      expect(restart().state.map((r) => r.type).toSet(),
          ReminderType.values.toSet());
    });
  });

  group('a first launch, and a damaged one', () {
    test('an empty box gives an empty list, not a crash', () {
      expect(restart().state, isEmpty);
    });

    test('unreadable stored data starts empty rather than throwing', () async {
      // An interrupted write, or a downgrade from a future version. Taking the
      // reminders screen down on open would be worse than starting empty.
      await box.put('reminders', 'not json at all');

      expect(restart().state, isEmpty);
    });

    test('a reminder with a missing field is treated as unreadable', () async {
      await box.put('reminders', jsonEncode([
        {'id': 'x', 'title': 'no due date'}
      ]));

      expect(restart().state, isEmpty);
    });

    test('damaged data is left on disk rather than destroyed', () async {
      // If a later version can read it, deleting it here would have thrown
      // away the user's deadlines for good.
      await box.put('reminders', 'not json at all');
      restart();

      expect(box.get('reminders'), 'not json at all');
    });
  });

  group('in-session behaviour', () {
    test('toggling twice returns to where it started', () {
      final notifier = restart()..addReminder(reminder());

      notifier.toggleComplete('r1');
      notifier.toggleComplete('r1');

      expect(notifier.state.single.isCompleted, isFalse);
    });

    test('toggling leaves every other field alone', () {
      // The old implementation rebuilt the Reminder field by field, so any
      // field added later would have been silently dropped on every toggle.
      final original = reminder(dueDate: DateTime(2026, 10, 20));
      final notifier = restart()..addReminder(original);

      notifier.toggleComplete('r1');

      expect(notifier.state.single,
          original.copyWith(isCompleted: true));
    });

    test('an unknown id changes nothing', () {
      final notifier = restart()..addReminder(reminder());

      notifier.toggleComplete('does-not-exist');
      notifier.removeReminder('does-not-exist');

      expect(notifier.state, hasLength(1));
      expect(notifier.state.single.isCompleted, isFalse);
    });
  });

  group('the screen', () {
    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [settingsBoxProvider.overrideWithValue(box)],
          child: const MaterialApp(home: RemindersScreen()),
        ),
      );
      await tester.pump();
    }

    testWidgets('an empty list offers a way to add one', (tester) async {
      await pump(tester);

      expect(find.text('Add Reminder'), findsWidgets);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('an empty list says nothing is scheduled', (tester) async {
      // Nothing in this app schedules a notification, and the screen used to
      // say so nowhere: a bell icon, a button called "Add Reminder" and a
      // "Due Date" field all read as a promise that something will go off.
      // The store copy and the privacy policy were honest while the app was
      // not.
      await pump(tester);

      expect(find.text(AppStrings.remindersNoAlertsNote), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none), findsNothing,
          reason: 'a bell is a promise of a notification');
    });

    testWidgets('a populated list says it too', (tester) async {
      // The half that is easy to miss: someone who has saved a date never
      // sees the empty state again, so the disclosure has to survive here.
      await tester.runAsync(() => box.put(
            'reminders',
            jsonEncode([reminder(title: 'Consultation ends').toJson()]),
          ));

      await pump(tester);

      expect(find.text('Consultation ends'), findsOneWidget);
      expect(find.text(AppStrings.remindersNoAlertsNote), findsOneWidget);
    });

    testWidgets('stored reminders are rendered on open', (tester) async {
      // Through runAsync: the widget test's fake clock cannot drive Hive's
      // real disk write, and awaiting it inside the fake zone hangs.
      await tester.runAsync(() => box.put(
            'reminders',
            jsonEncode([reminder(title: 'Appeal deadline').toJson()]),
          ));

      await pump(tester);

      expect(find.text('Appeal deadline'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
    });

    testWidgets('completed reminders are separated from upcoming ones',
        (tester) async {
      await tester.runAsync(() => box.put(
            'reminders',
            jsonEncode([
              reminder(id: 'a', title: 'Still to do').toJson(),
              reminder(id: 'b', title: 'Done already', isCompleted: true)
                  .toJson(),
            ]),
          ));

      await pump(tester);

      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Still to do'), findsOneWidget);
      expect(find.text('Done already'), findsOneWidget);
    });

    testWidgets('a past due date is flagged as overdue', (tester) async {
      await tester.runAsync(() => box.put(
            'reminders',
            jsonEncode([
              reminder(
                title: 'Missed it',
                dueDate: DateTime.now().subtract(const Duration(days: 3)),
              ).toJson()
            ]),
          ));

      await pump(tester);

      expect(find.text('OVERDUE'), findsOneWidget);
    });

    testWidgets('tapping a card completes it and writes that through',
        (tester) async {
      await tester.runAsync(() => box.put(
            'reminders',
            jsonEncode([reminder(title: 'Tap me').toJson()]),
          ));
      await pump(tester);

      // The tap goes through runAsync deliberately. Tapping under the widget
      // test's fake clock starts a real Hive write whose continuations are
      // scheduled in a zone that stops being pumped the moment the test body
      // ends — the write never finalises, and the whole test file then hangs
      // on isolate shutdown rather than failing. Running the gesture in the
      // real zone lets the write complete like it does on a device.
      await tester.runAsync(() async {
        await tester.tap(find.text('Tap me'));
        await box.flush();
      });
      await tester.pump();

      expect(find.text('Completed'), findsOneWidget);

      final stored = jsonDecode(box.get('reminders')!) as List<dynamic>;
      expect((stored.single as Map<String, dynamic>)['isCompleted'], isTrue);
    });
  });
}
