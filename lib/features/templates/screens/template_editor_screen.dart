import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/pro_gate.dart';
import '../../../providers/country_provider.dart';
import '../../../providers/entitlement_provider.dart';
import '../data/template_data.dart';

class TemplateEditorScreen extends ConsumerStatefulWidget {
  const TemplateEditorScreen({super.key, required this.templateId});

  final String templateId;

  @override
  ConsumerState<TemplateEditorScreen> createState() =>
      _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends ConsumerState<TemplateEditorScreen> {
  late TextEditingController _nameController;
  late TextEditingController _companyController;
  late TextEditingController _recipientController;
  late TextEditingController _contentController;

  LetterTemplate? _template;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _companyController = TextEditingController();
    _recipientController = TextEditingController();
    _contentController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _recipientController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _loadTemplate() {
    final country = ref.read(countryProvider);
    final templates = TemplateData.getTemplates(country);
    _template = templates.firstWhere(
      (t) => t.id == widget.templateId,
      orElse: () => templates.first,
    );
    _contentController.text = _template!.content;
  }

  String _getPopulatedContent() {
    String content = _contentController.text;
    content = content.replaceAll('[YOUR NAME]', _nameController.text.isEmpty ? '[YOUR NAME]' : _nameController.text);
    content = content.replaceAll('[COMPANY NAME]', _companyController.text.isEmpty ? '[COMPANY NAME]' : _companyController.text);
    content = content.replaceAll('[HR/MANAGER NAME]', _recipientController.text.isEmpty ? '[HR/MANAGER NAME]' : _recipientController.text);
    content = content.replaceAll('[DATE]', DateTime.now().toString().split(' ')[0]);
    return content;
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _getPopulatedContent()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  void _shareAsEmail() {
    final content = _getPopulatedContent();
    Share.share(
      content,
      subject: _template?.title ?? 'Redundancy Letter',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Load template on first build
    if (_template == null) {
      _loadTemplate();
    }

    // Locked: the opening of the letter is still shown, faded out. Someone
    // deciding whether this is worth paying for should be able to see the
    // tone and the substance first.
    if (!ref.watch(isProProvider)) {
      return Scaffold(
        appBar: AppBar(title: Text(_template?.title ?? AppStrings.templates)),
        body: ProTeaser(
          title: _template?.title ?? 'Letter templates',
          pitch: _template?.description ??
              'Ready-to-send letters for the moments that matter.',
          bullets: const [
            'Every letter and email template for your country',
            'Fill in your name, company and recipient once',
            'Edit the wording, then copy or send it by email',
          ],
          preview: _LetterPreview(content: _template?.content ?? ''),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_template?.title ?? AppStrings.templates),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: _copyToClipboard,
            tooltip: AppStrings.copy,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareAsEmail,
            tooltip: AppStrings.share,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Personalization fields
            Text(
              'Personalise',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            _PersonField(
              controller: _nameController,
              label: 'Your Name',
              hint: 'John Smith',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),

            _PersonField(
              controller: _companyController,
              label: 'Company Name',
              hint: 'Acme Corp',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),

            _PersonField(
              controller: _recipientController,
              label: 'Recipient Name',
              hint: 'HR Department / Jane Doe',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // Preview
            Text(
              AppStrings.preview,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.surfaceVariant),
              ),
              child: SelectableText(
                _getPopulatedContent(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Edit content
            Text(
              'Edit Content',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _contentController,
              maxLines: 15,
              decoration: const InputDecoration(
                hintText: 'Letter content...',
                alignLabelWithHint: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _copyToClipboard,
                    icon: const Icon(Icons.copy),
                    label: const Text(AppStrings.copy),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _shareAsEmail,
                    icon: const Icon(Icons.email),
                    label: const Text('Email'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// The letter as it will look, for the locked state. Rendered in the same
/// container the unlocked editor uses so the preview is the real thing.
class _LetterPreview extends StatelessWidget {
  const _LetterPreview({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Text(
        content,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          height: 1.6,
        ),
      ),
    );
  }
}

class _PersonField extends StatelessWidget {
  const _PersonField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final void Function(String) onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
      onChanged: onChanged,
    );
  }
}
