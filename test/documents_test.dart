import 'dart:convert';
import 'dart:io';

import 'package:byebyejob/features/documents/screens/documents_screen.dart';
import 'package:byebyejob/models/document.dart';
import 'package:byebyejob/providers/country_provider.dart';
import 'package:byebyejob/services/document_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'support/memory_box.dart';

/// Documents, which used to be lost on every restart *and* left on disk
/// forever after being deleted.
///
/// The tab holds contracts, redundancy letters and settlement agreements — by
/// some distance the most sensitive thing this app touches. Before this, the
/// list was `super([])` under a comment saying Hive would be used "in
/// production", while the picker's copy of every attached file stayed in the
/// cache directory permanently. Both halves made the user wrong about their own
/// files: "I saved it" lost the list, and "I deleted it" deleted nothing.
///
/// So the tests that matter here are the ones that cross a restart and the ones
/// that check what is left on disk afterwards. The rest exist so a refactor
/// cannot pass those by accident.
void main() {
  late Directory tempDir;
  late Directory storageDir;
  late Directory pickerTempDir;
  late Box<String> box;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('byebyejob_documents');
    Hive.init('${tempDir.path}/hive');
    box = await Hive.openBox<String>('settings_documents');

    storageDir = await Directory('${tempDir.path}/app/documents').create(
      recursive: true,
    );
    pickerTempDir = await Directory('${tempDir.path}/tmp').create(
      recursive: true,
    );
  });

  tearDown(() async {
    await box.deleteFromDisk();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  DocumentStore store() => DocumentStore(
        directory: storageDir,
        temporaryDirectory: pickerTempDir,
      );

  /// A fresh notifier over the same box and the same directories: what happens
  /// when the app is killed and reopened.
  DocumentsNotifier restart() => DocumentsNotifier(box, store());

  /// A file where `file_selector` leaves it on Android: it copies the chosen
  /// file into `<cache>/<uuid>/<name>` — one directory per pick — and hands
  /// back that path. The user's own file is never reachable.
  File pickerCopy(String name, {String contents = 'settlement terms'}) {
    final dir = Directory(
      '${pickerTempDir.path}/9f1c6b2e-4d3a-4f77-9a10-000000000001',
    )..createSync(recursive: true);
    return File('${dir.path}/$name')..writeAsStringSync(contents);
  }

  /// A file where iOS leaves it: `UIDocumentPickerViewController`'s import mode
  /// copies into `<tmp>/<bundle-id>-Inbox/<name>`, one fixed directory per app
  /// rather than one per pick.
  File inboxCopy(String name, {String contents = 'settlement terms'}) {
    final dir = Directory('${pickerTempDir.path}/com.froggyeye.byebyejob-Inbox')
      ..createSync(recursive: true);
    return File('${dir.path}/$name')..writeAsStringSync(contents);
  }

  /// A file where an older version of this app left it: `file_picker` copied
  /// into `<cache>/file_picker/` on Android. Play is still serving a build that
  /// does this, so an upgrading user has these on disk.
  File legacyPickerCopy(String name, {String contents = 'settlement terms'}) {
    final dir = Directory('${pickerTempDir.path}/file_picker/1730000000000')
      ..createSync(recursive: true);
    return File('${dir.path}/$name')..writeAsStringSync(contents);
  }

  Future<StoredDocument?> attach(
    DocumentsNotifier notifier,
    File source, {
    DocumentType type = DocumentType.settlementAgreement,
    String? notes,
    DateTime? eventDate,
  }) =>
      notifier.attach(
        sourcePath: source.path,
        originalName: source.uri.pathSegments.last,
        type: type,
        notes: notes,
        eventDate: eventDate,
      );

  group('surviving a restart', () {
    test('an attached document is still there next launch', () async {
      await attach(restart(), pickerCopy('settlement.pdf'));

      final afterRestart = restart();

      expect(afterRestart.state, hasLength(1));
      expect(afterRestart.state.single.name, 'settlement.pdf');
    });

    test('the file is still there next launch too', () async {
      final first = restart();
      await attach(first, pickerCopy('offer.pdf', contents: 'the offer'));

      final afterRestart = restart();
      final restored = afterRestart.state.single;

      expect(
        File(afterRestart.pathFor(restored)).readAsStringSync(),
        'the offer',
        reason: 'an index entry is worth nothing without the file behind it',
      );
    });

    test('every field survives the round trip', () async {
      await attach(
        restart(),
        pickerCopy('redundancy-letter.pdf'),
        type: DocumentType.redundancyLetter,
        notes: 'HR said the consultation closes on the 14th',
        eventDate: DateTime(2026, 9, 14),
      );

      final restored = restart().state.single;

      expect(restored.name, 'redundancy-letter.pdf');
      expect(restored.type, DocumentType.redundancyLetter);
      expect(restored.notes, 'HR said the consultation closes on the 14th');
      expect(restored.eventDate, DateTime(2026, 9, 14));
      expect(restored.storedFileName, isNotEmpty);
    });

    test('every document type round-trips', () async {
      // The enum is serialised by name. A renamed constant would throw on
      // decode and silently empty the whole list.
      final first = restart();
      for (final type in DocumentType.values) {
        await attach(first, pickerCopy('${type.name}.pdf'), type: type);
      }

      expect(restart().state.map((d) => d.type).toSet(),
          DocumentType.values.toSet());
    });

    test('several documents keep the order they were attached in', () async {
      final first = restart();
      await attach(first, pickerCopy('contract.pdf'));
      await attach(first, pickerCopy('letter.pdf'));
      await attach(first, pickerCopy('agreement.pdf'));

      expect(restart().state.map((d) => d.name),
          ['contract.pdf', 'letter.pdf', 'agreement.pdf']);
    });
  });

  group('the picker cache copy', () {
    test('is deleted once the file is safely in app storage', () async {
      final source = pickerCopy('settlement.pdf');

      await attach(restart(), source);

      expect(source.existsSync(), isFalse,
          reason: 'the copy the picker made is the one that used to stay in '
              'the cache directory forever, delete or no delete');
    });

    test('the app keeps its own copy after deleting the picker one', () async {
      final notifier = restart();
      final stored = await attach(
        notifier,
        pickerCopy('settlement.pdf', contents: 'clause 4.2'),
      );

      final file = File(notifier.pathFor(stored!));
      expect(file.existsSync(), isTrue);
      expect(file.parent.path, storageDir.path);
      expect(file.readAsStringSync(), 'clause 4.2');
    });

    test('a file outside the temporary directory is left alone', () async {
      // On desktop the picker returns the path of the user's real file rather
      // than a copy of it. Deleting that would destroy the original.
      final userOwned = File('${tempDir.path}/their-own-contract.pdf')
        ..writeAsStringSync('the only copy');

      await attach(restart(), userOwned);

      expect(userOwned.existsSync(), isTrue);
      expect(userOwned.readAsStringSync(), 'the only copy');
    });

    test('the per-pick directory does not pile up behind the file', () async {
      // Android gives every pick its own `<cache>/<uuid>/` directory. Deleting
      // only the file inside it would leave one empty directory per attachment.
      final source = pickerCopy('settlement.pdf');
      final pickDirectory = source.parent;

      await attach(restart(), source);

      expect(pickDirectory.existsSync(), isFalse);
      expect(pickerTempDir.existsSync(), isTrue,
          reason: 'the prune stops at the temporary directory itself');
    });

    test('a directory still holding something is left standing', () async {
      final source = pickerCopy('settlement.pdf');
      final sibling = File('${source.parent.path}/other.pdf')
        ..writeAsStringSync('someone else');

      await attach(restart(), source);

      expect(source.parent.existsSync(), isTrue);
      expect(sibling.existsSync(), isTrue);
    });

    test('cancelling the Add Document dialog throws the copy away', () async {
      // Picking a file opens a dialog asking for a type and notes. Cancelling
      // it used to leave the copy in the cache with nothing aware of it.
      final abandoned = pickerCopy('settlement.pdf');

      await store().discardPickerCopy(abandoned.path);

      expect(abandoned.existsSync(), isFalse);
      expect(abandoned.parent.existsSync(), isFalse);
    });

    test('discarding leaves a file outside the temporary directory alone',
        () async {
      // The desktop case again: there the picker hands back the user's own
      // file, and a cancelled dialog must not delete it.
      final userOwned = File('${tempDir.path}/their-own-contract.pdf')
        ..writeAsStringSync('the only copy');

      await store().discardPickerCopy(userOwned.path);

      expect(userOwned.existsSync(), isTrue);
    });
  });

  group('the launch sweep', () {
    test('clears the cache directory an older version left behind', () async {
      final leftover = legacyPickerCopy('from-an-older-version.pdf');

      await store().sweepPickerLeftovers();

      expect(leftover.existsSync(), isFalse);
      expect(
        Directory('${pickerTempDir.path}/file_picker').existsSync(),
        isFalse,
      );
    });

    test('clears the iOS document-picker inbox', () async {
      final leftover = inboxCopy('abandoned-mid-pick.pdf');

      await store().sweepPickerLeftovers();

      expect(leftover.existsSync(), isFalse);
    });

    test('does not touch an export waiting on the share sheet', () async {
      // This is the whole reason the sweep names directories instead of
      // calling a plugin's own "clear temporary files": `file_picker`'s
      // emptied the entire temporary directory on iOS, and `PdfExportService`
      // writes the exported calculation into the root of it before handing the
      // path to the share sheet. The old call could truncate a file the user
      // was in the middle of sending.
      final export = File('${pickerTempDir.path}/byebyejob_export_2026.pdf')
        ..writeAsStringSync('%PDF-1.4');
      final unrelated = Directory('${pickerTempDir.path}/some_other_plugin')
        ..createSync();

      await store().sweepPickerLeftovers();

      expect(export.existsSync(), isTrue);
      expect(export.readAsStringSync(), '%PDF-1.4');
      expect(unrelated.existsSync(), isTrue);
    });

    test('a temporary directory that is not there is not a crash', () async {
      final missing = DocumentStore(
        directory: storageDir,
        temporaryDirectory: Directory('${tempDir.path}/never-created'),
      );

      await expectLater(missing.sweepPickerLeftovers(), completes);
    });
  });

  group('deleting', () {
    test('removes the file from disk, not just the card', () async {
      final notifier = restart();
      final stored = await attach(notifier, pickerCopy('settlement.pdf'));
      final path = notifier.pathFor(stored!);
      expect(File(path).existsSync(), isTrue);

      await notifier.removeDocument(stored.id);

      expect(File(path).existsSync(), isFalse);
      expect(notifier.state, isEmpty);
    });

    test('sticks across a restart', () async {
      final first = restart();
      final keep = await attach(first, pickerCopy('keep.pdf'));
      final drop = await attach(first, pickerCopy('drop.pdf'));

      await first.removeDocument(drop!.id);

      final afterRestart = restart();
      expect(afterRestart.state.map((d) => d.name), ['keep.pdf']);
      expect(File(afterRestart.pathFor(keep!)).existsSync(), isTrue);
    });

    test('leaves the other documents and their files alone', () async {
      final notifier = restart();
      final keep = await attach(notifier, pickerCopy('keep.pdf'));
      final drop = await attach(notifier, pickerCopy('drop.pdf'));

      await notifier.removeDocument(drop!.id);

      expect(File(notifier.pathFor(keep!)).existsSync(), isTrue);
    });

    test('sweeps picker cache remnants left by an older version', () async {
      final notifier = restart();
      final stored = await attach(notifier, pickerCopy('settlement.pdf'));
      // A copy from before this fix, which nothing has ever cleaned up.
      final remnant = legacyPickerCopy('from-an-older-version.pdf');

      await notifier.removeDocument(stored!.id);

      expect(remnant.existsSync(), isFalse);
    });

    test('an unknown id changes nothing', () async {
      final notifier = restart();
      await attach(notifier, pickerCopy('settlement.pdf'));

      await notifier.removeDocument('does-not-exist');

      expect(notifier.state, hasLength(1));
    });
  });

  group('an index that no longer matches the disk', () {
    /// An entry whose file is gone: a restore onto a new device brings the
    /// index but not the files, and on iOS the container path changes on every
    /// app update.
    Future<void> indexWithMissingFile() => box.put(
          'documents',
          jsonEncode([
            StoredDocument(
              id: 'ghost',
              name: 'settlement.pdf',
              type: DocumentType.settlementAgreement,
              storedFileName: 'ghost.pdf',
              uploadedAt: DateTime(2026, 8, 1),
            ).toJson(),
          ]),
        );

    test('an entry with no file behind it is dropped', () async {
      await indexWithMissingFile();

      expect(restart().state, isEmpty,
          reason: 'a card that opens nothing is worse than no card');
    });

    test('the pruned index is written back, not re-read every launch',
        () async {
      await indexWithMissingFile();

      restart();

      expect(jsonDecode(box.get('documents')!), isEmpty);
    });

    test('a missing file does not take the surviving ones with it', () async {
      final first = restart();
      final alive = await attach(first, pickerCopy('alive.pdf'));
      final doomed = await attach(first, pickerCopy('doomed.pdf'));
      File(first.pathFor(doomed!)).deleteSync();

      final afterRestart = restart();

      expect(afterRestart.state.map((d) => d.id), [alive!.id]);
    });

    test('an intact index is left exactly as written', () async {
      await attach(restart(), pickerCopy('settlement.pdf'));
      final written = box.get('documents');

      restart();

      expect(box.get('documents'), written);
    });

    test('an app update that moves the whole container keeps everything',
        () async {
      // The reason the index stores a file *name* and not a path, stated as a
      // test rather than only as a comment. On iOS the app container is a UUID
      // directory that changes on every App Store update; the OS moves the
      // contents, so the files are all still there under a new absolute path.
      //
      // An index of absolute paths would fail every existence check after an
      // update, and because the prune writes itself back, the user's entire
      // document list would be deleted — silently, on launch, unrecoverably.
      final before = restart();
      final first = await attach(before, pickerCopy('settlement.pdf'));
      final second = await attach(before, pickerCopy('contract.pdf'));

      final newContainer = Directory('${tempDir.path}/app-updated/documents')
        ..createSync(recursive: true);
      for (final file in storageDir.listSync().whereType<File>()) {
        file.renameSync(
          '${newContainer.path}/${file.uri.pathSegments.last}',
        );
      }

      final afterUpdate = DocumentsNotifier(
        box,
        DocumentStore(
          directory: newContainer,
          temporaryDirectory: pickerTempDir,
        ),
      );

      expect(afterUpdate.state.map((d) => d.id), [first!.id, second!.id]);
      expect(
        File(afterUpdate.pathFor(afterUpdate.state.first)).existsSync(),
        isTrue,
      );

      // The control: resolving against the old container — what a stored
      // absolute path amounts to — prunes the list to nothing. Without this
      // the assertion above could pass for the wrong reason.
      expect(restart().state, isEmpty);
    });
  });

  group('a first launch, and a damaged one', () {
    test('an empty box gives an empty list, not a crash', () {
      expect(restart().state, isEmpty);
    });

    test('unreadable stored data starts empty rather than throwing', () async {
      await box.put('documents', 'not json at all');

      expect(restart().state, isEmpty);
    });

    test('an entry with a missing field is treated as unreadable', () async {
      await box.put('documents', jsonEncode([
        {'id': 'x', 'name': 'settlement.pdf'}
      ]));

      expect(restart().state, isEmpty);
    });

    test('damaged data is left on disk rather than destroyed', () async {
      // If a later version can read it, deleting it here would have thrown
      // away the index for good — and the files it points at with it.
      await box.put('documents', 'not json at all');

      restart();

      expect(box.get('documents'), 'not json at all');
    });
  });

  group('what lands on disk', () {
    test('the stored name is the generated id, not the original', () async {
      final stored = await attach(restart(), pickerCopy('Settlement v2.pdf'));

      expect(stored!.storedFileName, '${stored.id}.pdf');
      expect(stored.name, 'Settlement v2.pdf',
          reason: 'the original name is what the user recognises it by');
    });

    test('a name that tries to climb out of the directory cannot', () async {
      final source = pickerCopy('escape.pdf');

      final stored = await restart().attach(
        sourcePath: source.path,
        originalName: '../../../evil.pdf',
        type: DocumentType.other,
        notes: null,
        eventDate: null,
      );

      expect(stored!.storedFileName, '${stored.id}.pdf');
      expect(storageDir.listSync().single.path,
          '${storageDir.path}/${stored.storedFileName}');
    });

    test('an extension that is not plain alphanumeric is dropped', () async {
      final source = pickerCopy('odd.p df');

      final stored = await restart().attach(
        sourcePath: source.path,
        originalName: 'odd.p df',
        type: DocumentType.other,
        notes: null,
        eventDate: null,
      );

      expect(stored!.storedFileName, stored.id);
    });

    test('documents attached in the same millisecond get separate files',
        () async {
      // The id names the file on disk. When it was the clock reading alone,
      // two attachments inside one millisecond shared a file name: the second
      // overwrote the first's file, and deleting either took both.
      final notifier = restart();
      final attached = [
        for (var i = 0; i < 8; i++)
          await attach(notifier, pickerCopy('doc$i.pdf', contents: 'body $i')),
      ];

      expect(attached.map((d) => d!.storedFileName).toSet(), hasLength(8));
      for (var i = 0; i < 8; i++) {
        expect(File(notifier.pathFor(attached[i]!)).readAsStringSync(),
            'body $i');
      }
    });

    test('a source file that is not there indexes nothing', () async {
      final notifier = restart();

      final stored = await notifier.attach(
        sourcePath: '${pickerTempDir.path}/file_picker/gone.pdf',
        originalName: 'gone.pdf',
        type: DocumentType.other,
        notes: null,
        eventDate: null,
      );

      expect(stored, isNull);
      expect(notifier.state, isEmpty,
          reason: 'a card with no file behind it is exactly what the restore '
              'prune exists to remove — do not create one');
      expect(restart().state, isEmpty);
    });
  });

  group('the screen', () {
    late MemoryBox memoryBox;

    setUp(() => memoryBox = MemoryBox());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsBoxProvider.overrideWithValue(memoryBox),
            documentStoreProvider.overrideWithValue(store()),
          ],
          child: const MaterialApp(home: DocumentsScreen()),
        ),
      );
      await tester.pump();
    }

    /// An index entry with a real file behind it, as a restart would find.
    StoredDocument seed({
      String id = 'd1',
      String name = 'settlement.pdf',
      DocumentType type = DocumentType.settlementAgreement,
      String? notes,
    }) {
      final document = StoredDocument(
        id: id,
        name: name,
        type: type,
        storedFileName: '$id.pdf',
        uploadedAt: DateTime(2026, 8, 1),
        notes: notes,
      );
      File('${storageDir.path}/${document.storedFileName}')
          .writeAsStringSync('contents');
      return document;
    }

    testWidgets('an empty list offers a way to attach one', (tester) async {
      await pump(tester);

      expect(find.text('Upload Document'), findsWidgets);
    });

    testWidgets('stored documents are rendered on open', (tester) async {
      memoryBox.put('documents',
          jsonEncode([seed(name: 'Settlement agreement.pdf').toJson()]));

      await pump(tester);

      expect(find.text('Settlement agreement.pdf'), findsOneWidget);
      expect(find.text('Settlement Agreement'), findsOneWidget);
    });

    testWidgets('a document whose file has gone is not shown', (tester) async {
      memoryBox.put(
        'documents',
        jsonEncode([
          StoredDocument(
            id: 'ghost',
            name: 'settlement.pdf',
            type: DocumentType.settlementAgreement,
            storedFileName: 'ghost.pdf',
            uploadedAt: DateTime(2026, 8, 1),
          ).toJson(),
        ]),
      );

      await pump(tester);

      expect(find.text('settlement.pdf'), findsNothing);
      expect(find.text('Upload Document'), findsWidgets);
    });

    testWidgets('notes typed against a document come back', (tester) async {
      memoryBox.put(
        'documents',
        jsonEncode([seed(notes: 'HR would not put it in writing').toJson()]),
      );

      await pump(tester);

      expect(find.text('HR would not put it in writing'), findsOneWidget);
    });
  });
}
