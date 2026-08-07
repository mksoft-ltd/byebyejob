import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_selector/file_selector.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/document.dart';
import '../../../providers/country_provider.dart';
import '../../../services/document_store.dart';

const _documentsKey = 'documents';

/// What the document picker will offer, expressed once for all three of the
/// filters the platforms actually read.
///
/// All three lists are required, not belt and braces: `file_selector_android`
/// throws `ArgumentError` unless a group that does not allow everything sets
/// `extensions` or `mimeTypes`, and `file_selector_ios` throws unless it sets
/// `uniformTypeIdentifiers` — iOS ignores extensions entirely and filters a
/// `UIDocumentPickerViewController` by UTI.
///
/// The image types here are document scans, and they cost nothing in
/// permissions: this is a document picker on both platforms, so a JPEG arrives
/// through `UIDocumentPickerViewController` / `ACTION_OPEN_DOCUMENT` rather
/// than through a photo library. Nothing in this list makes an
/// `NSPhotoLibraryUsageDescription` or `READ_MEDIA_IMAGES` necessary.
const XTypeGroup _documentTypeGroup = XTypeGroup(
  label: 'Documents',
  extensions: <String>['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'txt'],
  mimeTypes: <String>[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'image/jpeg',
    'image/png',
    'text/plain',
  ],
  uniformTypeIdentifiers: <String>[
    'com.adobe.pdf',
    'com.microsoft.word.doc',
    'org.openxmlformats.wordprocessingml.document',
    'public.jpeg',
    'public.png',
    'public.plain-text',
  ],
);

/// Resolved in `main()`, like the settings box, so the notifier can turn a
/// stored file name into a path without waiting on a future.
final documentStoreProvider = Provider<DocumentStore>((ref) {
  throw UnimplementedError('Must be overridden in main.dart');
});

final documentsProvider =
    StateNotifierProvider<DocumentsNotifier, List<StoredDocument>>((ref) {
  return DocumentsNotifier(
    ref.watch(settingsBoxProvider),
    ref.watch(documentStoreProvider),
  );
});

/// The user's attached paperwork: contracts, redundancy letters, settlement
/// agreements.
///
/// This list used to live in memory only, under a comment saying Hive would be
/// used "in production", while the files themselves stayed forever in
/// `file_picker`'s cache directory. Both halves of that were wrong in the same
/// direction: the user's "I saved it" lost the whole list on the next launch,
/// and their "I deleted it" left the settlement agreement on disk.
///
/// Now the file is copied into app-private storage on attach (see
/// [DocumentStore]) and the index is JSON in the same `settings` box that
/// holds the reminders and the country — one box to open at launch.
class DocumentsNotifier extends StateNotifier<List<StoredDocument>> {
  DocumentsNotifier(this._box, this._store) : super(const []) {
    _restore();
  }

  final Box<String> _box;
  final DocumentStore _store;

  /// Path on disk for a document in the list, for anything that wants to open
  /// or share it.
  String pathFor(StoredDocument document) =>
      _store.pathFor(document.storedFileName);

  /// Reads the index and drops anything whose file is no longer there.
  ///
  /// Runs in the constructor body rather than as an initialiser because the
  /// pruned list may need writing back, which cannot happen before `super`.
  void _restore() {
    final stored = _box.get(_documentsKey);
    if (stored == null || stored.isEmpty) return;

    late final List<StoredDocument> indexed;
    try {
      indexed = [
        for (final entry in jsonDecode(stored) as List<dynamic>)
          StoredDocument.fromJson(entry as Map<String, dynamic>),
      ];
    } catch (e) {
      // An index this app cannot read is not worth taking the screen down for,
      // and not worth deleting either — a later version may make sense of it.
      debugPrint('could not read stored documents: $e');
      return;
    }

    final present = [
      for (final document in indexed)
        if (_store.exists(document.storedFileName)) document,
    ];
    state = present;

    // A file can go missing without the app doing anything wrong — a restore
    // onto a new device brings no files with it. Showing a card that opens
    // nothing would be worse than the entry quietly going with it.
    if (present.length != indexed.length) _persist(present);
  }

  /// Copies a picked file into app storage and indexes it.
  ///
  /// Returns the stored document, or `null` if the copy failed — in which case
  /// nothing is added, so the list never shows a card with no file behind it.
  Future<StoredDocument?> attach({
    required String sourcePath,
    required String originalName,
    required DocumentType type,
    String? notes,
    DateTime? eventDate,
  }) async {
    final id = _newId();
    final storedFileName = await _store.import(
      id: id,
      sourcePath: sourcePath,
      originalName: originalName,
    );
    if (storedFileName == null) return null;

    final document = StoredDocument(
      id: id,
      name: originalName,
      type: type,
      storedFileName: storedFileName,
      uploadedAt: DateTime.now(),
      notes: notes,
      eventDate: eventDate,
    );
    _persist([...state, document]);
    return document;
  }

  /// Removes the entry *and* the file behind it.
  Future<void> removeDocument(String id) async {
    final going = state.where((d) => d.id == id).toList();
    _persist(state.where((d) => d.id != id).toList());
    for (final document in going) {
      await _store.delete(document.storedFileName);
    }
    // Anything the picker left behind on an earlier version goes with it: a
    // user deleting a settlement agreement means all of it.
    await _store.sweepPickerLeftovers();
  }

  void updateDocument(StoredDocument document) {
    _persist([
      for (final d in state)
        if (d.id == document.id) document else d,
    ]);
  }

  /// A clock reading alone is not enough here: the id also names the file on
  /// disk, so two documents attached in the same millisecond would share a
  /// file name and the second would overwrite the first's file — then deleting
  /// either would take both.
  String _newId() {
    final now = DateTime.now().millisecondsSinceEpoch;
    var id = '$now';
    var suffix = 1;
    while (state.any((d) => d.id == id)) {
      id = '$now-${suffix++}';
    }
    return id;
  }

  void _persist(List<StoredDocument> documents) {
    state = documents;
    _box.put(
      _documentsKey,
      jsonEncode([for (final d in documents) d.toJson()]),
    );
  }
}

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(documentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.documents),
        actions: [
          IconButton(
            icon: const Icon(Icons.timeline),
            onPressed: documents.isEmpty
                ? null
                : () => _showTimeline(context, documents),
            tooltip: AppStrings.timeline,
          ),
        ],
      ),
      body: documents.isEmpty
          ? _EmptyState(
              onUpload: () => _pickAndUploadDocument(context, ref),
            )
          : _DocumentsList(
              documents: documents,
              onUpload: () => _pickAndUploadDocument(context, ref),
              onDelete: (id) =>
                  ref.read(documentsProvider.notifier).removeDocument(id),
              onExplain: (doc) => context.push('/document-explainer'),
            ),
      floatingActionButton: documents.isNotEmpty
          ? FloatingActionButton(
              onPressed: () => _pickAndUploadDocument(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Future<void> _pickAndUploadDocument(
      BuildContext context, WidgetRef ref) async {
    final store = ref.read(documentStoreProvider);

    final XFile? file;
    try {
      file = await openFile(acceptedTypeGroups: const [_documentTypeGroup]);
    } catch (e) {
      debugPrint('the document picker failed: $e');
      if (context.mounted) _showAttachFailed(ScaffoldMessenger.of(context));
      return;
    }
    if (file == null) return;

    // What the picker returns is its own copy, not the user's file — Android
    // copies into `<cache>/<uuid>/`, iOS into `<tmp>/<bundle-id>-Inbox/`. From
    // here on, every path out of this method has to dispose of that copy, or
    // it becomes the permanent cache copy of a settlement agreement that this
    // screen was rebuilt to stop leaving behind.
    final sourcePath = file.path;
    if (sourcePath.isEmpty) {
      if (context.mounted) _showAttachFailed(ScaffoldMessenger.of(context));
      return;
    }
    if (!context.mounted) {
      await store.discardPickerCopy(sourcePath);
      return;
    }

    final stored = await _showDocumentDialog(
      context,
      ref,
      sourcePath: sourcePath,
      originalName: file.name,
    );

    // Cancelled, dismissed, or the copy into app storage failed. `import`
    // deletes the picker's copy only when it has safely taken its own.
    if (!stored) await store.discardPickerCopy(sourcePath);
  }

  static void _showAttachFailed(ScaffoldMessengerState messenger) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'That file could not be saved. Try attaching it again.',
        ),
      ),
    );
  }

  /// Collects the type, notes and date, then stores the file. Returns whether
  /// the document really did land in app storage, which is what tells the
  /// caller whether the picker's copy still has to be thrown away.
  Future<bool> _showDocumentDialog(
    BuildContext context,
    WidgetRef ref, {
    required String sourcePath,
    required String originalName,
  }) async {
    DocumentType selectedType = DocumentType.other;
    final notesController = TextEditingController();
    DateTime? eventDate;

    // Read before the dialog is awaited; neither may be looked up across that
    // gap, and the messenger is needed after it to report a failed copy.
    final messenger = ScaffoldMessenger.of(context);
    final documents = ref.read(documentsProvider.notifier);

    final draft = await showDialog<_DocumentDraft>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Document'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  originalName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<DocumentType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Document Type'),
                  items: DocumentType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.displayName),
                    );
                  }).toList(),
                  onChanged: (type) {
                    if (type != null) setState(() => selectedType = type);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Any relevant notes about this document',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: eventDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() => eventDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Event Date (optional)',
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      eventDate != null
                          ? AppDateUtils.formatFull(eventDate!)
                          : 'Select date',
                      style: TextStyle(
                        color: eventDate != null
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
              onPressed: () => Navigator.pop(
                context,
                _DocumentDraft(
                  type: selectedType,
                  notes: notesController.text.isEmpty
                      ? null
                      : notesController.text,
                  eventDate: eventDate,
                ),
              ),
              child: const Text(AppStrings.save),
            ),
          ],
        ),
      ),
    );

    notesController.dispose();
    if (draft == null) return false;

    final stored = await documents.attach(
      sourcePath: sourcePath,
      originalName: originalName,
      type: draft.type,
      notes: draft.notes,
      eventDate: draft.eventDate,
    );
    if (stored == null) _showAttachFailed(messenger);
    return stored != null;
  }

  void _showTimeline(BuildContext context, List<StoredDocument> documents) {
    final sortedDocs = [...documents]
      ..sort((a, b) {
        final aDate = a.eventDate ?? a.uploadedAt;
        final bDate = b.eventDate ?? b.uploadedAt;
        return aDate.compareTo(bDate);
      });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textTertiary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.timeline,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: sortedDocs.length,
                itemBuilder: (context, index) {
                  final doc = sortedDocs[index];
                  final date = doc.eventDate ?? doc.uploadedAt;
                  return _TimelineItem(
                    date: date,
                    title: doc.name,
                    type: doc.type.displayName,
                    isFirst: index == 0,
                    isLast: index == sortedDocs.length - 1,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the Add Document dialog collects, carried back through
/// `Navigator.pop` so the copy into app storage happens after the dialog is
/// gone rather than inside a button callback that outlives its own context.
class _DocumentDraft {
  const _DocumentDraft({
    required this.type,
    required this.notes,
    required this.eventDate,
  });

  final DocumentType type;
  final String? notes;
  final DateTime? eventDate;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onUpload});

  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_open,
              size: 80,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.noDocuments,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Upload contracts, letters, and agreements to keep everything organised',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textTertiary),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onUpload,
              icon: const Icon(Icons.upload_file),
              label: const Text(AppStrings.uploadDocument),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentsList extends StatelessWidget {
  const _DocumentsList({
    required this.documents,
    required this.onUpload,
    required this.onDelete,
    required this.onExplain,
  });

  final List<StoredDocument> documents;
  final VoidCallback onUpload;
  final void Function(String) onDelete;
  final void Function(StoredDocument) onExplain;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: documents.length,
      itemBuilder: (context, index) {
        final doc = documents[index];
        return _DocumentCard(
          document: doc,
          onDelete: () => onDelete(doc.id),
          onExplain: () => onExplain(doc),
        );
      },
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.document,
    required this.onDelete,
    required this.onExplain,
  });

  final StoredDocument document;
  final VoidCallback onDelete;
  final VoidCallback onExplain;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getIcon(document.type),
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        document.type.displayName,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete') onDelete();
                    if (value == 'explain') onExplain();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'explain',
                      child: Row(
                        children: [
                          Icon(Icons.psychology),
                          SizedBox(width: 8),
                          Text('Explain'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: AppColors.error)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (document.notes != null) ...[
              const SizedBox(height: 8),
              Text(
                document.notes!,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Uploaded ${AppDateUtils.formatShort(document.uploadedAt)}',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(DocumentType type) {
    switch (type) {
      case DocumentType.contract:
        return Icons.description;
      case DocumentType.redundancyLetter:
        return Icons.mail;
      case DocumentType.settlementAgreement:
        return Icons.gavel;
      case DocumentType.severanceOffer:
        return Icons.attach_money;
      case DocumentType.consultationNotes:
        return Icons.note;
      case DocumentType.other:
        return Icons.insert_drive_file;
    }
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.date,
    required this.title,
    required this.type,
    required this.isFirst,
    required this.isLast,
  });

  final DateTime date;
  final String title;
  final String type;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            AppDateUtils.formatShort(date),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 60,
                color: AppColors.surfaceVariant,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    type,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
