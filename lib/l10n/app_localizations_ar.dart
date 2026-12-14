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
    return 'تمّ كل شيء حتى $prayer، $time';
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
  String get taken => 'أخذتها';

  @override
  String get skipped => 'تخطّيتها';

  @override
  String get notSure => 'لا أذكر';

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

  @override
  String get comingSoon => 'قريبًا في هذا الإصدار';

  @override
  String get menu => 'القائمة';

  @override
  String get back => 'رجوع';

  @override
  String get menuWholeDay => 'اليوم كاملًا';

  @override
  String get menuTasks => 'المهام';

  @override
  String get menuHabits => 'العادات';

  @override
  String get menuMyState => 'حالتي';

  @override
  String get menuMuhasabah => 'المحاسبة';

  @override
  String get menuStats => 'الإحصاءات';

  @override
  String get menuSettings => 'الإعدادات';

  @override
  String get recoveryTitle => 'تعذّرت قراءة بياناتك';

  @override
  String get recoveryBody => 'لم يُحذف شيء.';

  @override
  String get recoveryExportFirst =>
      'صدّر نسخة خام من بياناتك أولًا، ثم حاول مرة أخرى.';

  @override
  String get exportRawData => 'تصدير البيانات الخام';

  @override
  String get exportedTo => 'صُدّرت إلى:';

  @override
  String get exportFailed => 'تعذّر تصدير البيانات الخام.';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get exportRawFile => 'تصدير الملف الخام';

  @override
  String get prayed => 'صلّيت';

  @override
  String get skipToday => 'تخطَّ اليوم';

  @override
  String get snooze => 'أجِّل';

  @override
  String get seeWholeDay => 'عرض اليوم كاملًا';

  @override
  String get add => 'إضافة';

  @override
  String get notTaken => 'لم آخذها';

  @override
  String doseQuestion(String time) {
    return 'هل أخذت جرعة الساعة $time؟';
  }

  @override
  String doseAt(String dose, String time) {
    return '$dose الساعة $time';
  }

  @override
  String lastTakenToday(String time) {
    return 'آخر جرعة اليوم $time';
  }

  @override
  String lastTakenYesterday(String time) {
    return 'آخر جرعة أمس $time';
  }

  @override
  String lastTakenOn(String date, String time) {
    return 'آخر جرعة $date $time';
  }

  @override
  String openUntil(String time) {
    return 'يمتد وقتها حتى $time';
  }

  @override
  String get prayItNow => 'صلِّها الآن';

  @override
  String twoRakahs(String count) {
    return 'ركعتان';
  }

  @override
  String prayedWithIt(String prayer) {
    return 'صلّيت $prayer جمعًا معها';
  }

  @override
  String axiomUntil(String name, String time) {
    return '$name حتى $time';
  }

  @override
  String pausedFor(String prayer) {
    return 'متوقف لصلاة $prayer';
  }

  @override
  String onBreakUntil(String time) {
    return 'في استراحة حتى $time';
  }

  @override
  String thenAt(String what, String time) {
    return 'بعدها: $what الساعة $time';
  }

  @override
  String thenOnly(String what) {
    return 'بعدها: $what';
  }

  @override
  String moreBefore(String count, String prayer) {
    return '$count أخرى قبل $prayer';
  }

  @override
  String listLeft(String count) {
    return 'قائمة اليوم، بقي $count';
  }

  @override
  String get begin => 'لنبدأ';

  @override
  String afterAnchor(String name) {
    return 'بعد $name';
  }

  @override
  String untilTime(String time) {
    return 'حتى $time';
  }

  @override
  String timeSpan(String start, String end) {
    return '$start–$end';
  }

  @override
  String forMinutes(String time, String minutes) {
    return '$time لمدة $minutes دقيقة';
  }

  @override
  String pathStep(String rung, String step, String of) {
    return '$rung، الخطوة $step من $of';
  }

  @override
  String get optional => 'اختياري';

  @override
  String makeUpLastNight(String name) {
    return 'اقضِ $name الليلة الماضية';
  }

  @override
  String get logPart => 'سجّل جزءًا';

  @override
  String amountOf(String logged, String target, String unit) {
    return '$logged من $target $unit';
  }

  @override
  String plusAmount(String amount, String unit) {
    return '‏+$amount $unit';
  }

  @override
  String ofCount(String done, String max) {
    return '$done من $max';
  }

  @override
  String khatmaPerDay(String pages) {
    return '$pages صفحة في اليوم';
  }

  @override
  String keepPages(String pages) {
    return 'ابقَ على $pages صفحة في اليوم';
  }

  @override
  String get freshStart => 'بداية جديدة';

  @override
  String get eidTaperChoose => 'اختر عملًا تحافظ عليه';

  @override
  String unitName(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'pages': 'صفحات',
      'verses': 'آيات',
      'rakahs': 'ركعات',
      'sessions': 'مرات',
      'prayers': 'صلوات',
      'fasts': 'أيام صيام',
      'visits': 'زيارات',
      'steps': 'خطوات',
      'nights': 'ليالٍ',
      'meals': 'وجبات',
      'L': 'لتر',
      'ml': 'مل',
      'mg': 'ملغ',
      'other': '$unit',
    });
    return '$_temp0';
  }
}
