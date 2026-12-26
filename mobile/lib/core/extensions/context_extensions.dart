import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

extension ContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
  void dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
}
