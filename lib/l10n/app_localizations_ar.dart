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
    String _temp11 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قرص',
      many: 'قرصًا',
      few: 'أقراص',
      two: 'قرصان',
      one: 'قرص',
    );
    String _temp12 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كبسولة',
      many: 'كبسولة',
      few: 'كبسولات',
      two: 'كبسولتان',
      one: 'كبسولة',
    );
    String _temp13 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كيس',
      many: 'كيسًا',
      few: 'أكياس',
      two: 'كيسان',
      one: 'كيس',
    );
    String _temp14 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حبة',
      many: 'حبة',
      few: 'حبات',
      two: 'حبتان',
      one: 'حبة',
    );
    String _temp15 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قطرة',
      many: 'قطرة',
      few: 'قطرات',
      two: 'قطرتان',
      one: 'قطرة',
    );
    String _temp16 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بخة',
      many: 'بخة',
      few: 'بخات',
      two: 'بختان',
      one: 'بخة',
    );
    String _temp17 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حقنة',
      many: 'حقنة',
      few: 'حقن',
      two: 'حقنتان',
      one: 'حقنة',
    );
    String _temp18 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم',
      many: 'يومًا',
      few: 'أيام',
      two: 'يومان',
      one: 'يوم',
    );
    String _temp19 = intl.Intl.selectLogic(unit, {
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
      'g': 'غ',
      'IU': 'وحدة دولية',
      'mcg': 'مكغ',
      'tablet': '$_temp11',
      'capsule': '$_temp12',
      'sachet': '$_temp13',
      'pill': '$_temp14',
      'drop': '$_temp15',
      'puff': '$_temp16',
      'injection': '$_temp17',
      'days': '$_temp18',
      'other': '$unit',
    });
    return '$_temp19';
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
  String dayDateYear(String weekday, String day, String month, String year) {
    return '$weekday $day $month $year';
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

  @override
  String get editorKindTitle => 'ماذا تريد أن تضيف؟';

  @override
  String get kindIntake => 'ما تتناوله: دواء أو مكمّل أو ماء';

  @override
  String get kindHabit => 'عادة أبنيها';

  @override
  String get kindTask => 'مهمة أنجزها';

  @override
  String get editorNameTitle => 'ما اسمه؟';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get orPickOne => 'أو ابدأ بواحد من هذه';

  @override
  String get nameNeeded => 'اكتب له اسمًا';

  @override
  String get next => 'التالي';

  @override
  String get hasTimeTitle => 'هل له وقت محدد؟';

  @override
  String get hasTimeYes => 'نعم، له وقت';

  @override
  String get hasTimeNo => 'لا، في أي وقت';

  @override
  String get anytimeTitle => 'متى يُستحق؟';

  @override
  String get periodDay => 'في أي وقت من اليوم';

  @override
  String get periodWeek => 'في أي وقت من الأسبوع';

  @override
  String get periodMonth => 'في أي وقت من الشهر';

  @override
  String get timingTitle => 'متى؟';

  @override
  String timingNumber(String n) {
    return 'الوقت $n';
  }

  @override
  String get modeFixed => 'في وقت محدد';

  @override
  String get modeWindow => 'بين وقتين';

  @override
  String get modeAfter => 'بعد حدث';

  @override
  String get refClock => 'ساعة محددة';

  @override
  String get refEvent => 'حول حدث';

  @override
  String get windowFrom => 'من';

  @override
  String get windowUntil => 'حتى';

  @override
  String get hourName => 'الساعة';

  @override
  String get minuteName => 'الدقيقة';

  @override
  String get offsetName => 'كم قبله أو بعده';

  @override
  String get offsetNone => 'في وقته';

  @override
  String offsetBefore(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبله بـ$minutes دقيقة',
      many: 'قبله بـ$minutes دقيقة',
      few: 'قبله بـ$minutes دقائق',
      two: 'قبله بدقيقتين',
      one: 'قبله بدقيقة',
    );
    return '$_temp0';
  }

  @override
  String offsetAfter(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعده بـ$minutes دقيقة',
      many: 'بعده بـ$minutes دقيقة',
      few: 'بعده بـ$minutes دقائق',
      two: 'بعده بدقيقتين',
      one: 'بعده بدقيقة',
    );
    return '$_temp0';
  }

  @override
  String get durationName => 'مدته';

  @override
  String get durationNone => 'بلا مدة محددة';

  @override
  String minutesLong(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$minutes دقيقة',
      many: '$minutes دقيقة',
      few: '$minutes دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get endTimeAdd => 'أضف وقتًا يُنجز قبله';

  @override
  String get endTimeLabel => 'يُنجز قبل';

  @override
  String get endTimeNone => 'بلا وقت ينتهي إليه';

  @override
  String get addTiming => 'أضف وقتًا آخر';

  @override
  String get removeTiming => 'احذف هذا الوقت';

  @override
  String anchorPrayerEnds(String prayer) {
    return 'انتهاء وقت $prayer';
  }

  @override
  String get afterSunrise => 'بعد الشروق';

  @override
  String anchorStarts(String name) {
    return 'بداية $name';
  }

  @override
  String anchorEnds(String name) {
    return 'نهاية $name';
  }

  @override
  String anchorDone(String name) {
    return 'إتمام $name';
  }

  @override
  String get dislikedNote => 'هذا وقت تُكره فيه صلاة التطوع';

  @override
  String useTimeInstead(String time) {
    return 'استخدم $time بدلًا منه';
  }

  @override
  String get repeatTitle => 'كم مرة؟';

  @override
  String get repeatOnce => 'مرة واحدة';

  @override
  String get repeatDaily => 'كل يوم';

  @override
  String get repeatWeekdays => 'في أيام أختارها';

  @override
  String get repeatTimesPer => 'عددًا من المرات';

  @override
  String get repeatEveryN => 'كل بضعة أيام';

  @override
  String get repeatMonthly => 'شهريًا في تاريخ';

  @override
  String get repeatHijri => 'شهريًا في تاريخ هجري';

  @override
  String get repeatLinked => 'في أيام عنصر آخر';

  @override
  String timesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مرة',
      many: '$n مرة',
      few: '$n مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get perWeek => 'في الأسبوع';

  @override
  String get perMonth => 'في الشهر';

  @override
  String everyNDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $n يوم',
      many: 'كل $n يومًا',
      few: 'كل $n أيام',
      two: 'كل يومين',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String dayOfMonth(String day) {
    return 'اليوم $day';
  }

  @override
  String get whichItem => 'أي عنصر؟';

  @override
  String get startsOn => 'يبدأ';

  @override
  String get onDay => 'في يوم';

  @override
  String get endNone => 'بلا تاريخ انتهاء';

  @override
  String get endOn => 'ينتهي في تاريخ';

  @override
  String get detailsTitle => 'التفاصيل';

  @override
  String get amountTick => 'علامة فقط';

  @override
  String get amountCount => 'عدد';

  @override
  String get amountMeasure => 'كمية';

  @override
  String get unitLabel => 'الوحدة';

  @override
  String unitIs(String unit) {
    return 'يُحسب بـ$unit';
  }

  @override
  String get targetLabel => 'الهدف في اليوم (اختياري)';

  @override
  String get quickAddsLabel => 'إضافات سريعة، تفصل بينها فواصل';

  @override
  String get critical => 'حرج';

  @override
  String get criticalHint => 'قواعد الدواء: تذكير خاص به وإجابات واضحة';

  @override
  String get lockScreenName => 'أظهر الاسم على شاشة القفل';

  @override
  String get habitClassTitle => 'ما نوع العادة؟';

  @override
  String get classWorship => 'عبادة';

  @override
  String get classLife => 'حياة';

  @override
  String get floorTitle => 'ابدأ بـ';

  @override
  String get nightWird => 'ورد ليلي';

  @override
  String get nightWirdHint => 'يُقضى في الصباح التالي حتى الظهر';

  @override
  String get notesLabel => 'ملاحظات';

  @override
  String get placeLabel => 'المكان';

  @override
  String get deadlineNone => 'بلا موعد نهائي';

  @override
  String get deadlineOn => 'يُنجز قبل تاريخ';

  @override
  String get reminderTitle => 'ذكّرني';

  @override
  String get reminderNone => 'بلا تذكير';

  @override
  String hoursBefore(int count, String hours) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبله بـ$hours ساعة',
      many: 'قبله بـ$hours ساعة',
      few: 'قبله بـ$hours ساعات',
      two: 'قبله بساعتين',
      one: 'قبله بساعة',
    );
    return '$_temp0';
  }

  @override
  String get dayBefore => 'قبله بيوم';

  @override
  String get allowedDuringTitle => 'يمكن أن يظهر أثناء';

  @override
  String get makeHabit => 'اجعله عادة';

  @override
  String get remindersOff =>
      'حُفظ. التذكيرات متوقفة الآن، ويمكنك تشغيلها من الإعدادات.';

  @override
  String get errNoTimes => 'أضف وقتًا، أو اختر في أي وقت';

  @override
  String get errUnit => 'الكمية تحتاج إلى وحدة';

  @override
  String get errTarget => 'يجب أن يكون الهدف أكثر من صفر';

  @override
  String get errWeekdays => 'اختر يومًا واحدًا على الأقل';

  @override
  String get errHijriDays => 'اختر يومًا هجريًا';

  @override
  String get errOnceDate => 'هذا اليوم قبل البداية';

  @override
  String get errCannotSave => 'لا يمكن حفظه بعد';

  @override
  String get menuCommitments => 'التزاماتي';

  @override
  String get commitmentsNone =>
      'لا شيء ثابتًا بعد. يمكنك إضافة العمل أو الدراسة هنا.';

  @override
  String get addCommitment => 'أضف التزامًا';

  @override
  String get commitmentChanges => 'تغييرات';

  @override
  String get axiomTitle => 'التزام ثابت';

  @override
  String get axiomDays => 'في هذه الأيام';

  @override
  String axiomBlockNumber(String n) {
    return 'الفترة $n';
  }

  @override
  String get addBlock => 'أضف فترة أخرى';

  @override
  String get removeBlock => 'احذف هذه الفترة';

  @override
  String get travelTitle => 'وقت الذهاب والعودة';

  @override
  String get travelBefore => 'قبلها';

  @override
  String get travelAfter => 'بعدها';

  @override
  String get travelNone => 'بلا';

  @override
  String get breaksTitle => 'فترات الصلاة';

  @override
  String breakLength(String prayer) {
    return 'استراحة $prayer';
  }

  @override
  String breakAtSet(String prayer) {
    return 'حدّد وقتًا لـ$prayer';
  }

  @override
  String breakAtUse(String prayer) {
    return 'ابدأ استراحة $prayer مع الصلاة';
  }

  @override
  String breakAtLabel(String prayer) {
    return 'تبدأ استراحة $prayer عند';
  }

  @override
  String exceptionsTitle(String name) {
    return 'تغييرات $name';
  }

  @override
  String get exOffToday => 'إجازة اليوم';

  @override
  String get exHoursToday => 'ساعات مختلفة اليوم';

  @override
  String get exPeriod => 'فترة استثناء';

  @override
  String get exSetHours => 'اعتمد هذه الساعات';

  @override
  String get exFirstDay => 'أول يوم';

  @override
  String get exLastDay => 'آخر يوم';

  @override
  String get exPeriodOff => 'إجازة';

  @override
  String get exPeriodHours => 'ساعات مختلفة';

  @override
  String get exApply => 'طبّق';

  @override
  String get exUpcoming => 'القادم';

  @override
  String get exNone => 'لا تغييرات قادمة.';

  @override
  String exRowHours(String start, String end) {
    return 'الساعات من $start إلى $end';
  }

  @override
  String exRowRange(String from, String to) {
    return '$from إلى $to';
  }

  @override
  String exRowDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get exUndo => 'تراجع';

  @override
  String get exUndoPeriod => 'تراجع عن الفترة';

  @override
  String get holdForChanges => 'اضغط مطولًا للتغييرات';

  @override
  String get tasksForToday => 'لليوم';

  @override
  String get tasksStillOpen => 'ما زال مفتوحًا';

  @override
  String get tasksComingUp => 'قريبًا';

  @override
  String get dueToday => 'موعده اليوم';

  @override
  String get newTask => 'مهمة جديدة';

  @override
  String get tasksNone => 'لا مهام بعد';

  @override
  String get pickForToday => 'اختَرها لليوم';

  @override
  String get notToday => 'ليس اليوم';

  @override
  String taskWhen(String day, String time) {
    return '$day، $time';
  }

  @override
  String get ownHabit => 'عادة من اختيارك';

  @override
  String get yourHabits => 'عاداتك';

  @override
  String get startAPath => 'ابدأ مسارًا';

  @override
  String get anyTime => 'في أي وقت';

  @override
  String ifThen(String when, String what) {
    return '$when، $what';
  }

  @override
  String habitPlan(String path, String floor) {
    String _temp0 = intl.Intl.selectLogic(path, {
      'quran_wird': 'سأقرأ $floor',
      'qiyam': 'سأقوم الليل بـ$floor',
      'rawatib': 'سأصلي $floor من السنن الرواتب',
      'duha': 'سأصلي $floor من الضحى',
      'adhkar_morning': 'سأقول أذكار الصباح $floor',
      'adhkar_evening': 'سأقول أذكار المساء $floor',
      'tasbih_after_prayer': 'سأسبّح بعد $floor',
      'fast_mon_thu': 'سأصوم $floor',
      'ayyam_al_beed_path': 'سأصوم $floor',
      'gym_visits': 'سأذهب إلى النادي الرياضي $floor',
      'walking_steps': 'سأبلغ هدف خطواتي $floor',
      'reading_pages': 'سأقرأ $floor',
      'sleep_bedtime': 'سآوي إلى فراشي في موعدي $floor',
      'other': 'سأحافظ عليها: $floor',
    });
    return '$_temp0';
  }

  @override
  String timesPer(String period, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مرة في الأسبوع',
      many: '$n مرة في الأسبوع',
      few: '$n مرات في الأسبوع',
      two: 'مرتين في الأسبوع',
      one: 'مرة في الأسبوع',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مرة في الشهر',
      many: '$n مرة في الشهر',
      few: '$n مرات في الشهر',
      two: 'مرتين في الشهر',
      one: 'مرة في الشهر',
    );
    String _temp2 = intl.Intl.selectLogic(period, {
      'week': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String onWeekdays(String days) {
    return 'يوم $days';
  }

  @override
  String onHijriDays(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في الأيام $days من كل شهر هجري',
      many: 'في الأيام $days من كل شهر هجري',
      few: 'في الأيام $days من كل شهر هجري',
      two: 'في اليومين $days من كل شهر هجري',
      one: 'في اليوم $days من كل شهر هجري',
    );
    return '$_temp0';
  }

  @override
  String headStart(String done, String of) {
    return 'أنجزت من قبل $done من $of';
  }

  @override
  String unitSpan(String unit, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n أسبوع',
      many: '$n أسبوعًا',
      few: '$n أسابيع',
      two: 'أسبوعين',
      one: 'أسبوع واحد',
      zero: '$n أسبوع',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n شهر',
      many: '$n شهرًا',
      few: '$n أشهر',
      two: 'شهرين',
      one: 'شهر واحد',
      zero: '$n شهر',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومين',
      one: 'يوم واحد',
      zero: '$n يوم',
    );
    String _temp3 = intl.Intl.selectLogic(unit, {
      'week': '$_temp0',
      'month': '$_temp1',
      'other': '$_temp2',
    });
    return '$_temp3';
  }

  @override
  String consistencyLine(String done, String span) {
    return '$done من آخر $span';
  }

  @override
  String reservesLeft(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $n يوم احتياط هذا الشهر الهجري',
      many: 'بقي $n يوم احتياط هذا الشهر الهجري',
      few: 'بقيت $n أيام احتياط هذا الشهر الهجري',
      two: 'بقي يوما احتياط هذا الشهر الهجري',
      one: 'بقي يوم احتياط واحد هذا الشهر الهجري',
      zero: 'تتجدد أيام الاحتياط مع الشهر الهجري القادم',
    );
    return '$_temp0';
  }

  @override
  String runNow(String span) {
    return 'المواظبة الحالية: $span';
  }

  @override
  String runLongest(String span) {
    return 'أطول مواظبة: $span';
  }

  @override
  String rungSoFar(String amount) {
    return '$amount حتى الآن';
  }

  @override
  String rungToGo(String amount) {
    return 'بقي $amount';
  }

  @override
  String paceLeft(String per, int count, String n, String floor) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بمعدل $floor كل ليلة، بقيت $n ليلة تقريبًا',
      many: 'بمعدل $floor كل ليلة، بقيت $n ليلة تقريبًا',
      few: 'بمعدل $floor كل ليلة، بقيت $n ليالٍ تقريبًا',
      two: 'بمعدل $floor كل ليلة، بقيت ليلتان تقريبًا',
      one: 'بمعدل $floor كل ليلة، بقيت ليلة واحدة تقريبًا',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بمعدل $floor كل يوم، بقي $n يوم تقريبًا',
      many: 'بمعدل $floor كل يوم، بقي $n يومًا تقريبًا',
      few: 'بمعدل $floor كل يوم، بقيت $n أيام تقريبًا',
      two: 'بمعدل $floor كل يوم، بقي يومان تقريبًا',
      one: 'بمعدل $floor كل يوم، بقي يوم واحد تقريبًا',
    );
    String _temp2 = intl.Intl.selectLogic(per, {
      'night': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get pathDone => 'بلغت كل مراحل هذا المسار';

  @override
  String readyFor(String floor) {
    return 'هل أنت مستعد لـ$floor؟';
  }

  @override
  String get stepUpYes => 'نعم، من اليوم';

  @override
  String get graduateWhy =>
      'حافظت عليها أسابيع. إن جعلتها عادة راسخة توقفت بطاقاتها وبقيت في قائمة اليوم.';

  @override
  String get graduate => 'اجعلها عادة راسخة';

  @override
  String get graduatedNote => 'عادة راسخة: تجدها في قائمة اليوم';

  @override
  String get habitModeTitle => 'طريقة المتابعة';

  @override
  String get modeNormal => 'عادية';

  @override
  String get modeNoNumbers => 'سجّل الإنجاز فقط، بلا أرقام';

  @override
  String get modePaused => 'متوقفة مؤقتًا';

  @override
  String get aMonth => 'في الشهر';

  @override
  String get taperTitle => 'حافظ على عمل واحد من رمضان';

  @override
  String get taperHint => 'يبقى على أصغر مقدار له، ويبقى غيره كما هو.';

  @override
  String get taperKeep => 'أحافظ على هذا';

  @override
  String get stateExcused => 'عذر شرعي';

  @override
  String get stateSick => 'مرض';

  @override
  String get stateTravelling => 'سفر';

  @override
  String get stateRoad => 'على الطريق';

  @override
  String get stateStaying => 'نازل في مدينة';

  @override
  String get stateRoadLine => 'سفر، على الطريق';

  @override
  String get stateStayingLine => 'سفر، نازل في مدينة';

  @override
  String get statePlannedEnd => 'موعد الانتهاء المتوقع، إن وُجد';

  @override
  String get stateNoEnd => 'بلا موعد';

  @override
  String stateUntil(String date) {
    return 'حتى $date';
  }

  @override
  String get stateCovers => 'ما يشمله';

  @override
  String get stateExcusedNote =>
      'تُخفى الصلوات والصيام، وتبقى أوقات الصلاة مرجعًا لمواعيد عناصرك.';

  @override
  String get stateFastOptional => 'بطاقات الصيام اختيارية.';

  @override
  String get stateFourDays =>
      'من نوى الإقامة أكثر من أربعة أيام: يُتمّ الصلاة ولا يجمع';

  @override
  String stateHadith(String n) {
    return 'قال النبي ﷺ: «إذا مرض العبد أو سافر كتب الله له مثل ما كان يعمل مقيمًا صحيحًا» (البخاري $n)';
  }

  @override
  String get stateHope =>
      'يُرجى الأجر الكامل لمن علم الله من قلبه أنه لولا العذر لصلّى (ابن باز).';

  @override
  String get stateQuran => 'إيقاف عادات القرآن وقت العذر';

  @override
  String get stateQuranNote =>
      'القراءة عن ظهر قلب جائزة (ابن باز). ويجيزها ابن عثيمين، ويرى الأحوط ألا تكون إلا لحاجة، ومن الحاجة قراءة الورد اليومي. ولا يُمسّ المصحف مباشرة، فإن احتيج إليه فمن وراء حائل كالقفازين (ابن باز).';

  @override
  String get stateFromTomorrow => 'من الغد';

  @override
  String get onboardingLanguageTitle => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get onboardingLocationTitle => 'أين أنت؟';

  @override
  String get onboardingLocationHint => 'تُحسب مواقيت الصلاة لهذا المكان.';

  @override
  String get useMyLocation => 'استخدم موقعي';

  @override
  String get locating => 'جارٍ تحديد موقعك…';

  @override
  String get locationFound => 'يُستخدم موقع هذا الهاتف.';

  @override
  String get locationDenied =>
      'الموقع غير مسموح لميزان. ابحث عن مدينتك بدلًا من ذلك.';

  @override
  String get locationUnavailable =>
      'تعذّرت قراءة موقعك. ابحث عن مدينتك بدلًا من ذلك.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get searchCity => 'ابحث عن مدينتك';

  @override
  String get noCityFound => 'لا مدينة بهذا الاسم';

  @override
  String get chooseLocation => 'اختر مدينة أو استخدم موقعك.';

  @override
  String get savedPlace => 'المكان المحفوظ';

  @override
  String get phonePlace => 'موقع هذا الهاتف';

  @override
  String useSuggestedMethod(String method) {
    return 'استخدم طريقة «$method» المقترحة لهذا المكان';
  }

  @override
  String get onboardingMethodTitle => 'طريقة حساب مواقيت الصلاة';

  @override
  String get methodSuggested => 'الأولى هي المقترحة لمكانك، ويمكنك تغييرها.';

  @override
  String get keptPrayersTitle => 'ما الصلوات التي تحافظ عليها بانتظام؟';

  @override
  String get keptPrayersHint => 'تُقترح العادات الجديدة بعد هذه الصلوات.';

  @override
  String get commitmentsTitle => 'هل تعمل أو تدرس أو تذهب إلى المدرسة؟';

  @override
  String get commitmentsHint => 'أضف الأيام والساعات، وسيخطّط ميزان حولها.';

  @override
  String get skip => 'تخطي';

  @override
  String get habitsTitle => 'اختر من عادة إلى ثلاث عادات';

  @override
  String get habitsHint =>
      'تبدأ كلٌّ منها بأصغر مقدار، ويمكنك إضافة المزيد لاحقًا.';

  @override
  String get extrasTitle => 'هل تريد إضافة شيء آخر؟';

  @override
  String get extrasHint =>
      'يمكنك إضافة الأدوية والمكمّلات والمهام الآن أو لاحقًا.';

  @override
  String get honestTitle => 'قبل أن تبدأ';

  @override
  String get honestHabits =>
      'تحتاج معظم العادات من شهرين إلى خمسة أشهر، وانقطاع يومٍ لن يمحو تقدّمك.';

  @override
  String get privacyLine => 'كل شيء يبقى على هذا الهاتف.';

  @override
  String calcMethod(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'ummAlQura': 'أم القرى، مكة المكرمة',
      'muslimWorldLeague': 'رابطة العالم الإسلامي',
      'egyptian': 'الهيئة المصرية العامة للمساحة',
      'karachi': 'جامعة العلوم الإسلامية، كراتشي',
      'northAmerica': 'الجمعية الإسلامية لأمريكا الشمالية',
      'moonsightingCommittee': 'لجنة رؤية الهلال',
      'dubai': 'دبي',
      'gulfRegion': 'منطقة الخليج',
      'kuwait': 'الكويت',
      'qatar': 'قطر',
      'singapore': 'سنغافورة',
      'indonesian': 'إندونيسيا',
      'turkiye': 'تركيا (رئاسة الشؤون الدينية)',
      'tehran': 'معهد الجيوفيزياء، طهران',
      'jafari': 'الشيعة الإثنا عشرية (معهد ليفا، قم)',
      'jordan': 'الأردن',
      'morocco': 'المغرب',
      'algerian': 'الجزائر',
      'tunisia': 'تونس',
      'france': 'فرنسا (UOIF)',
      'russia': 'روسيا',
      'portugal': 'البرتغال',
      'other': 'رابطة العالم الإسلامي',
    });
    return '$_temp0';
  }

  @override
  String get settingsReview => 'راجع إعدادات الصلاة';

  @override
  String get settingsReviewNote =>
      'تعذّرت قراءة إعدادات الصلاة المحفوظة، فستُستبدل: يبدأ التعديل من الإعدادات الافتراضية، وحتى تختار تُحسب أوقات الصلاة بطريقة رابطة العالم الإسلامي.';

  @override
  String get settingsPrayer => 'إعدادات الصلاة';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsHijri => 'تعديل التاريخ الهجري';

  @override
  String get hijriAsCalculated => 'كما حُسب';

  @override
  String get settingsDigits => 'الأرقام';

  @override
  String get digitsWestern => 'الأرقام الغربية';

  @override
  String get digitsArabic => 'الأرقام العربية';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'حسب الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsHaptics => 'الاهتزاز عند اللمس';

  @override
  String get settingsCalm => 'الوضع الهادئ';

  @override
  String get settingsCalmNote =>
      'يخفي التتابع والاحتفاء، ويوقف الحركة، ولا يُبقي من الإشعارات إلا المهم: الجرعات المهمة والمهام ذات الموعد والأذان.';

  @override
  String get settingsWellbeing => 'اسألني أحيانًا هل يعينني ميزان أم يضغط عليّ';

  @override
  String get settingsMuhasabah => 'تذكير هادئ بعد العشاء لمراجعة اليوم';

  @override
  String get settingsData => 'بياناتك';

  @override
  String get dataPrivacy =>
      'كل شيء يبقى على هذا الهاتف. بعد الاستيراد تبقى البيانات السابقة محفوظة حتى تحذف الكل.';

  @override
  String get dataExportJson => 'تصدير كل شيء (JSON)';

  @override
  String get dataExportCsv => 'تصدير السجلّ (CSV)';

  @override
  String get dataExportFailed => 'تعذّر التصدير. لم يُشارَك شيء.';

  @override
  String get dataImport => 'استيراد نسخة احتياطية';

  @override
  String get dataImportExplain =>
      'الاستيراد يستبدل كل ما على هذا الهاتف بالنسخة الاحتياطية التي تختارها.';

  @override
  String get dataReplace => 'استبدال';

  @override
  String get dataRestored => 'تمّت الاستعادة';

  @override
  String get dataRestoring => 'جارٍ الاسترجاع…';

  @override
  String get importUnreadable => 'تعذّرت قراءة هذا الملف. لم يتغيّر شيء.';

  @override
  String get importWrongFormat =>
      'هذا الملف ليس نسخة احتياطية من ميزان. لم يتغيّر شيء.';

  @override
  String get importUnsupportedVersion =>
      'هذه النسخة من إصدار أحدث من ميزان، ولا يستطيع هذا الإصدار قراءتها. لم يتغيّر شيء.';

  @override
  String get importInvalidItem =>
      'تعذّرت قراءة أحد العناصر في هذه النسخة. لم يتغيّر شيء.';

  @override
  String get importInvalidEvent =>
      'تعذّرت قراءة أحد قيود السجلّ في هذه النسخة. لم يتغيّر شيء.';

  @override
  String get importInvalidData =>
      'تعذّرت قراءة جزء من هذه النسخة أو حفظه. لم يتغيّر شيء.';

  @override
  String get importSwapFailed =>
      'تعذّر وضع النسخة في مكانها. بياناتك كما كانت.';

  @override
  String get importSwapFailedRecoverable =>
      'تعذّر وضع النسخة في مكانها. بياناتك محفوظة: أغلق ميزان وافتحه من جديد لتعود.';

  @override
  String get dataDeleteAll => 'حذف الكل';

  @override
  String get dataDeleteExplain =>
      'سيُحذف كل ما يحفظه ميزان على هذا الهاتف: عناصرك وسجلّك وإعداداتك، والبيانات المحفوظة من قبل الاستيراد، وأي ملفات مُصدَّرة.';

  @override
  String get dataContinue => 'متابعة';

  @override
  String get dataDeleteFinal => 'لا يمكن التراجع عن هذا. سيبدأ ميزان من جديد.';

  @override
  String get dataDeleteEverything => 'حذف كل شيء';

  @override
  String get dataDeleteFailed => 'تعذّر حذف كل شيء. حاول مرة أخرى.';

  @override
  String get asrTitle => 'بداية وقت العصر';

  @override
  String get asrStandard => 'الجمهور';

  @override
  String get asrHanafi => 'الحنفي';

  @override
  String get asrHanafiNote =>
      'على المذهب الحنفي يبدأ العصر حين يصير ظل الشيء مثليه، فلا تنطبق نهاية وقت العصر المختار ويمتد وقته إلى المغرب. ويتوقف الجمع بين الصلاتين في السفر.';

  @override
  String get highLatTitle => 'المناطق البعيدة شمالًا أو جنوبًا';

  @override
  String get adjustTitle => 'تعديل بالدقائق';

  @override
  String get adjustEarlier => 'أبكر';

  @override
  String get adjustLater => 'أبعد';

  @override
  String get jumuahKeepDhuhr => 'يوم الجمعة، اعرض الظهر بدل الجمعة';

  @override
  String get travelCombine => 'الجمع بين الصلاتين في الطريق';

  @override
  String get stayRuleTitle => 'الإقامة في أثناء السفر';

  @override
  String get stayNoLimit => 'بلا حدّ للأيام (ابن عثيمين)';

  @override
  String get anchorsOnly => 'استخدم الصلوات مرتكزات فقط، دون تسجيلها';

  @override
  String get weekStartTitle => 'يبدأ الأسبوع يوم';

  @override
  String get notificationsOffLine => 'الإشعارات متوقفة من إعدادات الهاتف.';

  @override
  String get exactNotice =>
      'قد يختلف وصول الأذان والتذكيرات المهمة بضع دقائق حتى يُسمح بالمنبّهات الدقيقة.';

  @override
  String get exactAllow => 'السماح بالمنبّهات الدقيقة';

  @override
  String get reliabilityTitle => 'لا تصلك التذكيرات؟';

  @override
  String get reliabilityIntro =>
      'بعض الهواتف توقف التطبيقات في الخلفية توفيرًا للبطارية. بهذه الخطوات تصل تذكيرات ميزان في وقتها.';

  @override
  String get batteryOpen => 'افتح إعدادات البطارية';

  @override
  String get batteryFallback =>
      'تجد هذا الإعداد في معلومات تطبيق ميزان، ضمن إعدادات هاتفك.';

  @override
  String get batteryStepsSamsung =>
      'افتح إعدادات البطارية، واعرض كل التطبيقات، وأوقف التحسين لميزان.\nفي الإعدادات، افتح البطارية ثم حدود الاستخدام في الخلفية.\nإن كان ميزان ضمن التطبيقات الخاملة أو الخاملة بعمق، فأزِله منها.';

  @override
  String get batteryStepsXiaomi =>
      'في الإعدادات، افتح التطبيقات ثم إدارة التطبيقات ثم ميزان.\nفعّل التشغيل التلقائي.\nفي موفّر البطارية، اختر بلا قيود.';

  @override
  String get batteryStepsHuawei =>
      'في الإعدادات، افتح البطارية ثم تشغيل التطبيقات.\nابحث عن ميزان وأوقف الإدارة التلقائية.\nفي النافذة التي تظهر، أبقِ المفاتيح الثلاثة مفعّلة.';

  @override
  String get batteryStepsOneplus =>
      'في الإعدادات، افتح التطبيقات ثم ميزان ثم استخدام البطارية.\nفعّل السماح بالنشاط في الخلفية.\nإن ظهر في هاتفك السماح بالتشغيل التلقائي، ففعّله أيضًا.';

  @override
  String get batteryStepsVivo =>
      'في الإعدادات، افتح البطارية ثم إدارة استهلاك الطاقة في الخلفية.\nابحث عن ميزان واختر السماح.\nإن كان في هاتفك التشغيل التلقائي، ففعّله لميزان.';

  @override
  String get batteryStepsGeneric =>
      'افتح إعدادات البطارية من الزر أدناه.\nاعرض كل التطبيقات، ثم ابحث عن ميزان.\nاختر «عدم التحسين» أو «غير مقيّد».';

  @override
  String get adhanTitle => 'الأذان';

  @override
  String get adhanSoundTitle => 'صوت الأذان';

  @override
  String get adhanSoundDefault => 'الافتراضي';

  @override
  String get digestsTitle => 'الملخّصات، بعد';

  @override
  String get digestsHint => 'حتى ثلاثة في اليوم، يذكر كلٌّ منها ما يحين بعده.';

  @override
  String get axiomReminder => 'تذكير عند بدء الالتزام';

  @override
  String get channelCritical => 'التذكيرات المهمة';

  @override
  String get channelAdhan => 'الأذان';

  @override
  String get channelTasks => 'المهام';

  @override
  String get channelDigest => 'الملخّصات';

  @override
  String get channelAxiom => 'الالتزامات';

  @override
  String adjustMinutes(String n) {
    return '$n د';
  }

  @override
  String stayIbnBaz(String n) {
    return 'أكثر من $n أيام تُعدّ إقامة (ابن باز)';
  }

  @override
  String highLatRule(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'recommended': 'الموصى به',
      'middleOfTheNight': 'منتصف الليل',
      'seventhOfTheNight': 'سُبع الليل',
      'twilightAngle': 'زاوية الشفق',
      'other': 'الموصى به',
    });
    return '$_temp0';
  }

  @override
  String digestMore(String n) {
    return 'و$n غيرها';
  }

  @override
  String get digestsFull => 'حتى ثلاثة في اليوم: أوقف واحدًا لتختار غيره.';

  @override
  String get muhasabahQuote =>
      '«حاسبوا أنفسكم قبل أن تُحاسَبوا، وزِنوا أنفسكم قبل أن تُوزَنوا»';

  @override
  String get muhasabahQuoteBy => 'عمر بن الخطاب رضي الله عنه';

  @override
  String get muhasabahBlessings => 'نِعَمٌ نشكر الله عليها';

  @override
  String get muhasabahReturn => 'ما نعود إليه';

  @override
  String get muhasabahPrayers => 'صلواتك في وقتها';

  @override
  String get muhasabahPrivate => 'لا يراه أحد غيرك.';

  @override
  String get muhasabahNextStep => 'خطوة صغيرة للغد';

  @override
  String labelled(String label, String value) {
    return '$label: $value';
  }

  @override
  String get statsIntake => 'ما تتناوله';

  @override
  String get statsCommitments => 'الالتزامات';

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String get lastWeek => 'الأسبوع الماضي';

  @override
  String hoursSpan(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n ساعة',
      many: '$n ساعة',
      few: '$n ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '$n ساعة',
    );
    return '$_temp0';
  }

  @override
  String daysChanged(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تغيّر $n يوم في الأسابيع الأربعة الأخيرة',
      many: 'تغيّر $n يومًا في الأسابيع الأربعة الأخيرة',
      few: 'تغيّرت $n أيام في الأسابيع الأربعة الأخيرة',
      two: 'تغيّر يومان في الأسابيع الأربعة الأخيرة',
      one: 'تغيّر يوم واحد في الأسابيع الأربعة الأخيرة',
      zero: 'لم يتغير يوم في الأسابيع الأربعة الأخيرة',
    );
    return '$_temp0';
  }

  @override
  String get last4Weeks => 'في الأسابيع الأربعة الأخيرة';

  @override
  String tasksDone(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n مهمة أُنجزت',
      many: '$n مهمة أُنجزت',
      few: '$n مهام أُنجزت',
      two: 'مهمتان أُنجزتا',
      one: 'مهمة واحدة أُنجزت',
      zero: '$n مهمة أُنجزت',
    );
    return '$_temp0';
  }

  @override
  String appointmentsKept(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n موعد حضرته',
      many: '$n موعدًا حضرته',
      few: '$n مواعيد حضرتها',
      two: 'موعدان حضرتهما',
      one: 'موعد واحد حضرته',
      zero: '$n موعد حضرته',
    );
    return '$_temp0';
  }

  @override
  String rescheduledCount(String n) {
    return 'أُعيدت جدولة $n';
  }

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'محرّم',
      'm2': 'صفر',
      'm3': 'ربيع الأول',
      'm4': 'ربيع الآخر',
      'm5': 'جمادى الأولى',
      'm6': 'جمادى الآخرة',
      'm7': 'رجب',
      'm8': 'شعبان',
      'm9': 'رمضان',
      'm10': 'شوّال',
      'm11': 'ذو القعدة',
      'other': 'ذو الحجة',
    });
    return '$_temp0';
  }

  @override
  String hijriMonthYear(String month, String year) {
    return '$month $year';
  }

  @override
  String doneUntil(String time) {
    return 'تمّ كل شيء حتى $time';
  }

  @override
  String get edit => 'تعديل';

  @override
  String get undoLog => 'تراجع';

  @override
  String get stopItem => 'إيقاف';

  @override
  String get stopNote => 'أتوقفه من اليوم؟ تبقى الأيام السابقة كما هي.';

  @override
  String get stopFromToday => 'أوقفه من اليوم';

  @override
  String get keepIt => 'أبقِه';

  @override
  String get settingsLocation => 'الموقع';

  @override
  String get widgetNext => 'التالي';

  @override
  String get widgetNothingDue => 'لا شيء الآن';

  @override
  String get widgetOpenApp => 'افتح ميزان';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year';
  }
}
