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
  String moreBefore(int count, String n, String prayer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $n أمر قبل $prayer',
      many: 'بقي $n أمرًا قبل $prayer',
      few: 'بقيت $n أمور قبل $prayer',
      two: 'بقي أمران قبل $prayer',
      one: 'بقي أمر واحد قبل $prayer',
    );
    return '$_temp0';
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
  String forMinutes(int count, String time, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$time لمدة $minutes دقيقة',
      many: '$time لمدة $minutes دقيقة',
      few: '$time لمدة $minutes دقائق',
      two: '$time لمدة دقيقتين',
      one: '$time لمدة دقيقة واحدة',
    );
    return '$_temp0';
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
  String khatmaPerDay(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pages صفحة في اليوم',
      many: '$pages صفحة في اليوم',
      few: '$pages صفحات في اليوم',
      two: 'صفحتان في اليوم',
      one: 'صفحة واحدة في اليوم',
      zero: 'لا صفحات في اليوم',
    );
    return '$_temp0';
  }

  @override
  String keepPages(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ابقَ على $pages صفحة في اليوم',
      many: 'ابقَ على $pages صفحة في اليوم',
      few: 'ابقَ على $pages صفحات في اليوم',
      two: 'ابقَ على صفحتين في اليوم',
      one: 'ابقَ على صفحة واحدة في اليوم',
    );
    return '$_temp0';
  }

  @override
  String get freshStart => 'بداية جديدة';

  @override
  String get eidTaperChoose => 'اختر عملًا تحافظ عليه';

  @override
  String unitName(num count, String unit) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صفحة',
      many: 'صفحة',
      few: 'صفحات',
      two: 'صفحتان',
      one: 'صفحة',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آية',
      many: 'آية',
      few: 'آيات',
      two: 'آيتان',
      one: 'آية',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ركعة',
      many: 'ركعة',
      few: 'ركعات',
      two: 'ركعتان',
      one: 'ركعة',
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مرة',
      many: 'مرة',
      few: 'مرات',
      two: 'مرتان',
      one: 'مرة',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صلاة',
      many: 'صلاة',
      few: 'صلوات',
      two: 'صلاتان',
      one: 'صلاة',
    );
    String _temp5 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم صيام',
      many: 'يوم صيام',
      few: 'أيام صيام',
      two: 'يوما صيام',
      one: 'يوم صيام',
    );
    String _temp6 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'زيارة',
      many: 'زيارة',
      few: 'زيارات',
      two: 'زيارتان',
      one: 'زيارة',
    );
    String _temp7 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خطوة',
      many: 'خطوة',
      few: 'خطوات',
      two: 'خطوتان',
      one: 'خطوة',
    );
    String _temp8 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ليلة',
      many: 'ليلة',
      few: 'ليالٍ',
      two: 'ليلتان',
      one: 'ليلة',
    );
    String _temp9 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وجبة',
      many: 'وجبة',
      few: 'وجبات',
      two: 'وجبتان',
      one: 'وجبة',
    );
    String _temp10 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لتر',
      many: 'لترًا',
      few: 'لترات',
      two: 'لتران',
      one: 'لتر',
    );
    String _temp11 = intl.Intl.selectLogic(unit, {
      'pages': '$_temp0',
      'verses': '$_temp1',
      'rakahs': '$_temp2',
      'sessions': '$_temp3',
      'prayers': '$_temp4',
      'fasts': '$_temp5',
      'visits': '$_temp6',
      'steps': '$_temp7',
      'nights': '$_temp8',
      'meals': '$_temp9',
      'L': '$_temp10',
      'ml': 'مل',
      'mg': 'ملغ',
      'other': '$unit',
    });
    return '$_temp11';
  }

  @override
  String yourPace(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وتيرتك: $pages صفحة في اليوم',
      many: 'وتيرتك: $pages صفحة في اليوم',
      few: 'وتيرتك: $pages صفحات في اليوم',
      two: 'وتيرتك: صفحتان في اليوم',
      one: 'وتيرتك: صفحة واحدة في اليوم',
    );
    return '$_temp0';
  }

  @override
  String get todaysList => 'قائمة اليوم';

  @override
  String listLeftOf(String open, String all) {
    return 'بقي $open من $all';
  }

  @override
  String get listIntake => 'ما تتناوله';

  @override
  String get listHabits => 'العادات';

  @override
  String get listTasks => 'المهام';

  @override
  String get openList => 'افتح القائمة';

  @override
  String get showLess => 'اعرض أقل';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get addTaskToday => 'أضف مهمة لليوم';

  @override
  String get threeForToday => 'ثلاث مهام لليوم';

  @override
  String get noOpenTasks => 'لا مهام مفتوحة';

  @override
  String get logged => 'سُجّل';

  @override
  String get welcomeBackLife => 'أهلًا بعودتك.';

  @override
  String get welcomeBackWorship => 'أهلًا بعودتك. الحمد لله.';

  @override
  String get wellbeingQuestion => 'هل يساعدك ميزان أم يضغط عليك؟';

  @override
  String get wellbeingHelps => 'يساعدني';

  @override
  String get wellbeingPressures => 'يضغط عليّ';

  @override
  String dayDate(String weekday, String day, String month) {
    return '$weekday $day $month';
  }

  @override
  String weekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'mon': 'الإثنين',
      'tue': 'الثلاثاء',
      'wed': 'الأربعاء',
      'thu': 'الخميس',
      'fri': 'الجمعة',
      'sat': 'السبت',
      'other': 'الأحد',
    });
    return '$_temp0';
  }

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'يناير',
      'feb': 'فبراير',
      'mar': 'مارس',
      'apr': 'أبريل',
      'may': 'مايو',
      'jun': 'يونيو',
      'jul': 'يوليو',
      'aug': 'أغسطس',
      'sep': 'سبتمبر',
      'oct': 'أكتوبر',
      'nov': 'نوفمبر',
      'other': 'ديسمبر',
    });
    return '$_temp0';
  }

  @override
  String get sunrise => 'الشروق';

  @override
  String stillDay(String weekday) {
    return 'الليل، وما زال يوم $weekday';
  }

  @override
  String get asrChosenEnds => 'ينتهي وقت العصر المختار';

  @override
  String get ishaChosenEnds => 'ينتهي وقت العشاء المختار';

  @override
  String get now => 'الآن';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get iPrayedIt => 'صلّيتها';

  @override
  String get moveIt => 'نقل';

  @override
  String get newTime => 'الوقت الجديد';

  @override
  String get justToday => 'اليوم فقط';

  @override
  String get fromNowOn => 'من الآن فصاعدًا';

  @override
  String get pickNewTime => 'اختر وقتًا جديدًا';

  @override
  String get save => 'حفظ';

  @override
  String get laterChange => 'لهذا العنصر تغيير مجدول في يوم لاحق';
}
