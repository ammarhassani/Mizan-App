// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get reminderGeneric => 'تذكير';

  @override
  String reminderNamed(String name) {
    return 'تذكير: $name';
  }

  @override
  String digestTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تذكير',
      many: '$count تذكيرًا',
      few: '$count تذكيرات',
      two: 'تذكيران',
      one: 'تذكير واحد',
      zero: 'لا تذكيرات',
    );
    return '$_temp0';
  }

  @override
  String taskUpcoming(String name) {
    return 'قادم: $name';
  }

  @override
  String adhanNow(String prayer) {
    return 'حان وقت $prayer';
  }

  @override
  String axiomStarting(String name) {
    return 'يبدأ الآن: $name';
  }

  @override
  String get done => 'تم';

  @override
  String endCardUntil(String prayer, String time) {
    return 'هذا كل شيء حتى $prayer في $time.';
  }

  @override
  String get welcomeBack => 'يوم جديد. بسم الله.';

  @override
  String get alhamdulillah => 'الحمد لله';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get jumuah => 'الجمعة';

  @override
  String get taken => 'تم';

  @override
  String get skipped => 'تم التخطي';

  @override
  String get notSure => 'لست متأكدًا';

  @override
  String todaysListLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متبقٍّ اليوم',
      many: '$count متبقيًا اليوم',
      few: '$count متبقية اليوم',
      two: 'متبقّيان اليوم',
      one: 'متبقٍّ واحد اليوم',
      zero: 'لا شيء متبقٍّ اليوم',
    );
    return '$_temp0';
  }

  @override
  String factRungDone(String rung) {
    return 'تم: $rung';
  }

  @override
  String factStepReached(int step, int of) {
    return 'الخطوة $step من $of';
  }

  @override
  String factBestRun(int run) {
    return 'أطول تتابع: $run';
  }

  @override
  String factCountSinceRamadan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم منذ رمضان',
      many: '$n يومًا منذ رمضان',
      few: '$n أيام منذ رمضان',
      two: 'يومان منذ رمضان',
      one: 'يوم واحد منذ رمضان',
      zero: 'لا أيام منذ رمضان',
    );
    return '$_temp0';
  }

  @override
  String factCountSinceMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم هذا الشهر',
      many: '$n يومًا هذا الشهر',
      few: '$n أيام هذا الشهر',
      two: 'يومان هذا الشهر',
      one: 'يوم واحد هذا الشهر',
      zero: 'لا أيام هذا الشهر',
    );
    return '$_temp0';
  }
}
