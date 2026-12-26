import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/session_provider.dart';
import 'features/profile/providers/locale_provider.dart';
import 'l10n/app_localizations.dart';
import 'services/auth_repository.dart';

class FixItApp extends StatefulWidget {
  const FixItApp({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<FixItApp> createState() => _FixItAppState();
}

class _FixItAppState extends State<FixItApp> {
  late final SessionProvider _session;
  late final GoRouter _router;
  final _locale = LocaleProvider();

  @override
  void initState() {
    super.initState();
    _session = SessionProvider(widget.authRepository);
    _router = createRouter(_session);
    _session.restore();
  }

  @override
  void dispose() {
    _router.dispose();
    _session.dispose();
    _locale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: widget.authRepository),
        ChangeNotifierProvider.value(value: _session),
        ChangeNotifierProvider.value(value: _locale),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locale, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appName,
          routerConfig: _router,
          locale: locale.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(const Locale('ar')),
          // Line height depends on the active language.
          builder: (context, child) => Theme(
            data: AppTheme.light(Localizations.localeOf(context)),
            child: child!,
          ),
        ),
      ),
    );
  }
}
