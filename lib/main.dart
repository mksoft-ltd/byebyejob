import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/utils/screenshot_seed.dart';
import 'features/documents/screens/documents_screen.dart';
import 'providers/country_provider.dart';
import 'services/document_store.dart';
import 'services/pdf_export_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  _configureSystemBars();

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Open settings box
  final settingsBox = await Hive.openBox<String>('settings');

  // No-op unless SCREENSHOT_MODE is set on a non-release build.
  ScreenshotSeed.apply(settingsBox);

  // Drop any exported calculation PDF left in the temp directory by a previous
  // session. Those files carry salary, severance and tax figures, and nothing
  // else deletes them — the share sheet only borrows the file. Deliberately
  // not awaited: it is a best-effort sweep of a directory the OS may clear
  // anyway, and blocking first paint on it would be the wrong trade.
  unawaited(PdfExportService.clearCache());

  // Where attached documents live. Resolved up front, like the box, because
  // the container directory is only knowable at runtime and the documents
  // index stores file names relative to it.
  final documentStore = await DocumentStore.open();

  // Hygiene for the directories a document picker owns: `file_picker`'s old
  // Android cache directory, which still holds every settlement agreement
  // uploaded by an earlier version, and the `-Inbox` directory iOS hands
  // imported documents through. Not awaited: it is a best-effort sweep of
  // directories the OS may clear anyway.
  //
  // It does not call any plugin's own "clear temporary files" — `file_picker`'s
  // emptied the entire temporary directory on iOS, which is also where
  // `PdfExportService` leaves an export waiting on the share sheet.
  unawaited(documentStore.sweepPickerLeftovers());

  runApp(
    ProviderScope(
      overrides: [
        // Override the settings box provider with the actual box
        settingsBoxProvider.overrideWithValue(settingsBox),
        documentStoreProvider.overrideWithValue(documentStore),
      ],
      child: const RedundancyToolkitApp(),
    ),
  );
}

/// Draw behind the status and navigation bars, and make sure their icons stay
/// visible when we do.
///
/// Android 15 (API 35) enforces edge-to-edge for apps targeting 35 or above,
/// which this one does. Asking for it explicitly extends the same layout down
/// to the API 24–34 devices still in `minSdk` range, so the app looks the same
/// everywhere instead of only on new phones — the Play console flagged
/// exactly that against the previous release.
///
/// The overlay style deliberately sets **only icon brightness, never a bar
/// colour**. `statusBarColor` and `systemNavigationBarColor` route to
/// `Window.setStatusBarColor` / `setNavigationBarColor`, which are the
/// deprecated edge-to-edge APIs Play's second warning is about, and which do
/// nothing on API 35+ anyway. Icon brightness goes through
/// `WindowInsetsController.setSystemBarsAppearance` instead, which is the
/// current API.
///
/// Dark icons are correct here because the app ships a light theme only (see
/// `AppTheme.lightTheme`; there is no `darkTheme`), and both bars sit against
/// `AppColors.surface`, which is white. Adding a dark theme means making this
/// follow it.
void _configureSystemBars() {
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarIconBrightness: Brightness.dark, // Android
      statusBarBrightness: Brightness.light, // iOS: light background
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
  );
}
