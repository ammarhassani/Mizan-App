// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get reminderGeneric => 'Reminder';

  @override
  String reminderNamed(String name) {
    return 'Reminder: $name';
  }

  @override
  String digestTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '$count reminder',
    );
    return '$_temp0';
  }

  @override
  String taskUpcoming(String name) {
    return 'Coming up: $name';
  }

  @override
  String adhanNow(String prayer) {
    return 'Time for $prayer';
  }

  @override
  String axiomStarting(String name) {
    return '$name is starting';
  }

  @override
  String get done => 'Done';

  @override
  String endCardUntil(String prayer, String time) {
    return 'Done until $prayer, $time';
  }

  @override
  String get welcomeBack => 'New day. Bismillah.';

  @override
  String get alhamdulillah => 'Alhamdulillah';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get jumuah => 'Jumu\'ah';

  @override
  String get taken => 'Taken';

  @override
  String get skipped => 'Skipped';

  @override
  String get notSure => 'Not sure';

  @override
  String todaysListLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left today',
      one: '$count left today',
      zero: 'Nothing left today',
    );
    return '$_temp0';
  }

  @override
  String factRungDone(String rung) {
    return '$rung done';
  }

  @override
  String factStepReached(int step, int of) {
    return 'Step $step of $of';
  }

  @override
  String factBestRun(int run) {
    return 'Longest run: $run';
  }

  @override
  String factCountSinceRamadan(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days since Ramadan',
      one: '$n day since Ramadan',
    );
    return '$_temp0';
  }

  @override
  String factCountSinceMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days this month',
      one: '$n day this month',
    );
    return '$_temp0';
  }

  @override
  String get comingSoon => 'Coming in this build';

  @override
  String get menu => 'Menu';

  @override
  String get back => 'Back';

  @override
  String get menuWholeDay => 'Whole day';

  @override
  String get menuTasks => 'Tasks';

  @override
  String get menuHabits => 'Habits';

  @override
  String get menuMyState => 'My state';

  @override
  String get menuMuhasabah => 'Muhasabah';

  @override
  String get menuStats => 'Stats';

  @override
  String get menuSettings => 'Settings';

  @override
  String get recoveryTitle => 'Your data could not be read';

  @override
  String get recoveryBody => 'Nothing has been deleted.';

  @override
  String get recoveryExportFirst =>
      'Export a raw copy of your data first, then try again.';

  @override
  String get exportRawData => 'Export raw data';

  @override
  String get exportedTo => 'Exported to:';

  @override
  String get exportFailed => 'The raw data could not be exported.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get exportRawFile => 'Export the raw file';

  @override
  String get prayed => 'Prayed';

  @override
  String get skipToday => 'Skip today';

  @override
  String get snooze => 'Snooze';

  @override
  String get seeWholeDay => 'See the whole day';

  @override
  String get add => 'Add';

  @override
  String get notTaken => 'Not taken';

  @override
  String doseQuestion(String time) {
    return 'Did you take the $time dose?';
  }

  @override
  String doseAt(String dose, String time) {
    return '$dose at $time';
  }

  @override
  String lastTakenToday(String time) {
    return 'Last taken today $time';
  }

  @override
  String lastTakenYesterday(String time) {
    return 'Last taken yesterday $time';
  }

  @override
  String lastTakenOn(String date, String time) {
    return 'Last taken $date $time';
  }

  @override
  String openUntil(String time) {
    return 'Open until $time';
  }

  @override
  String get prayItNow => 'Pray it now';

  @override
  String twoRakahs(String count) {
    return '$count rak\'ahs';
  }

  @override
  String prayedWithIt(String prayer) {
    return 'Prayed $prayer with it';
  }

  @override
  String axiomUntil(String name, String time) {
    return '$name until $time';
  }

  @override
  String pausedFor(String prayer) {
    return 'Paused for $prayer';
  }

  @override
  String onBreakUntil(String time) {
    return 'On a break until $time';
  }

  @override
  String thenAt(String what, String time) {
    return 'Then: $what at $time';
  }

  @override
  String thenOnly(String what) {
    return 'Then: $what';
  }

  @override
  String moreBefore(String count, String prayer) {
    return '$count more before $prayer';
  }

  @override
  String listLeft(String count) {
    return 'Today\'s list, $count left';
  }

  @override
  String get begin => 'Let\'s begin';

  @override
  String afterAnchor(String name) {
    return 'After $name';
  }

  @override
  String untilTime(String time) {
    return 'until $time';
  }

  @override
  String timeSpan(String start, String end) {
    return '$start–$end';
  }

  @override
  String forMinutes(String time, String minutes) {
    return '$time for $minutes min';
  }

  @override
  String pathStep(String rung, String step, String of) {
    return '$rung, step $step of $of';
  }

  @override
  String get optional => 'Optional';

  @override
  String makeUpLastNight(String name) {
    return 'Make up last night\'s $name';
  }

  @override
  String get logPart => 'Log part';

  @override
  String amountOf(String logged, String target, String unit) {
    return '$logged of $target $unit';
  }

  @override
  String plusAmount(String amount, String unit) {
    return '+$amount $unit';
  }

  @override
  String ofCount(String done, String max) {
    return '$done of $max';
  }

  @override
  String khatmaPerDay(String pages) {
    return '$pages pages a day';
  }

  @override
  String keepPages(String pages) {
    return 'Keep your $pages pages a day';
  }

  @override
  String get freshStart => 'A fresh start';

  @override
  String get eidTaperChoose => 'Choose a habit to keep';

  @override
  String unitName(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'pages': 'pages',
      'verses': 'verses',
      'rakahs': 'rak\'ahs',
      'sessions': 'sessions',
      'prayers': 'prayers',
      'fasts': 'fasts',
      'visits': 'visits',
      'steps': 'steps',
      'nights': 'nights',
      'meals': 'meals',
      'L': 'L',
      'ml': 'ml',
      'mg': 'mg',
      'other': '$unit',
    });
    return '$_temp0';
  }
}
