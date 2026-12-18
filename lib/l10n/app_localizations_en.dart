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
  String moreBefore(int count, String n, String prayer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n more before $prayer',
    );
    return '$_temp0';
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
  String forMinutes(int count, String time, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$time for $minutes min',
    );
    return '$_temp0';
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
  String khatmaPerDay(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$pages pages a day',
      one: '$pages page a day',
    );
    return '$_temp0';
  }

  @override
  String keepPages(int count, String pages) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Keep your $pages pages a day',
      one: 'Keep your $pages page a day',
    );
    return '$_temp0';
  }

  @override
  String get freshStart => 'A fresh start';

  @override
  String get eidTaperChoose => 'Choose a habit to keep';

  @override
  String unitName(num count, String unit) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'verses',
      one: 'verse',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rak\'ahs',
      one: 'rak\'ah',
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sessions',
      one: 'session',
    );
    String _temp4 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'prayers',
      one: 'prayer',
    );
    String _temp5 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fasts',
      one: 'fast',
    );
    String _temp6 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'visits',
      one: 'visit',
    );
    String _temp7 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'steps',
      one: 'step',
    );
    String _temp8 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nights',
      one: 'night',
    );
    String _temp9 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'meals',
      one: 'meal',
    );
    String _temp10 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L',
      one: 'L',
    );
    String _temp11 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tablets',
      one: 'tablet',
    );
    String _temp12 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'capsules',
      one: 'capsule',
    );
    String _temp13 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sachets',
      one: 'sachet',
    );
    String _temp14 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pills',
      one: 'pill',
    );
    String _temp15 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'drops',
      one: 'drop',
    );
    String _temp16 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'puffs',
      one: 'puff',
    );
    String _temp17 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'injections',
      one: 'injection',
    );
    String _temp18 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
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
      'ml': 'ml',
      'mg': 'mg',
      'g': 'g',
      'IU': 'IU',
      'mcg': 'mcg',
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
      other: 'Your pace: $pages pages a day',
      one: 'Your pace: $pages page a day',
    );
    return '$_temp0';
  }

  @override
  String get todaysList => 'Today\'s list';

  @override
  String listLeftOf(String open, String all) {
    return '$open of $all left';
  }

  @override
  String get listIntake => 'Intake';

  @override
  String get listHabits => 'Habits';

  @override
  String get listTasks => 'Tasks';

  @override
  String get openList => 'Open the list';

  @override
  String get showLess => 'Show less';

  @override
  String get notNow => 'Not now';

  @override
  String get addTaskToday => 'Add a task for today';

  @override
  String get threeForToday => 'Three for today';

  @override
  String get noOpenTasks => 'No open tasks';

  @override
  String get logged => 'Logged';

  @override
  String get welcomeBackLife => 'Welcome back.';

  @override
  String get welcomeBackWorship => 'Welcome back. Alhamdulillah.';

  @override
  String get wellbeingQuestion => 'Is Mizan helping you or pressuring you?';

  @override
  String get wellbeingHelps => 'Helping me';

  @override
  String get wellbeingPressures => 'Pressuring me';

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
      'mon': 'Monday',
      'tue': 'Tuesday',
      'wed': 'Wednesday',
      'thu': 'Thursday',
      'fri': 'Friday',
      'sat': 'Saturday',
      'other': 'Sunday',
    });
    return '$_temp0';
  }

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'jan': 'January',
      'feb': 'February',
      'mar': 'March',
      'apr': 'April',
      'may': 'May',
      'jun': 'June',
      'jul': 'July',
      'aug': 'August',
      'sep': 'September',
      'oct': 'October',
      'nov': 'November',
      'other': 'December',
    });
    return '$_temp0';
  }

  @override
  String get sunrise => 'Sunrise';

  @override
  String stillDay(String weekday) {
    return 'Night, still $weekday';
  }

  @override
  String get asrChosenEnds => 'Asr\'s chosen time ends';

  @override
  String get ishaChosenEnds => 'Isha\'s chosen time ends';

  @override
  String get now => 'Now';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get iPrayedIt => 'I prayed it';

  @override
  String get moveIt => 'Move';

  @override
  String get newTime => 'New time';

  @override
  String get justToday => 'Just today';

  @override
  String get fromNowOn => 'From now on';

  @override
  String get pickNewTime => 'Pick a new time';

  @override
  String get save => 'Save';

  @override
  String get laterChange => 'This item has a later change scheduled';

  @override
  String get editorKindTitle => 'What are you adding?';

  @override
  String get kindIntake => 'Intake: medicine, supplements, water';

  @override
  String get kindHabit => 'A habit I am growing';

  @override
  String get kindTask => 'A task to get done';

  @override
  String get editorNameTitle => 'What is it called?';

  @override
  String get nameLabel => 'Name';

  @override
  String get orPickOne => 'Or start from one of these';

  @override
  String get nameNeeded => 'Give it a name';

  @override
  String get next => 'Next';

  @override
  String get hasTimeTitle => 'Does this have a time?';

  @override
  String get hasTimeYes => 'Yes, it has a time';

  @override
  String get hasTimeNo => 'No, any time';

  @override
  String get anytimeTitle => 'When is it due?';

  @override
  String get periodDay => 'Any time today';

  @override
  String get periodWeek => 'Any time this week';

  @override
  String get periodMonth => 'Any time this month';

  @override
  String get timingTitle => 'When?';

  @override
  String timingNumber(String n) {
    return 'Time $n';
  }

  @override
  String get modeFixed => 'At a time';

  @override
  String get modeWindow => 'Between two times';

  @override
  String get modeAfter => 'After an event';

  @override
  String get refClock => 'A clock time';

  @override
  String get refEvent => 'Around an event';

  @override
  String get windowFrom => 'From';

  @override
  String get windowUntil => 'Until';

  @override
  String get hourName => 'Hour';

  @override
  String get minuteName => 'Minute';

  @override
  String get offsetName => 'How long before or after';

  @override
  String get offsetNone => 'At the time';

  @override
  String offsetBefore(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$minutes min before',
    );
    return '$_temp0';
  }

  @override
  String offsetAfter(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$minutes min after',
    );
    return '$_temp0';
  }

  @override
  String get durationName => 'How long it lasts';

  @override
  String get durationNone => 'No set length';

  @override
  String minutesLong(int count, String minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$minutes min',
    );
    return '$_temp0';
  }

  @override
  String get endTimeAdd => 'Add a time to be done by';

  @override
  String get endTimeLabel => 'Done by';

  @override
  String get endTimeNone => 'No time to be done by';

  @override
  String get addTiming => 'Add another time';

  @override
  String get removeTiming => 'Remove this time';

  @override
  String anchorPrayerEnds(String prayer) {
    return '$prayer ends';
  }

  @override
  String get afterSunrise => 'After sunrise';

  @override
  String anchorStarts(String name) {
    return '$name starts';
  }

  @override
  String anchorEnds(String name) {
    return '$name ends';
  }

  @override
  String anchorDone(String name) {
    return '$name is done';
  }

  @override
  String get dislikedNote =>
      'This time is one in which voluntary prayer is disliked';

  @override
  String useTimeInstead(String time) {
    return 'Use $time instead';
  }

  @override
  String get repeatTitle => 'How often?';

  @override
  String get repeatOnce => 'Once';

  @override
  String get repeatDaily => 'Every day';

  @override
  String get repeatWeekdays => 'On chosen days';

  @override
  String get repeatTimesPer => 'A number of times';

  @override
  String get repeatEveryN => 'Every few days';

  @override
  String get repeatMonthly => 'Monthly, on a date';

  @override
  String get repeatHijri => 'Monthly, on a Hijri date';

  @override
  String get repeatLinked => 'On days another item happens';

  @override
  String timesCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n times',
      one: '$n time',
    );
    return '$_temp0';
  }

  @override
  String get perWeek => 'A week';

  @override
  String get perMonth => 'A month';

  @override
  String everyNDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $n days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String dayOfMonth(String day) {
    return 'Day $day';
  }

  @override
  String get whichItem => 'Which item?';

  @override
  String get startsOn => 'Starts';

  @override
  String get onDay => 'On';

  @override
  String get endNone => 'No end date';

  @override
  String get endOn => 'Ends on a date';

  @override
  String get detailsTitle => 'Details';

  @override
  String get amountTick => 'Just a tick';

  @override
  String get amountCount => 'A count';

  @override
  String get amountMeasure => 'An amount';

  @override
  String get unitLabel => 'Unit';

  @override
  String unitIs(String unit) {
    return 'Counted in $unit';
  }

  @override
  String get targetLabel => 'Target a day (optional)';

  @override
  String get quickAddsLabel => 'Quick adds, separated by commas';

  @override
  String get critical => 'Critical';

  @override
  String get criticalHint =>
      'Medicine rules: its own reminder and clear answers';

  @override
  String get lockScreenName => 'Show the name on the lock screen';

  @override
  String get habitClassTitle => 'What kind of habit?';

  @override
  String get classWorship => 'Worship';

  @override
  String get classLife => 'Life';

  @override
  String get floorTitle => 'Start with';

  @override
  String get nightWird => 'Night wird';

  @override
  String get nightWirdHint => 'It can be made up the next morning, until Dhuhr';

  @override
  String get notesLabel => 'Notes';

  @override
  String get placeLabel => 'Place';

  @override
  String get deadlineNone => 'No deadline';

  @override
  String get deadlineOn => 'Done by a date';

  @override
  String get reminderTitle => 'Remind me';

  @override
  String get reminderNone => 'No reminder';

  @override
  String hoursBefore(int count, String hours) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$hours hours before',
      one: '$hours hour before',
    );
    return '$_temp0';
  }

  @override
  String get dayBefore => 'A day before';

  @override
  String get allowedDuringTitle => 'Can come up during';

  @override
  String get makeHabit => 'Make this a habit';

  @override
  String get remindersOff =>
      'Saved. Reminders are off for now; you can turn them on in Settings.';

  @override
  String get errNoTimes => 'Add a time, or choose any time';

  @override
  String get errUnit => 'An amount needs a unit';

  @override
  String get errTarget => 'The target must be more than zero';

  @override
  String get errWeekdays => 'Choose at least one day';

  @override
  String get errHijriDays => 'Choose a Hijri day';

  @override
  String get errOnceDate => 'That day is before the start';

  @override
  String get errCannotSave => 'This can\'t be saved yet';

  @override
  String get menuCommitments => 'My commitments';

  @override
  String get commitmentsNone =>
      'Nothing fixed yet. Work, study or school can go here.';

  @override
  String get addCommitment => 'Add a commitment';

  @override
  String get commitmentChanges => 'Changes';

  @override
  String get axiomTitle => 'A fixed commitment';

  @override
  String get axiomDays => 'On these days';

  @override
  String axiomBlockNumber(String n) {
    return 'Block $n';
  }

  @override
  String get addBlock => 'Add another block';

  @override
  String get removeBlock => 'Remove this block';

  @override
  String get travelTitle => 'Time to get there and back';

  @override
  String get travelBefore => 'Before';

  @override
  String get travelAfter => 'After';

  @override
  String get travelNone => 'None';

  @override
  String get breaksTitle => 'Prayer breaks';

  @override
  String breakLength(String prayer) {
    return '$prayer break';
  }

  @override
  String breakAtSet(String prayer) {
    return 'Set a time for $prayer';
  }

  @override
  String breakAtUse(String prayer) {
    return 'Start the $prayer break with the prayer';
  }

  @override
  String breakAtLabel(String prayer) {
    return '$prayer break starts at';
  }

  @override
  String exceptionsTitle(String name) {
    return 'Changes to $name';
  }

  @override
  String get exOffToday => 'Off today';

  @override
  String get exHoursToday => 'Different hours today';

  @override
  String get exPeriod => 'Exception period';

  @override
  String get exSetHours => 'Set these hours';

  @override
  String get exFirstDay => 'First day';

  @override
  String get exLastDay => 'Last day';

  @override
  String get exPeriodOff => 'Off';

  @override
  String get exPeriodHours => 'Different hours';

  @override
  String get exApply => 'Apply';

  @override
  String get exUpcoming => 'Coming up';

  @override
  String get exNone => 'No changes coming up.';

  @override
  String exRowHours(String start, String end) {
    return 'Hours $start to $end';
  }

  @override
  String exRowRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String exRowDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get exUndo => 'Undo';

  @override
  String get exUndoPeriod => 'Undo period';

  @override
  String get holdForChanges => 'Hold for changes';

  @override
  String get tasksForToday => 'For today';

  @override
  String get tasksStillOpen => 'Still open';

  @override
  String get tasksComingUp => 'Coming up';

  @override
  String get dueToday => 'Due today';

  @override
  String get newTask => 'New task';

  @override
  String get tasksNone => 'No tasks yet';

  @override
  String get pickForToday => 'Pick for today';

  @override
  String get notToday => 'Not today';

  @override
  String taskWhen(String day, String time) {
    return '$day at $time';
  }

  @override
  String get ownHabit => 'Your own habit';

  @override
  String get yourHabits => 'Your habits';

  @override
  String get startAPath => 'Start a path';

  @override
  String get anyTime => 'Any time';

  @override
  String ifThen(String when, String what) {
    return '$when, $what';
  }

  @override
  String habitPlan(String path, String floor) {
    String _temp0 = intl.Intl.selectLogic(path, {
      'quran_wird': 'I will read $floor',
      'qiyam': 'I will pray the night prayer with $floor',
      'rawatib': 'I will pray $floor of the Sunnah prayers',
      'duha': 'I will pray $floor of Duha',
      'adhkar_morning': 'I will say the morning adhkar $floor',
      'adhkar_evening': 'I will say the evening adhkar $floor',
      'tasbih_after_prayer': 'I will say the tasbih after $floor',
      'fast_mon_thu': 'I will fast $floor',
      'ayyam_al_beed_path': 'I will fast $floor',
      'gym_visits': 'I will go to the gym $floor',
      'walking_steps': 'I will reach my step goal $floor',
      'reading_pages': 'I will read $floor',
      'sleep_bedtime': 'I will be in bed on time $floor',
      'other': 'I will keep it: $floor',
    });
    return '$_temp0';
  }

  @override
  String timesPer(String period, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n times a week',
      one: 'once a week',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n times a month',
      one: 'once a month',
    );
    String _temp2 = intl.Intl.selectLogic(period, {
      'week': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String onWeekdays(String days) {
    return 'on $days';
  }

  @override
  String onHijriDays(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'on days $days of each Hijri month',
      one: 'on day $days of each Hijri month',
    );
    return '$_temp0';
  }

  @override
  String headStart(String done, String of) {
    return 'You\'ve already done $done of $of';
  }

  @override
  String unitSpan(String unit, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n weeks',
      one: '$n week',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n months',
      one: '$n month',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days',
      one: '$n day',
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
    return '$done of the last $span';
  }

  @override
  String reservesLeft(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n reserves left this Hijri month',
      one: '1 reserve left this Hijri month',
      zero: 'Reserves refill with the next Hijri month',
    );
    return '$_temp0';
  }

  @override
  String runNow(String span) {
    return 'Current run: $span';
  }

  @override
  String runLongest(String span) {
    return 'Longest run: $span';
  }

  @override
  String rungSoFar(String amount) {
    return '$amount so far';
  }

  @override
  String rungToGo(String amount) {
    return '$amount to go';
  }

  @override
  String paceLeft(String per, int count, String n, String floor) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At $floor a night, about $n nights to go',
      one: 'At $floor a night, about $n night to go',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At $floor a day, about $n days to go',
      one: 'At $floor a day, about $n day to go',
    );
    String _temp2 = intl.Intl.selectLogic(per, {
      'night': '$_temp0',
      'other': '$_temp1',
    });
    return '$_temp2';
  }

  @override
  String get pathDone => 'Every rung of this path is reached';

  @override
  String readyFor(String floor) {
    return 'Ready for $floor?';
  }

  @override
  String get stepUpYes => 'Yes, from today';

  @override
  String get graduateWhy =>
      'Kept steadily for weeks. Graduated, its cards stop and it stays on Today\'s list.';

  @override
  String get graduate => 'Graduate';

  @override
  String get graduatedNote => 'Graduated: it lives on Today\'s list';

  @override
  String get habitModeTitle => 'How it is kept';

  @override
  String get modeNormal => 'Normal';

  @override
  String get modeNoNumbers => 'Just mark done, no numbers';

  @override
  String get modePaused => 'Paused';

  @override
  String get aMonth => 'a month';

  @override
  String get taperTitle => 'Keep one Ramadan habit';

  @override
  String get taperHint =>
      'It stays at its smallest size. The others stay as they are.';

  @override
  String get taperKeep => 'Keep this one';

  @override
  String get stateExcused => 'Excused';

  @override
  String get stateSick => 'Sick';

  @override
  String get stateTravelling => 'Travelling';

  @override
  String get stateRoad => 'On the road';

  @override
  String get stateStaying => 'Staying in a city';

  @override
  String get stateRoadLine => 'Travelling, on the road';

  @override
  String get stateStayingLine => 'Travelling, staying';

  @override
  String get statePlannedEnd => 'Planned end, if any';

  @override
  String get stateNoEnd => 'None';

  @override
  String stateUntil(String date) {
    return 'Until $date';
  }

  @override
  String get stateCovers => 'What this covers';

  @override
  String get stateExcusedNote =>
      'Prayers and fasts are hidden. Prayer times still anchor your items.';

  @override
  String get stateFastOptional => 'Fast cards are optional.';

  @override
  String get stateFourDays =>
      'Staying more than four days: pray in full, without combining.';

  @override
  String stateHadith(String n) {
    return 'The Prophet ﷺ said: «إذا مرض العبد أو سافر كتب الله له مثل ما كان يعمل مقيمًا صحيحًا»\n\"When the servant falls ill or travels, Allah records for him the like of what he used to do when resident and healthy.\" (Bukhari $n)';
  }

  @override
  String get stateHope =>
      'The full reward is hoped for whoever Allah knows would have prayed but for the excuse (Ibn Baz).';

  @override
  String get stateQuran => 'Pause Quran habits while excused';

  @override
  String get stateQuranNote =>
      'Reciting from memory is allowed (Ibn Baz). Ibn Uthaymeen allows it and holds it more cautious to recite only for a need, and he counts the daily wird as a need. The mushaf is not touched directly; if it is needed, it is held through a barrier such as gloves (Ibn Baz).';

  @override
  String get stateFromTomorrow => 'From tomorrow';

  @override
  String get onboardingLanguageTitle => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get onboardingLocationTitle => 'Where are you?';

  @override
  String get onboardingLocationHint =>
      'Prayer times are worked out for this place.';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locating => 'Finding your location…';

  @override
  String get locationFound => 'Using this phone\'s location.';

  @override
  String get locationDenied =>
      'Location is off for Mizan. Search for your city instead.';

  @override
  String get locationUnavailable =>
      'Your location could not be read. Search for your city instead.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get searchCity => 'Search for your city';

  @override
  String get noCityFound => 'No city by that name';

  @override
  String get chooseLocation => 'Choose a city or use your location.';

  @override
  String get savedPlace => 'Saved place';

  @override
  String get phonePlace => 'This phone\'s location';

  @override
  String useSuggestedMethod(String method) {
    return 'Use $method, suggested for this place';
  }

  @override
  String get onboardingMethodTitle => 'How prayer times are calculated';

  @override
  String get methodSuggested =>
      'The first is suggested for where you are. You can change it.';

  @override
  String get keptPrayersTitle => 'Which prayers do you already pray regularly?';

  @override
  String get keptPrayersHint => 'New habits are suggested after these prayers.';

  @override
  String get commitmentsTitle => 'Do you work, study or go to school?';

  @override
  String get commitmentsHint =>
      'Add the days and hours, and Mizan plans around them.';

  @override
  String get skip => 'Skip';

  @override
  String get habitsTitle => 'Pick one to three habits';

  @override
  String get habitsHint =>
      'Each starts at its smallest size. You can add more later.';

  @override
  String get extrasTitle => 'Anything else to add?';

  @override
  String get extrasHint =>
      'Medicine, supplements and tasks can go in now, or later.';

  @override
  String get honestTitle => 'Before you start';

  @override
  String get honestHabits =>
      'Most habits take two to five months; missing a day won\'t undo your progress.';

  @override
  String get privacyLine => 'Everything stays on this phone.';

  @override
  String calcMethod(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'ummAlQura': 'Umm al-Qura, Makkah',
      'muslimWorldLeague': 'Muslim World League',
      'egyptian': 'Egyptian General Authority of Survey',
      'karachi': 'University of Islamic Sciences, Karachi',
      'northAmerica': 'Islamic Society of North America',
      'moonsightingCommittee': 'Moonsighting Committee',
      'dubai': 'Dubai',
      'gulfRegion': 'Gulf region',
      'kuwait': 'Kuwait',
      'qatar': 'Qatar',
      'singapore': 'Singapore',
      'indonesian': 'Indonesia',
      'turkiye': 'Türkiye (Diyanet)',
      'tehran': 'Institute of Geophysics, Tehran',
      'jafari': 'Shia Ithna Ashari (Leva Institute, Qum)',
      'jordan': 'Jordan',
      'morocco': 'Morocco',
      'algerian': 'Algeria',
      'tunisia': 'Tunisia',
      'france': 'France (UOIF)',
      'russia': 'Russia',
      'portugal': 'Portugal',
      'other': 'Muslim World League',
    });
    return '$_temp0';
  }

  @override
  String get settingsReview => 'Review your prayer settings';

  @override
  String get settingsReviewNote =>
      'Your saved prayer settings could not be read, so they are replaced: editing starts from the default settings, and until you choose, prayer times use the Muslim World League method.';

  @override
  String get settingsPrayer => 'Prayer settings';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsHijri => 'Hijri date adjustment';

  @override
  String get hijriAsCalculated => 'As calculated';

  @override
  String get settingsDigits => 'Numbers';

  @override
  String get digitsWestern => 'Western digits';

  @override
  String get digitsArabic => 'Arabic digits';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'As the phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsHaptics => 'Vibrate on taps';

  @override
  String get settingsCalm => 'Calm mode';

  @override
  String get settingsCalmNote =>
      'Hides runs and celebrations, stills animations, and keeps only the notifications that matter: critical intake, timed tasks and adhan.';

  @override
  String get settingsWellbeing =>
      'Ask now and then whether Mizan helps or pressures me';

  @override
  String get settingsMuhasabah =>
      'A quiet reminder after Isha to look back on the day';

  @override
  String get settingsData => 'Your data';

  @override
  String get dataPrivacy =>
      'Everything stays on this phone. After an import, the previous data is kept until you delete all.';

  @override
  String get dataExportJson => 'Export everything (JSON)';

  @override
  String get dataExportCsv => 'Export history (CSV)';

  @override
  String get dataExportFailed =>
      'The export could not be made. Nothing was shared.';

  @override
  String get dataImport => 'Import a backup';

  @override
  String get dataImportExplain =>
      'An import replaces everything on this phone with the backup you choose.';

  @override
  String get dataReplace => 'Replace';

  @override
  String get dataRestored => 'Restored';

  @override
  String get dataRestoring => 'Restoring…';

  @override
  String get importUnreadable =>
      'This file could not be read. Nothing was changed.';

  @override
  String get importWrongFormat =>
      'This file is not a Mizan backup. Nothing was changed.';

  @override
  String get importUnsupportedVersion =>
      'This backup is from a version of Mizan this one cannot read. Nothing was changed.';

  @override
  String get importInvalidItem =>
      'An item in this backup could not be read. Nothing was changed.';

  @override
  String get importInvalidEvent =>
      'An entry in this backup\'s history could not be read. Nothing was changed.';

  @override
  String get importInvalidData =>
      'Part of this backup could not be read or saved. Nothing was changed.';

  @override
  String get importSwapFailed =>
      'The backup could not be put in place. Your data is as it was.';

  @override
  String get importSwapFailedRecoverable =>
      'The backup could not be put in place. Your data is safe: close Mizan and open it again to get it back.';

  @override
  String get dataDeleteAll => 'Delete all';

  @override
  String get dataDeleteExplain =>
      'This deletes everything Mizan keeps on this phone: your items, history and settings, the data kept from before an import, and any exports.';

  @override
  String get dataContinue => 'Continue';

  @override
  String get dataDeleteFinal =>
      'This cannot be undone. Mizan starts again from the beginning.';

  @override
  String get dataDeleteEverything => 'Delete everything';

  @override
  String get dataDeleteFailed => 'Not everything could be deleted. Try again.';

  @override
  String get asrTitle => 'When Asr starts';

  @override
  String get asrStandard => 'Standard';

  @override
  String get asrHanafi => 'Hanafi';

  @override
  String get asrHanafiNote =>
      'With Hanafi, Asr starts when a shadow is twice its length, so Asr\'s chosen end does not apply and its time runs to Maghrib. Combining prayers while travelling turns off.';

  @override
  String get highLatTitle => 'Far north or south';

  @override
  String get adjustTitle => 'Adjust by minutes';

  @override
  String get adjustEarlier => 'Earlier';

  @override
  String get adjustLater => 'Later';

  @override
  String get jumuahKeepDhuhr => 'On Fridays, show Dhuhr instead of Jumu\'ah';

  @override
  String get travelCombine => 'Combine prayers while travelling on the road';

  @override
  String get stayRuleTitle => 'Staying somewhere while travelling';

  @override
  String get stayNoLimit => 'No day limit (Ibn Uthaymeen)';

  @override
  String get anchorsOnly => 'Use prayers as anchors only — don\'t log them';

  @override
  String get weekStartTitle => 'The week starts on';

  @override
  String get notificationsOffLine =>
      'Notifications are off in your phone\'s settings.';

  @override
  String get exactNotice =>
      'Adhan and critical reminders can arrive a few minutes off until exact alarms are allowed.';

  @override
  String get exactAllow => 'Allow exact alarms';

  @override
  String get reliabilityTitle => 'Reminders not arriving?';

  @override
  String get reliabilityIntro =>
      'Some phones pause apps in the background to save battery. These steps let Mizan\'s reminders arrive on time.';

  @override
  String get batteryOpen => 'Open battery settings';

  @override
  String get batteryFallback =>
      'You\'ll find this setting under Mizan\'s app info, in your phone\'s Settings.';

  @override
  String get batteryStepsSamsung =>
      'Open battery settings, show all apps, and turn optimization off for Mizan.\nIn Settings, open Battery, then Background usage limits.\nIf Mizan is under Sleeping apps or Deep sleeping apps, remove it there.';

  @override
  String get batteryStepsXiaomi =>
      'In Settings, open Apps, then Manage apps, then Mizan.\nTurn on Autostart.\nUnder Battery saver, choose No restrictions.';

  @override
  String get batteryStepsHuawei =>
      'In Settings, open Battery, then App launch.\nFind Mizan and turn off Manage automatically.\nIn the window that opens, leave all three switches on.';

  @override
  String get batteryStepsOneplus =>
      'In Settings, open Apps, then Mizan, then Battery usage.\nTurn on Allow background activity.\nIf your phone shows Allow auto launch, turn that on too.';

  @override
  String get batteryStepsVivo =>
      'In Settings, open Battery, then Background power consumption management.\nFind Mizan and choose Allow.\nIf your phone has Autostart, turn it on for Mizan.';

  @override
  String get batteryStepsGeneric =>
      'Open battery settings below.\nShow all apps, then find Mizan.\nChoose Don\'t optimize, or Unrestricted.';

  @override
  String get adhanTitle => 'Adhan';

  @override
  String get adhanSoundTitle => 'Adhan sound';

  @override
  String get adhanSoundDefault => 'Default';

  @override
  String get digestsTitle => 'Digests, after';

  @override
  String get digestsHint => 'Up to three a day, each listing what\'s due next.';

  @override
  String get axiomReminder => 'A reminder when a commitment starts';

  @override
  String get channelCritical => 'Critical reminders';

  @override
  String get channelAdhan => 'Adhan';

  @override
  String get channelTasks => 'Tasks';

  @override
  String get channelDigest => 'Digests';

  @override
  String get channelAxiom => 'Commitments';

  @override
  String adjustMinutes(String n) {
    return '$n min';
  }

  @override
  String stayIbnBaz(String n) {
    return 'More than $n days counts as resident (Ibn Baz)';
  }

  @override
  String highLatRule(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'recommended': 'Recommended',
      'middleOfTheNight': 'Middle of the night',
      'seventhOfTheNight': 'A seventh of the night',
      'twilightAngle': 'Twilight angle',
      'other': 'Recommended',
    });
    return '$_temp0';
  }

  @override
  String digestMore(String n) {
    return 'and $n more';
  }

  @override
  String get digestsFull =>
      'Up to three a day: turn one off to choose another.';

  @override
  String get muhasabahQuote =>
      '“Take yourselves to account before you are taken to account, and weigh yourselves before you are weighed.”';

  @override
  String get muhasabahQuoteBy => 'Umar ibn al-Khattab';

  @override
  String get muhasabahBlessings => 'Blessings to thank for';

  @override
  String get muhasabahReturn => 'To return to';

  @override
  String get muhasabahPrayers => 'Your prayers in their time';

  @override
  String get muhasabahPrivate => 'Only you see this.';

  @override
  String get muhasabahNextStep => 'One small step for tomorrow';

  @override
  String labelled(String label, String value) {
    return '$label: $value';
  }

  @override
  String get statsIntake => 'Intake';

  @override
  String get statsCommitments => 'Commitments';

  @override
  String get thisWeek => 'This week';

  @override
  String get lastWeek => 'Last week';

  @override
  String hoursSpan(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n hours',
      one: '$n hour',
    );
    return '$_temp0';
  }

  @override
  String daysChanged(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days changed in the last 4 weeks',
      one: '$n day changed in the last 4 weeks',
      zero: 'No days changed in the last 4 weeks',
    );
    return '$_temp0';
  }

  @override
  String get last4Weeks => 'In the last 4 weeks';

  @override
  String tasksDone(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n tasks done',
      one: '$n task done',
    );
    return '$_temp0';
  }

  @override
  String appointmentsKept(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n appointments kept',
      one: '$n appointment kept',
    );
    return '$_temp0';
  }

  @override
  String rescheduledCount(String n) {
    return '$n rescheduled';
  }

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Muharram',
      'm2': 'Safar',
      'm3': 'Rabi al-Awwal',
      'm4': 'Rabi al-Akhir',
      'm5': 'Jumada al-Ula',
      'm6': 'Jumada al-Akhirah',
      'm7': 'Rajab',
      'm8': 'Shaban',
      'm9': 'Ramadan',
      'm10': 'Shawwal',
      'm11': 'Dhu al-Qadah',
      'other': 'Dhu al-Hijjah',
    });
    return '$_temp0';
  }

  @override
  String hijriMonthYear(String month, String year) {
    return '$month $year';
  }

  @override
  String doneUntil(String time) {
    return 'Done until $time';
  }

  @override
  String get edit => 'Edit';

  @override
  String get undoLog => 'Undo';

  @override
  String get stopItem => 'Stop';

  @override
  String get stopNote =>
      'Stop it from today? The days before stay as they are.';

  @override
  String get stopFromToday => 'Stop from today';

  @override
  String get keepIt => 'Keep it';

  @override
  String get settingsLocation => 'Location';

  @override
  String get widgetNext => 'Next';

  @override
  String get widgetNothingDue => 'Nothing due now';

  @override
  String get widgetOpenApp => 'Open Mizan';

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year';
  }
}
