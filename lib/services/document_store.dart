import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// The app-private home for the paperwork someone attaches on the Documents
/// tab, and the cleanup around it.
///
/// Two things this exists to fix, both of which left the user's mental model
/// wrong about their own files.
///
/// * `file_picker` never hands back the file the user chose. On Android it
///   copies it out of the content provider into `cache/file_picker/` and
///   returns *that* path; on iOS it copies into the temporary directory. The
///   copy belongs to the app and nothing was deleting it, so a settlement
///   agreement stayed in the cache directory permanently — including after the
///   user pressed Delete, which removed only the list entry.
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
    Future<void> Function()? platformClearPickerCache,
  }) : _platformClearPickerCache =
            platformClearPickerCache ?? _clearPickerCacheViaPlugin;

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
  final Directory temporaryDirectory;

  final Future<void> Function() _platformClearPickerCache;

  static const String _subdirectory = 'documents';

  /// The subdirectory `file_picker` creates under the cache directory on
  /// Android. iOS drops its copies straight into the temporary directory root,
  /// which is why the launch sweep also asks the plugin to clear.
  static const String _pickerCacheDirectory = 'file_picker';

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

  /// Copies the picked file into [directory] and deletes the picker's cache
  /// copy.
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

  /// Deletes `file_picker`'s own cache subdirectory if it left one.
  ///
  /// Safe to call at any time — it names one directory that belongs to the
  /// picker and touches nothing else in the temporary directory, in particular
  /// not a PDF that `PdfExportService` has just handed to the share sheet.
  Future<void> sweepPickerCache() async {
    try {
      final dir = Directory(
        '${temporaryDirectory.path}${Platform.pathSeparator}'
        '$_pickerCacheDirectory',
      );
      if (dir.existsSync()) await dir.delete(recursive: true);
    } catch (e) {
      debugPrint('could not sweep the picker cache: $e');
    }
  }

  /// One-time hygiene at launch: clears anything the picker left behind before
  /// documents were copied into app storage.
  ///
  /// This is the only place the plugin's own `clearTemporaryFiles()` is called.
  /// On Android it deletes exactly `cache/file_picker/`, but **on iOS it
  /// empties the whole temporary directory** — which is where
  /// `PdfExportService` writes the exported calculation before handing it to
  /// the share sheet. At launch nothing is mid-share, so the blast radius is
  /// the leftovers we want gone; anywhere else in the app it could truncate a
  /// file the user is in the middle of sending.
  Future<void> clearPickerCacheAtLaunch() async {
    try {
      await _platformClearPickerCache();
    } catch (e) {
      // Unimplemented off Android/iOS, and not worth taking launch down for.
      debugPrint('could not clear the picker cache: $e');
    }
    await sweepPickerCache();
  }

  static Future<void> _clearPickerCacheViaPlugin() async {
    await FilePicker.platform.clearTemporaryFiles();
  }

  /// Deletes the picker's copy, but only when it really is the picker's.
  ///
  /// On desktop `file_picker` returns the path of the user's actual file
  /// rather than a copy, so deleting whatever path came back would destroy the
  /// original. The check is that it sits inside the temporary directory, which
  /// is true of the Android and iOS copies and of nothing the user owns.
  Future<void> _deletePickerCopy(File source) async {
    try {
      if (!_isInside(source.path, temporaryDirectory.path)) return;
      await source.delete();
    } catch (e) {
      debugPrint('could not delete the picker cache copy: $e');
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
