// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'FixIt';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get restoreFailedTitle => 'تعذّر فتح حسابك';

  @override
  String get restoreFailedBody => 'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.';

  @override
  String get suspendedTitle => 'الحساب موقوف';

  @override
  String get suspendedBody => 'تم إيقاف حسابك. تواصل مع دعم FixIt.';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get screenComingNext => 'لم تُبنَ هذه الشاشة بعد.';

  @override
  String get offlineNotice => 'أنت غير متصل بالإنترنت.';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusAccepted => 'تم القبول';

  @override
  String get statusOnTheWay => 'في الطريق';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusCancelled => 'ملغى';
}
