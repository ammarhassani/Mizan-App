import 'package:mizan_engine/mizan_engine.dart';

enum Lang { en, ar }

/// Every user-facing prototype string, English and Arabic (Q7). Plan 04's
/// AppLocalizations stays the source for the real app.
///
/// Copy rules (spec §9): no lateness, guilt, score or loss words; worship
/// gets a quiet Alhamdulillah, never a reward.
class S {
  const S(this.lang, {bool? arabicDigits})
    : arabicDigits = arabicDigits ?? lang == Lang.ar;
  final Lang lang;

  /// ٠١٢ vs 012 (spec §6.19); defaults to the language.
  final bool arabicDigits;

  bool get ar => lang == Lang.ar;
  String _(String en, String ar) => this.ar ? ar : en;

  /// [s] with its digits (and decimal point) in the chosen script.
  String n(Object s) => !arabicDigits
      ? '$s'
      : '$s'.replaceAllMapped(
          RegExp(r'[0-9.]'),
          (m) => m[0] == '.' ? '٫' : '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
        );
  String qty(double v) => n(
    v == v.roundToDouble()
        ? '${v.round()}'
        : '$v'.replaceAll(RegExp(r'0+$'), ''),
  );
  String hm(DateTime t) => n(
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}',
  );

  String prayer(PrayerId p, {bool jumuah = false}) => jumuah
      ? _("Jumu'ah", 'الجمعة')
      : switch (p) {
          PrayerId.fajr => _('Fajr', 'الفجر'),
          PrayerId.dhuhr => _('Dhuhr', 'الظهر'),
          PrayerId.asr => _('Asr', 'العصر'),
          PrayerId.maghrib => _('Maghrib', 'المغرب'),
          PrayerId.isha => _('Isha', 'العشاء'),
        };

  /// Item names are the user's own words; these stand in for an Arabic
  /// user's so the fixture reads naturally in Arabic.
  String item(String id, String name) => ar ? _arNames[id] ?? name : name;
  static const _arNames = {
    'work': 'العمل',
    'metformin': 'ميتفورمين',
    'vitamin_d': 'فيتامين د',
    'creatine': 'كرياتين',
    'water': 'ماء',
    'protein': 'مخفوق البروتين',
    'gym': 'النادي',
    'quran': 'ورد القرآن',
    'qiyam': 'قيام الليل',
    'doctor': 'موعد الطبيب',
    'passport': 'تجديد الجواز',
  };
  String title(Map<String, String> t) => t[lang.name] ?? t['en'] ?? '';

  /// "0.25 L" reads better as "250 ml".
  String amount(double v, String unit) => unit == 'L' && v < 1
      ? '${qty(v * 1000)} ${this.unit('ml')}'
      : '${qty(v)} ${this.unit(unit)}';
  String unit(String u) =>
      ar ? const {'L': 'لتر', 'ml': 'مل', 'mg': 'ملغ'}[u] ?? u : u;
  String progress(double logged, double target, String unit) => _(
    '${qty(logged)} of ${qty(target)} ${this.unit(unit)}',
    '${qty(logged)} من ${qty(target)} ${this.unit(unit)}',
  );
  // The right-to-left mark keeps the plus before the number in Arabic.
  String plus(String amount) => _('+$amount', '\u200F+$amount');

  /// Joins two parts of a line with a comma, never a middle-dot chain
  /// (next to Arabic digits a middle dot also reads as a zero, ٠).
  String get _sep => _(', ', '، ');

  // The commitment running now, in its own name (spec §6.5); a pause is a
  // line of its own, under it.
  String atAxiom(String name, DateTime until) =>
      _('$name until ${hm(until)}', '$name حتى ${hm(until)}');
  String pausedFor(PrayerId p) =>
      _('Paused for ${prayer(p)}', 'متوقف لصلاة ${prayer(p)}');

  // Timing and deadlines: neutral, never "late" inside a window (§6.4).
  String openUntil(DateTime t) =>
      _('Open until ${hm(t)}', 'يمتد وقتها حتى ${hm(t)}');

  /// Past a prayer's chosen time (Isha after midnight, Asr after twice the
  /// shadow) it is still owed: no time, no verdict.
  String get prayItNow => _('Pray it now', 'صلِّها الآن');

  /// A traveller's shortened Dhuhr, Asr or Isha.
  String get twoRakahs => _("${n(2)} rak'ahs", 'ركعتان');
  String after(String anchor) => _('After $anchor', 'بعد $anchor');
  String until(DateTime t) => _('until ${hm(t)}', 'حتى ${hm(t)}');
  String join(String a, String b) => _('$a, $b', '$a، $b');
  String forMinutes(String at, int minutes) =>
      _('$at for ${n(minutes)} min', '$at لمدة ${n(minutes)} دقيقة');
  String doseAt(String dose, String time) =>
      _('$dose at $time', '$dose الساعة $time');
  String lastTaken(DateTime t, int daysAgo) => switch (daysAgo) {
    0 => _('Last taken today ${hm(t)}', 'آخر جرعة اليوم ${hm(t)}'),
    1 => _('Last taken yesterday ${hm(t)}', 'آخر جرعة أمس ${hm(t)}'),
    _ => _(
      'Last taken ${n('${t.day}/${t.month}')} ${hm(t)}',
      'آخر جرعة ${n('${t.day}/${t.month}')} ${hm(t)}',
    ),
  };
  String pathStep(String rung, int step, int of) => _(
    '$rung, step ${n(step)} of ${n(of)}',
    '$rung، الخطوة ${n(step)} من ${n(of)}',
  );
  String get knobsTitle => _('Design knobs', 'مفاتيح التصميم');
  String get knobFont => _('Arabic body font', 'خط النص العربي');
  String get knobDensity => _('Density', 'الكثافة');
  String get knobWall => _('Wall tone', 'لون الجدار');
  String get knobMotion => _('Motion speed', 'سرعة الحركة');
  String get knobSky => _('Sky intensity', 'قوة السماء');
  String get knobLocale => _('Language', 'اللغة');
  String get knobDigits => _('Digits', 'الأرقام');
  String get knobTheme => _('Theme', 'السمة');
  String get compact => _('Compact', 'مضغوط');
  String get regular => _('Regular', 'عادي');
  String get airy => _('Airy', 'فسيح');
  String get mud => _('Mud', 'طين');
  String get gypsum => _('Gypsum', 'جص');
  String get redEarth => _('Red earth', 'تراب أحمر');
  String get light => _('Light', 'فاتح');
  String get dark => _('Dark', 'داكن');
  String get system => _('System', 'النظام');
  String get western => _('Western 0123', 'غربية 0123');
  String get arabicNumerals => _('Arabic ٠١٢٣', 'عربية ٠١٢٣');
  String get exportTokens => _('Export chosen look', 'تصدير التصميم المختار');
  String get exportHint => _(
    'Save this as Docs/prototype/chosen-tokens.json. On the web you can also download it.',
    'احفظه باسم Docs/prototype/chosen-tokens.json. على الويب يمكنك تنزيله أيضًا.',
  );
  String get copy => _('Copy', 'نسخ');
  String get download => _('Download', 'تنزيل');
  String get copied => _('Copied', 'تم النسخ');
  String get close => _('Close', 'إغلاق');
  String get optional => _('Optional', 'اختياري');

  // Actions. Swiping up does what Prayed and Done do; it is never the
  // only way.
  String get prayed => _('Prayed', 'صلّيت');
  String get done => _('Done', 'تمّ');

  /// Prayers kept as anchors only are seen, not logged as prayed.
  String get gotIt => _('Got it', 'حسنًا');
  String get skipToday => _('Skip today', 'تخطّي اليوم');
  String get snooze => _('Snooze', 'تأجيل');
  String get seeWholeDay => _('See the whole day', 'عرض اليوم كاملًا');
  String get taken => _('Taken', 'أخذتها');
  String get skipped => _('Skipped', 'تخطّيتها');
  String get notTaken => _('Not taken', 'لم آخذها');
  String get notSure => _('Not sure', 'لا أذكر');

  /// The passive card after the follow-up (spec §6.6): a question, never a
  /// verdict. Arabic says the hour as it is spoken, without a leading zero.
  String missedDose(DateTime t) => _(
    'Did you take the ${hm(t)} dose?',
    'هل أخذت جرعة الساعة ${n('${t.hour}:${t.minute.toString().padLeft(2, '0')}')}؟',
  );

  // Today's list (spec §6.2).
  String get todaysList => _("Today's list", 'قائمة اليوم');
  String get intake => _('Intake', 'ما تتناوله');
  String get habits => _('Habits', 'العادات');
  String get tasks => _('Tasks', 'المهام');
  String leftOf(int open, int all) => open == 0
      ? _('Nothing left', 'لم يبقَ شيء')
      : _('${n(open)} of ${n(all)} left', 'بقي ${n(open)} من ${n(all)}');
  String get openList => _('Open list', 'فتح القائمة');
  String get showLess => _('Show less', 'إخفاء');
  String get notNow => _('Not now', 'ليس الآن');

  // End and welcome cards. The time the next prayer begins is on the Then
  // line under it.
  String doneUntil(PrayerId p) =>
      _('Done until ${prayer(p)}', 'تمّ كل شيء حتى ${prayer(p)}');

  // The lines under the band (spec §6.2): one fact about what comes next,
  // then what is left on Today's list.
  String thenLine(String what, DateTime? at) => at == null
      ? _('Then: $what', 'بعدها: $what')
      : _('Then: $what at ${hm(at)}', 'بعدها: $what الساعة ${hm(at)}');
  String listLeft(int open) =>
      _("Today's list, ${n(open)} left", 'قائمة اليوم، بقي ${n(open)}');
  String get newDay => _('New day.', 'يوم جديد.');
  String get bismillah => _('Bismillah.', 'بسم الله.');
  String get begin => _("Let's begin", 'لنبدأ');

  // Day view (spec §6.3).
  String weekday(CivilDate d) => _(
    const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][d.weekday - 1],
    const [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ][d.weekday - 1],
  );
  String date(CivilDate d) => '${weekday(d)} ${n(d.day)} ${_month(d.month)}';
  String _month(int m) => _(
    const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ][m - 1],
    const [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ][m - 1],
  );

  /// After midnight the Mizan day goes on until Fajr. Never "ليلة الإثنين":
  /// in Arabic that is the night before Monday.
  String stillDay(CivilDate d) =>
      _('Night, still ${weekday(d)}', 'الليل، وما زال يوم ${weekday(d)}');
  String get sunrise => _('Sunrise', 'الشروق');
  String get now => _('Now', 'الآن');
  String get back => _('Back', 'رجوع');
  String get reset => _('Reset', 'إعادة');
  String get timeOfDay => _('Time of day', 'وقت اليوم');
  String breakUntil(DateTime t) =>
      _('Break until ${hm(t)}', 'استراحة حتى ${hm(t)}');

  // An item's timing in words, for the day view's sheet.
  String then(String a, String b) => '$a$_sep$b';
  String untilPrayer(PrayerId p) => _('until ${prayer(p)}', 'حتى ${prayer(p)}');
  String windowSpan(DateTime a, DateTime b) =>
      _('Window ${hm(a)}–${hm(b)}', 'بين ${hm(a)} و${hm(b)}');
  String fixedAt(DateTime a, int? minutes) => minutes == null
      ? _('Fixed ${hm(a)}', 'الساعة ${hm(a)}')
      : _(
          'Fixed ${hm(a)}$_sep${n(minutes)} min',
          'الساعة ${hm(a)} لمدة ${n(minutes)} دقيقة',
        );
  String fromTo(DateTime a, DateTime b) =>
      _('From ${hm(a)} to ${hm(b)}', 'من ${hm(a)} إلى ${hm(b)}');
  String get anytimeToday => _('Anytime today', 'في أي وقت اليوم');

  // The completion moment (spec §6.10).
  String get alhamdulillah => _('Alhamdulillah', 'الحمد لله');
  String get logged => _('Logged', 'سُجّل');

  /// The words for an engine [RewardFact]; [item] is the habit's name and
  /// [rung] the title of the rung the fact is about.
  String? fact(RewardFact? f, {required String item, String rung = ''}) {
    if (f == null) return null;
    int a(String k) => f.args[k] as int;
    return switch (f.templateId) {
      'rungDone' => _('$rung complete', 'اكتمل $rung'),
      'stepReached' => _(
        'Step ${n(a('step'))} of ${n(a('of'))} complete in $rung',
        'اكتملت الخطوة ${n(a('step'))} من ${n(a('of'))} في $rung',
      ),
      'bestRun' => _(
        'Longest run so far: ${days(a('run'))}',
        'أطول مواظبة حتى الآن: ${days(a('run'))}',
      ),
      'countSinceRamadan' => _(
        '${days(a('n'))} of $item since Ramadan',
        '${days(a('n'))} من $item منذ رمضان',
      ),
      'countSinceMonth' => _(
        '${days(a('n'))} of $item this month',
        '${days(a('n'))} من $item هذا الشهر',
      ),
      _ => null,
    };
  }

  /// "1 day", "3 days"; Arabic counts its nouns by number.
  String days(int d) => !ar
      ? '${n(d)} ${d == 1 ? 'day' : 'days'}'
      : switch (d) {
          1 => 'يوم واحد',
          2 => 'يومان',
          <= 10 => '${n(d)} أيام',
          _ => '${n(d)} يومًا',
        };
}
