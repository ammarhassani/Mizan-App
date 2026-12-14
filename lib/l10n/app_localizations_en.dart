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
    return 'That is all until $prayer at $time.';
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
}
