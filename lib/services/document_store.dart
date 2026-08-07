import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The app-private home for the paperwork someone attaches on the Documents
/// tab, and the cleanup around it.
///
/// Two things this exists to fix, both of which left the user's mental model
/// wrong about their own files.
///
/// * The picker never hands back the file the user chose. `file_selector`
///   copies it into a directory the app owns and returns *that* path — on
///   Android `<cache>/<uuid>/<name>`, on iOS `<tmp>/<bundle-id>-Inbox/<name>`
///   via `UIDocumentPickerViewController`'s import mode. The copy belongs to
///   the app and nothing was deleting it, so a settlement agreement stayed on
///   disk permanently — including after the user pressed Delete, which removed
///   only the list entry.
/// * A cache directory is also not somewhere to *keep* a file. The OS reclaims
///   it whenever it likes, so an index pointing into it dangles.
///
/// So an attached file is copied into [directory] and the picker's copy is
/// deleted immediately afterwards.
///
/// Only the stored **file name** is ever recorded in the index, never an
/// absolute path. On iOS the app container is a UUID directory that changes
/// when the app is updated, so a stored absolute path stops resolving after
/// every App Store update — and an index that drops entries whose file is
/// missing would then quietly delete the user's whole document list. The
/// directory is resolved fresh at launch and the name joined onto it.
class DocumentStore {
  DocumentStore({
    required this.directory,
    required this.temporaryDirectory,
  });

  /// App-private subdirectory holding the attached files.
  ///
  /// Sits under `getApplicationDocumentsDirectory()`, which on Android is
  /// inside the app's internal storage and is covered by the `root`/`file`
  /// exclusions in `backup_rules.xml` and `data_extraction_rules.xml` — the
  /// same rules that already cover the Hive box. Nothing here is backed up to
  /// the cloud or transferred to a new device, deliberately: it is somebody's
  /// redundancy paperwork.
  final Directory directory;

  /// Where the picker leaves its copies. `getTemporaryDirectory()` on device.
  ///
  /// Both mobile implementations land inside this directory, which is what
  /// makes [_deletePickerCopy]'s containment check a safe test for "this is a
  /// copy the app owns" — see [_deletePickerCopy] for the desktop case it
  /// exists to refuse.
  final Directory temporaryDirectory;

  static const String _subdirectory = 'documents';

  /// Directories the picker leaves behind that can be swept by name.
  ///
  /// `file_picker` is the plugin this app used up to and including the build
  /// Play is serving; on Android it copied into `<cache>/file_picker/` and on
  /// iOS straight into the temporary directory root. Its Android directory is
  /// still swept so an upgrading user's old copies go, which is the half that
  /// can be cleaned by name.
  ///
  /// `<bundle-id>-Inbox` is where `UIDocumentPickerViewController`'s import
  /// mode puts the copy on iOS. It is one fixed directory per app rather than
  /// a fresh one per pick, so leftovers accumulate inside it rather than
  /// multiplying directories.
  static const String _legacyPickerCacheDirectory = 'file_picker';
  static const String _iosDocumentPickerInboxSuffix = '-Inbox';

