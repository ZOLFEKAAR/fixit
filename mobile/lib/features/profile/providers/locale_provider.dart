import 'package:flutter/widgets.dart';

/// null means: follow the device, falling back to Arabic.
/// The choice is persisted when the Profile screen is built.
class LocaleProvider extends ChangeNotifier {
  Locale? _locale;

  Locale? get locale => _locale;

  void select(Locale locale) {
    _locale = locale;
    notifyListeners();
  }
}
