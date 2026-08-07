import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

enum InfoCardType { info, warning, success, error }

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.message,
    this.title,
    this.type = InfoCardType.info,
    this.icon,
    this.action,
  });

  final String message;
  final String? title;
  final InfoCardType type;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon ?? _defaultIcon,
            color: _iconColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  message,
                  style: TextStyle(
                    color: _textColor.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(height: 8),
                  action!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color get _backgroundColor {
    switch (type) {
      case InfoCardType.info:
        return AppColors.info.withValues(alpha: 0.1);
      case InfoCardType.warning:
        return AppColors.warning.withValues(alpha: 0.1);
      case InfoCardType.success:
        return AppColors.success.withValues(alpha: 0.1);
      case InfoCardType.error:
        return AppColors.error.withValues(alpha: 0.1);
    }
  }

  Color get _borderColor {
    switch (type) {
      case InfoCardType.info:
        return AppColors.info.withValues(alpha: 0.3);
      case InfoCardType.warning:
        return AppColors.warning.withValues(alpha: 0.3);
      case InfoCardType.success:
        return AppColors.success.withValues(alpha: 0.3);
      case InfoCardType.error:
        return AppColors.error.withValues(alpha: 0.3);
    }
  }

  Color get _iconColor {
    switch (type) {
      case InfoCardType.info:
        return AppColors.info;
      case InfoCardType.warning:
        return AppColors.warning;
      case InfoCardType.success:
        return AppColors.success;
      case InfoCardType.error:
        return AppColors.error;
    }
  }

  Color get _textColor {
    switch (type) {
      case InfoCardType.info:
        return AppColors.primary;
      case InfoCardType.warning:
        return const Color(0xFF7B5800);
      case InfoCardType.success:
        return const Color(0xFF1B5E20);
      case InfoCardType.error:
        return const Color(0xFFC62828);
    }
  }

  IconData get _defaultIcon {
    switch (type) {
      case InfoCardType.info:
        return Icons.info_outline;
      case InfoCardType.warning:
        return Icons.warning_amber_outlined;
      case InfoCardType.success:
        return Icons.check_circle_outline;
      case InfoCardType.error:
        return Icons.error_outline;
    }
  }
}

class DisclaimerCard extends StatelessWidget {
  const DisclaimerCard({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: AppColors.textTertiary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
