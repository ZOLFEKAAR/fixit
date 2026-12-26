import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

/// Placeholder mark until a real logo exists.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Icon(Icons.home_repair_service, size: 56, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          context.l10n.appName,
          style: context.text.headlineMedium?.copyWith(color: AppColors.surface),
        ),
      ],
    );
  }
}
