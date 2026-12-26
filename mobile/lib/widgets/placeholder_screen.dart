import 'package:flutter/material.dart';

import '../core/extensions/context_extensions.dart';
import '../core/theme/app_tokens.dart';

/// Temporary destination for screens that are not built yet.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, this.notice, this.onSignOut});

  final String title;
  final String? notice;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (notice != null) Text(notice!, textAlign: TextAlign.center),
              Text(context.l10n.screenComingNext, textAlign: TextAlign.center),
              if (onSignOut != null)
                TextButton(onPressed: onSignOut, child: Text(context.l10n.signOut)),
            ],
          ),
        ),
      ),
    );
  }
}
