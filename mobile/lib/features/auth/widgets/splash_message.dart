import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

class SplashMessage extends StatelessWidget {
  const SplashMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    const color = AppColors.surface;
    return Semantics(
      liveRegion: true, // Screen readers announce the problem.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: AppSpacing.md),
          Text(title, textAlign: TextAlign.center, style: context.text.titleMedium?.copyWith(color: color)),
          const SizedBox(height: AppSpacing.sm),
          Text(body, textAlign: TextAlign.center, style: context.text.bodyMedium?.copyWith(color: color)),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.primary,
              ),
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
