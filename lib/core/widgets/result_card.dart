import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.title,
    required this.amount,
    this.subtitle,
    this.icon,
    this.isHighlighted = false,
    this.onTap,
  });

  final String title;
  final String amount;
  final String? subtitle;
  final IconData? icon;
  final bool isHighlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isHighlighted ? 4 : 2,
      color: isHighlighted ? AppColors.primary : AppColors.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      color: isHighlighted
                          ? AppColors.textOnPrimary
                          : AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isHighlighted
                            ? AppColors.textOnPrimary.withValues(alpha: 0.8)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                amount,
                style: TextStyle(
                  fontSize: isHighlighted ? 32 : 24,
                  fontWeight: FontWeight.bold,
                  color: isHighlighted
                      ? AppColors.textOnPrimary
                      : AppColors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    color: isHighlighted
                        ? AppColors.textOnPrimary.withValues(alpha: 0.7)
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class BreakdownLineItem extends StatelessWidget {
  const BreakdownLineItem({
    super.key,
    required this.label,
    required this.amount,
    this.description,
    this.isSubtotal = false,
    this.isTaxFree = false,
    this.taxNote,
    this.onInfoTap,
  });

  final String label;
  final String amount;
  final String? description;
  final bool isSubtotal;
  /// @deprecated Use taxNote instead for more accurate labels
  final bool isTaxFree;
  /// Custom tax status note (e.g., "First £30k tax-free", "Taxable")
  final String? taxNote;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    // Determine what tax badge to show
    final showTaxBadge = taxNote != null || isTaxFree;
    final taxBadgeText = taxNote ?? (isTaxFree ? 'Tax-free' : null);
    final isPositiveTax = taxNote == null ||
        taxNote!.toLowerCase().contains('tax-free') ||
        taxNote!.toLowerCase().contains('first');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: isSubtotal ? 16 : 14,
                              fontWeight:
                                  isSubtotal ? FontWeight.w600 : FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (showTaxBadge && taxBadgeText != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isPositiveTax
                                  ? AppColors.success.withValues(alpha: 0.1)
                                  : AppColors.textTertiary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              taxBadgeText,
                              style: TextStyle(
                                fontSize: 10,
                                color: isPositiveTax
                                    ? AppColors.success
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                        if (onInfoTap != null) ...[
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: onInfoTap,
                            child: const Icon(
                              Icons.help_outline,
                              size: 16,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        description!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                amount,
                style: TextStyle(
                  fontSize: isSubtotal ? 18 : 14,
                  fontWeight: isSubtotal ? FontWeight.bold : FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          if (!isSubtotal)
            const Divider(height: 16),
        ],
      ),
    );
  }
}
