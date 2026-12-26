import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../providers/session_provider.dart';
import '../widgets/brand_mark.dart';
import '../widgets/splash_message.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _showSpinner = false;

  @override
  void initState() {
    super.initState();
    // Fast starts show no spinner, which avoids a flicker.
    _timer = Timer(const Duration(seconds: 1), () {
      setState(() => _showSpinner = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final l = context.l10n;

    final Widget footer = switch (session.status) {
      SessionStatus.restoreFailed => SplashMessage(
          icon: Icons.wifi_off,
          title: l.restoreFailedTitle,
          body: l.restoreFailedBody,
          actionLabel: l.retry,
          onAction: session.restore,
        ),
      SessionStatus.suspended => SplashMessage(
          icon: Icons.block,
          title: l.suspendedTitle,
          body: l.suspendedBody,
          actionLabel: l.signOut,
          onAction: session.signOut,
        ),
      _ => SizedBox.square(
          dimension: AppSizes.minTouch,
          child: _showSpinner
              ? CircularProgressIndicator(
                  color: AppColors.surface,
                  semanticsLabel: l.loading,
                )
              : null,
        ),
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          // Scrolls when large text or a short screen needs it.
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const BrandMark(),
                    const SizedBox(height: AppSpacing.xxl),
                    footer,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
