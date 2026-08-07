import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/calculation_result.dart';
import '../../providers/entitlement_provider.dart';
import '../../services/pdf_export_service.dart';
import '../constants/app_colors.dart';
import 'pro_gate.dart';

/// "Export as PDF" under a finished calculation.
///
/// Locked, it still says exactly what it would produce and leads to the
/// paywall rather than doing nothing. The calculation itself, and every figure
/// in it, is already on screen for free — what Pro buys is the document you
/// can hand to a solicitor or send back to HR.
class ExportResultButton extends ConsumerStatefulWidget {
  const ExportResultButton({super.key, required this.result});

  final CalculationResult result;

  @override
  ConsumerState<ExportResultButton> createState() =>
      _ExportResultButtonState();
}

class _ExportResultButtonState extends ConsumerState<ExportResultButton> {
  bool _busy = false;

  Future<void> _export() async {
    if (_busy) return;
    setState(() => _busy = true);

    // Captured before the await: on iPad the share sheet is a popover and needs
    // the button's rectangle to point at, and the render object may be gone by
    // the time the PDF is built.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;

    try {
      await PdfExportService.exportAndShare(
        result: widget.result,
        shareOrigin: origin,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not create the PDF.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(isProProvider)) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.picture_as_pdf_outlined,
                      color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Export this calculation',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ProBadge(),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'A one-page PDF with the full breakdown, the tax working and '
                'the official sources the figures came from — ready to email '
                'to HR, a solicitor or Citizens Advice.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/pro'),
                  icon: const Icon(Icons.lock_open, size: 18),
                  label: const Text('Unlock with Pro'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _export,
        icon: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.picture_as_pdf_outlined, size: 18),
        label: Text(_busy ? 'Preparing PDF…' : 'Export as PDF'),
      ),
    );
  }
}
