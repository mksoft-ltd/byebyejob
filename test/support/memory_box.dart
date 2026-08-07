import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';

/// A `Box<String>` that lives in a map instead of on disk.
///
/// Widget tests run under a fake clock. A real Hive write started from inside
/// that clock — the entitlement being granted, a country being chosen, a
/// reminder being ticked off — schedules its completion in a zone that stops
/// being pumped the moment the test body ends. The write never finalises, and
/// the symptom is not a failing assertion but the whole test *file* hanging on
/// isolate shutdown with "Cannot close sink while adding stream". That is
/// expensive to diagnose and easy to reintroduce, so widget tests use this
/// instead and never touch the disk at all.
///
/// Reads and writes are synchronous, which also means a tap and the assertion
/// about what it stored need nothing between them.
///
/// Only the four methods the app actually calls on the settings box are
/// implemented. Anything else throws through `Mock`, which is the right
/// outcome: a test reaching for `watch` or `compact` wants a real box.
///
/// Tests that are specifically *about* persistence — that reminders survive a
/// restart, say — should keep using a real temp-directory Hive box, since
/// proving the JSON round-trips through disk is the point of them.
class MemoryBox extends Mock implements Box<String> {
  MemoryBox([Map<String, String>? initial])
      : _data = {...?initial};

  final Map<String, String> _data;

  /// What is in the box right now, for assertions.
  Map<String, String> get contents => Map.unmodifiable(_data);

  @override
  String? get(dynamic key, {String? defaultValue}) =>
      _data[key as String] ?? defaultValue;

  @override
  Future<void> put(dynamic key, String value) async {
    _data[key as String] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    _data.remove(key as String);
  }

  @override
  bool containsKey(dynamic key) => _data.containsKey(key);
}