  /// Resolves the real directories and makes sure the storage one exists.
  ///
  /// Called once from `main()` so the notifier can resolve paths synchronously
  /// afterwards, the same way the Hive settings box is opened up front.
  static Future<DocumentStore> open() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/$_subdirectory');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return DocumentStore(
      directory: dir,
      temporaryDirectory: await getTemporaryDirectory(),
    );
  }

  /// Absolute path of a stored document, resolved against the current
  /// container.
  String pathFor(String storedFileName) =>
      '${directory.path}${Platform.pathSeparator}$storedFileName';

  bool exists(String storedFileName) =>
      storedFileName.isNotEmpty && File(pathFor(storedFileName)).existsSync();

  /// Copies the picked file into [directory] and deletes the picker's copy.
  ///
  /// Returns the stored file name, or `null` if the copy failed — in which
  /// case nothing is indexed, so the list never claims to hold a file that is
  /// not there.
  Future<String?> import({
    required String id,
    required String sourcePath,
    required String originalName,
  }) async {
    if (sourcePath.isEmpty) return null;
    final source = File(sourcePath);
    if (!source.existsSync()) return null;

    final storedFileName = _storedFileName(id, originalName);
    try {
      if (!directory.existsSync()) {
        await directory.create(recursive: true);
      }
      await source.copy(pathFor(storedFileName));
    } catch (e) {
      debugPrint('could not store attached document: $e');
      return null;
    }

    // Only after the copy succeeded, and in its own guard: a cache copy that
    // refuses to delete must not cost the user the attachment.
    await _deletePickerCopy(source);
    return storedFileName;
  }

  /// Deletes a picker copy the user decided not to keep.
  ///
  /// The gap this closes: picking a file opens a dialog asking for a type and
  /// notes, and cancelling that dialog used to leave the copy sitting in the
  /// cache with nothing in the app aware of it. Cleaning up at the point the
  /// path goes out of scope beats sweeping for it later, because the picker's
  /// Android directory is named from a hash of the source URI and cannot be
  /// recognised by name afterwards.
  Future<void> discardPickerCopy(String sourcePath) async {
    if (sourcePath.isEmpty) return;
    await _deletePickerCopy(File(sourcePath));
  }

  /// Removes a stored document from disk. Best-effort: a file that will not
  /// delete must not stop the entry leaving the list.
  Future<void> delete(String storedFileName) async {
    if (storedFileName.isEmpty) return;
    try {
      final file = File(pathFor(storedFileName));
      if (file.existsSync()) await file.delete();
    } catch (e) {
      debugPrint('could not delete stored document: $e');
    }
  }

  /// Deletes the directories the picker owns inside the temporary directory.
  ///
  /// Safe to call at any time, and deliberately narrow. It names directories
  /// that belong to a picker and **never touches a file sitting in the
  /// temporary directory root**, which is where `PdfExportService` writes an
  /// exported calculation before handing it to the share sheet. The previous
  /// version of this app called `file_picker`'s own `clearTemporaryFiles()` at
  /// launch, which on iOS empties the whole temporary directory — that is
  /// exactly the blast radius this avoids, and it is why the sweep is also
  /// safe to run from the delete path.
  Future<void> sweepPickerLeftovers() async {
    try {
      if (!temporaryDirectory.existsSync()) return;
      for (final entity in temporaryDirectory.listSync(followLinks: false)) {
        if (entity is! Directory) continue;
        final name = entity.uri.pathSegments
            .lastWhere((segment) => segment.isNotEmpty, orElse: () => '');
        final isPickerDirectory = name == _legacyPickerCacheDirectory ||
            name.endsWith(_iosDocumentPickerInboxSuffix);
        if (!isPickerDirectory) continue;
        try {
          await entity.delete(recursive: true);
        } catch (e) {
          debugPrint('could not sweep $name: $e');
        }
      }
    } catch (e) {
      debugPrint('could not sweep the picker leftovers: $e');
    }
  }

  /// Deletes the picker's copy, but only when it really is the picker's.
  ///
  /// On desktop `file_selector` returns the path of the user's actual file
  /// rather than a copy, so deleting whatever path came back would destroy the
  /// original. The check is that it sits inside the temporary directory, which
  /// is true of the Android copy (`<cache>/<uuid>/<name>`) and the iOS one
  /// (`<tmp>/<bundle-id>-Inbox/<name>`) and of nothing the user owns.
  Future<void> _deletePickerCopy(File source) async {
    try {
      if (!_isInside(source.path, temporaryDirectory.path)) return;
      if (source.existsSync()) await source.delete();
    } catch (e) {
      debugPrint('could not delete the picker cache copy: $e');
      return;
    }
    await _pruneEmptyPickerDirectories(source.parent);
  }

  /// Removes the directory the picker made for that one file, and its parents,
  /// while they are empty.
  ///
  /// Android gives every pick its own `<cache>/<uuid>/` directory, so deleting
  /// the file alone would leave an empty directory behind per attachment.
  /// Only ever removes an **empty** directory strictly inside the temporary
  /// directory, so it cannot reach the temporary directory itself, an export
  /// waiting on the share sheet, or anything in app storage.
  Future<void> _pruneEmptyPickerDirectories(Directory start) async {
    var dir = start;
    while (_isInside(dir.path, temporaryDirectory.path)) {
      try {
        if (!dir.existsSync()) return;
        if (dir.listSync(followLinks: false).isNotEmpty) return;
        final parent = dir.parent;
        await dir.delete();
        dir = parent;
      } catch (e) {
        debugPrint('could not prune the picker directory: $e');
        return;
      }
    }
  }

  static bool _isInside(String childPath, String parentPath) {
    final separator = Platform.pathSeparator;
    final parent =
        parentPath.endsWith(separator) ? parentPath : '$parentPath$separator';
    return childPath.startsWith(parent);
  }

  /// `<id>.<ext>`: the id is generated, and the extension is whitelisted down
  /// to plain lowercase alphanumerics so nothing the user named a file can
  /// steer where it lands. The original name is kept in the index, for display.
  static String _storedFileName(String id, String originalName) {
    final dot = originalName.lastIndexOf('.');
    if (dot <= 0 || dot == originalName.length - 1) return id;
    final extension = originalName.substring(dot + 1).toLowerCase();
    if (extension.length > 8) return id;
    if (!RegExp(r'^[a-z0-9]+$').hasMatch(extension)) return id;
    return '$id.$extension';
  }
}
