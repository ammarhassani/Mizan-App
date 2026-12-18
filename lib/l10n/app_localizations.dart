import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Lock-screen text for critical intake; generic unless the user opts in.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderGeneric;

  /// Opt-in reminder text naming the item.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {name}'**
  String reminderNamed(String name);

  /// Title of the grouped digest notification.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} reminder} other{{count} reminders}}'**
  String digestTitle(int count);

  /// Notification for a timed task.
  ///
  /// In en, this message translates to:
  /// **'Coming up: {name}'**
  String taskUpcoming(String name);

  /// Adhan notification text.
  ///
  /// In en, this message translates to:
  /// **'Time for {prayer}'**
  String adhanNow(String prayer);

  /// Notification when a fixed block of the day starts.
  ///
  /// In en, this message translates to:
  /// **'{name} is starting'**
  String axiomStarting(String name);

  /// Notification action: mark done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// End of the Now queue; the list always ends.
  ///
  /// In en, this message translates to:
  /// **'Done until {prayer}, {time}'**
  String endCardUntil(String prayer, String time);

  /// Greeting on the first open of a new day.
  ///
  /// In en, this message translates to:
  /// **'New day. Bismillah.'**
  String get welcomeBack;

  /// Quiet acknowledgement after a worship completion.
  ///
  /// In en, this message translates to:
  /// **'Alhamdulillah'**
  String get alhamdulillah;

  /// Prayer name.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// Prayer name.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// Prayer name.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// Prayer name.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// Prayer name.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// Friday congregational prayer.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get jumuah;

  /// Intake state: taken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get taken;

  /// Intake state: skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// Intake state: user is unsure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get notSure;

  /// How many items remain on today's list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing left today} one{{count} left today} other{{count} left today}}'**
  String todaysListLeft(int count);

  /// Informational fact: a ladder rung was completed.
  ///
  /// In en, this message translates to:
  /// **'{rung} done'**
  String factRungDone(String rung);

  /// Informational fact: position in a path.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {of}'**
  String factStepReached(int step, int of);

  /// Informational fact: longest run of days.
  ///
  /// In en, this message translates to:
  /// **'Longest run: {run}'**
  String factBestRun(int run);

  /// Informational fact: count since Ramadan.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} day since Ramadan} other{{n} days since Ramadan}}'**
  String factCountSinceRamadan(int n);

  /// Informational fact: count this month.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} day this month} other{{n} days this month}}'**
  String factCountSinceMonth(int n);

  /// Link that opens the menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// Screen-reader label of the back mark.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Menu destination: the day view.
  ///
  /// In en, this message translates to:
  /// **'Whole day'**
  String get menuWholeDay;

  /// Menu destination: tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get menuTasks;

  /// Menu destination: habits and paths.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get menuHabits;

  /// Menu destination: excused, sick or travelling.
  ///
  /// In en, this message translates to:
  /// **'My state'**
  String get menuMyState;

  /// Menu destination: the evening self-review (muhasabah).
  ///
  /// In en, this message translates to:
  /// **'Muhasabah'**
  String get menuMuhasabah;

  /// Menu destination: statistics.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get menuStats;

  /// Menu destination: settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// Recovery screen title, shown when the database is corrupt or the app fails to start.
  ///
  /// In en, this message translates to:
  /// **'Your data could not be read'**
  String get recoveryTitle;

  /// Recovery screen: reassurance.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been deleted.'**
  String get recoveryBody;

  /// Recovery screen: what to do.
  ///
  /// In en, this message translates to:
  /// **'Export a raw copy of your data first, then try again.'**
  String get recoveryExportFirst;

  /// Recovery screen action: write every stored row to a file.
  ///
  /// In en, this message translates to:
  /// **'Export raw data'**
  String get exportRawData;

  /// Recovery screen: followed by the exported file's path on the next line.
  ///
  /// In en, this message translates to:
  /// **'Exported to:'**
  String get exportedTo;

  /// Recovery screen: the export failed.
  ///
  /// In en, this message translates to:
  /// **'The raw data could not be exported.'**
  String get exportFailed;

  /// Recovery screen action: start the app again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Recovery screen action when the database will not open: copy its file as it is.
  ///
  /// In en, this message translates to:
  /// **'Export the raw file'**
  String get exportRawFile;

  /// The prayer card's one primary action.
  ///
  /// In en, this message translates to:
  /// **'Prayed'**
  String get prayed;

  /// Quiet link on a habit, intake or task card.
  ///
  /// In en, this message translates to:
  /// **'Skip today'**
  String get skipToday;

  /// Quiet link: show the card again in 15 minutes.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// Link under the Now screen to the day view.
  ///
  /// In en, this message translates to:
  /// **'See the whole day'**
  String get seeWholeDay;

  /// Screen-reader label of the + mark that adds an item.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Answer on a dose card past its follow-up.
  ///
  /// In en, this message translates to:
  /// **'Not taken'**
  String get notTaken;

  /// A dose unanswered past its follow-up: a question, never a verdict.
  ///
  /// In en, this message translates to:
  /// **'Did you take the {time} dose?'**
  String doseQuestion(String time);

  /// A dose's amount and its time.
  ///
  /// In en, this message translates to:
  /// **'{dose} at {time}'**
  String doseAt(String dose, String time);

  /// When the dose was last taken.
  ///
  /// In en, this message translates to:
  /// **'Last taken today {time}'**
  String lastTakenToday(String time);

  /// When the dose was last taken.
  ///
  /// In en, this message translates to:
  /// **'Last taken yesterday {time}'**
  String lastTakenYesterday(String time);

  /// When the dose was last taken; date is day/month.
  ///
  /// In en, this message translates to:
  /// **'Last taken {date} {time}'**
  String lastTakenOn(String date, String time);

  /// A prayer's chosen time ends at time.
  ///
  /// In en, this message translates to:
  /// **'Open until {time}'**
  String openUntil(String time);

  /// Past a prayer's chosen time, still owed: no time, no verdict.
  ///
  /// In en, this message translates to:
  /// **'Pray it now'**
  String get prayItNow;

  /// A traveller's shortened prayer.
  ///
  /// In en, this message translates to:
  /// **'{count} rak\'ahs'**
  String twoRakahs(String count);

  /// A traveller staying: logs the combined prayer as prayed now.
  ///
  /// In en, this message translates to:
  /// **'Prayed {prayer} with it'**
  String prayedWithIt(String prayer);

  /// Status line: the commitment running now, in its own name.
  ///
  /// In en, this message translates to:
  /// **'{name} until {time}'**
  String axiomUntil(String name, String time);

  /// Status line: a commitment's prayer break.
  ///
  /// In en, this message translates to:
  /// **'Paused for {prayer}'**
  String pausedFor(String prayer);

  /// Status line: a prayer break while excused; names no prayer.
  ///
  /// In en, this message translates to:
  /// **'On a break until {time}'**
  String onBreakUntil(String time);

  /// The one fact about what comes next.
  ///
  /// In en, this message translates to:
  /// **'Then: {what} at {time}'**
  String thenAt(String what, String time);

  /// The one fact about what comes next, already due.
  ///
  /// In en, this message translates to:
  /// **'Then: {what}'**
  String thenOnly(String what);

  /// How many more cards are due before the next prayer (2 or more); n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{n} more before {prayer}}}'**
  String moreBefore(int count, String n, String prayer);

  /// Line under the Now screen: open items on Today's list.
  ///
  /// In en, this message translates to:
  /// **'Today\'s list, {count} left'**
  String listLeft(String count);

  /// Welcome back card action.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin'**
  String get begin;

  /// An item's timing: after a prayer or another item.
  ///
  /// In en, this message translates to:
  /// **'After {name}'**
  String afterAnchor(String name);

  /// Where something ends: a time, or a prayer's name.
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String untilTime(String time);

  /// A clock window.
  ///
  /// In en, this message translates to:
  /// **'{start}–{end}'**
  String timeSpan(String start, String end);

  /// A task's own time and length; count picks the form, minutes is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{time} for {minutes} min}}'**
  String forMinutes(int count, String time, String minutes);

  /// Where a habit stands on its path.
  ///
  /// In en, this message translates to:
  /// **'{rung}, step {step} of {of}'**
  String pathStep(String rung, String step, String of);

  /// A card made optional by a state (sick, travelling).
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// A night habit missed last night, open to make up until Dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Make up last night\'s {name}'**
  String makeUpLastNight(String name);

  /// Opens the partial-amount entry on a card.
  ///
  /// In en, this message translates to:
  /// **'Log part'**
  String get logPart;

  /// Progress toward a target amount.
  ///
  /// In en, this message translates to:
  /// **'{logged} of {target} {unit}'**
  String amountOf(String logged, String target, String unit);

  /// Adds an amount.
  ///
  /// In en, this message translates to:
  /// **'+{amount} {unit}'**
  String plusAmount(String amount, String unit);

  /// A capped season card's progress this month.
  ///
  /// In en, this message translates to:
  /// **'{done} of {max}'**
  String ofCount(String done, String max);

  /// The Ramadan khatma plan; count picks the form, pages is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{pages} page a day} other{{pages} pages a day}}'**
  String khatmaPerDay(int count, String pages);

  /// Offered when the khatma plan is far above the user's floor; no pressure.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Keep your {pages} page a day} other{Keep your {pages} pages a day}}'**
  String keepPages(int count, String pages);

  /// Title of the fresh-start card on a new Hijri month.
  ///
  /// In en, this message translates to:
  /// **'A fresh start'**
  String get freshStart;

  /// Eid card: opens the choice of one Ramadan habit to keep.
  ///
  /// In en, this message translates to:
  /// **'Choose a habit to keep'**
  String get eidTaperChoose;

  /// A unit's name for count of it; a unit the user typed shows as written.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, pages{{count, plural, =1{page} other{pages}}} verses{{count, plural, =1{verse} other{verses}}} rakahs{{count, plural, =1{rak\'ah} other{rak\'ahs}}} sessions{{count, plural, =1{session} other{sessions}}} prayers{{count, plural, =1{prayer} other{prayers}}} fasts{{count, plural, =1{fast} other{fasts}}} visits{{count, plural, =1{visit} other{visits}}} steps{{count, plural, =1{step} other{steps}}} nights{{count, plural, =1{night} other{nights}}} meals{{count, plural, =1{meal} other{meals}}} L{{count, plural, =1{L} other{L}}} ml{ml} mg{mg} g{g} IU{IU} mcg{mcg} tablet{{count, plural, =1{tablet} other{tablets}}} capsule{{count, plural, =1{capsule} other{capsules}}} sachet{{count, plural, =1{sachet} other{sachets}}} pill{{count, plural, =1{pill} other{pills}}} drop{{count, plural, =1{drop} other{drops}}} puff{{count, plural, =1{puff} other{puffs}}} injection{{count, plural, =1{injection} other{injections}}} days{{count, plural, =1{day} other{days}}} other{{unit}}}'**
  String unitName(num count, String unit);

  /// The khatma card once the user chose to keep their own floor this Ramadan.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your pace: {pages} page a day} other{Your pace: {pages} pages a day}}'**
  String yourPace(int count, String pages);

  /// Title of Today's list on the Now screen.
  ///
  /// In en, this message translates to:
  /// **'Today\'s list'**
  String get todaysList;

  /// Today's list, collapsed: how many are still open of all on it; numbers as written.
  ///
  /// In en, this message translates to:
  /// **'{open} of {all} left'**
  String listLeftOf(String open, String all);

  /// Today's list section: anytime intake.
  ///
  /// In en, this message translates to:
  /// **'Intake'**
  String get listIntake;

  /// Today's list section: anytime habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get listHabits;

  /// Today's list section: tasks for today.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get listTasks;

  /// Today's list action: show every item, grouped.
  ///
  /// In en, this message translates to:
  /// **'Open the list'**
  String get openList;

  /// Today's list action: back to what is left.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// Sets something aside for now, with no penalty: Today's list until the next item, the wellbeing question for 28 days.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Today's list link: offers the open tasks to pick for today.
  ///
  /// In en, this message translates to:
  /// **'Add a task for today'**
  String get addTaskToday;

  /// Quiet refusal of a fourth task pick today (the daily cap is three); never an error.
  ///
  /// In en, this message translates to:
  /// **'Three for today'**
  String get threeForToday;

  /// The task offer when no open task is left to pick.
  ///
  /// In en, this message translates to:
  /// **'No open tasks'**
  String get noOpenTasks;

  /// Screen-reader label of the tick shown after a completion.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get logged;

  /// The first completion of a life habit after a gap of a day or more; never a count of the gap.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get welcomeBackLife;

  /// The first completion of a worship habit after a gap of a day or more; never a count of the gap.
  ///
  /// In en, this message translates to:
  /// **'Welcome back. Alhamdulillah.'**
  String get welcomeBackWorship;

  /// The occasional wellbeing question on the end card; the answer stays on the device.
  ///
  /// In en, this message translates to:
  /// **'Is Mizan helping you or pressuring you?'**
  String get wellbeingQuestion;

  /// Answer to the wellbeing question.
  ///
  /// In en, this message translates to:
  /// **'Helping me'**
  String get wellbeingHelps;

  /// Answer to the wellbeing question.
  ///
  /// In en, this message translates to:
  /// **'Pressuring me'**
  String get wellbeingPressures;

  /// A day's date: weekday, day of the month (as written), month.
  ///
  /// In en, this message translates to:
  /// **'{weekday} {day} {month}'**
  String dayDate(String weekday, String day, String month);

  /// A day's date in another year than this one: weekday, day of the month, month, year (numbers as written).
  ///
  /// In en, this message translates to:
  /// **'{weekday} {day} {month} {year}'**
  String dayDateYear(String weekday, String day, String month, String year);

  /// A weekday's name, by its three-letter code (sun is other).
  ///
  /// In en, this message translates to:
  /// **'{day, select, mon{Monday} tue{Tuesday} wed{Wednesday} thu{Thursday} fri{Friday} sat{Saturday} other{Sunday}}'**
  String weekday(String day);

  /// A Gregorian month's name, by its three-letter code (dec is other).
  ///
  /// In en, this message translates to:
  /// **'{month, select, jan{January} feb{February} mar{March} apr{April} may{May} jun{June} jul{July} aug{August} sep{September} oct{October} nov{November} other{December}}'**
  String monthName(String month);

  /// Day view: the period from sunrise to Dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// Day view, after midnight: the Mizan day goes on until Fajr. Never 'the night of' the next day.
  ///
  /// In en, this message translates to:
  /// **'Night, still {weekday}'**
  String stillDay(String weekday);

  /// Day view marker: a plain fact (fiqh D9); the prayer is still owed after it, never 'late'.
  ///
  /// In en, this message translates to:
  /// **'Asr\'s chosen time ends'**
  String get asrChosenEnds;

  /// Day view marker at midnight: a plain fact (fiqh D1); the prayer is still owed after it, never 'late'.
  ///
  /// In en, this message translates to:
  /// **'Isha\'s chosen time ends'**
  String get ishaChosenEnds;

  /// Screen-reader label of the day view's line at the current time.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// Day view: shows the day before.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// Day view: shows the day after.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// A prayer past its whole time with nothing logged: logs it as made up (Muslim 684). No verdict, no time.
  ///
  /// In en, this message translates to:
  /// **'I prayed it'**
  String get iPrayedIt;

  /// A habit's line action in the day view: choose a new time, just today or from now on.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveIt;

  /// Screen-reader label of the sun dragged to choose a time.
  ///
  /// In en, this message translates to:
  /// **'New time'**
  String get newTime;

  /// Moves one habit's time for today only.
  ///
  /// In en, this message translates to:
  /// **'Just today'**
  String get justToday;

  /// Moves one habit's time from today on.
  ///
  /// In en, this message translates to:
  /// **'From now on'**
  String get fromNowOn;

  /// A one-off appointment whose time has passed: choose another day and time. No penalty.
  ///
  /// In en, this message translates to:
  /// **'Pick a new time'**
  String get pickNewTime;

  /// Saves a choice.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// A change from now on or a new time could not be saved: the item already has a change from a later day. Quiet, never an error.
  ///
  /// In en, this message translates to:
  /// **'This item has a later change scheduled'**
  String get laterChange;

  /// Item editor, first step: choose a kind.
  ///
  /// In en, this message translates to:
  /// **'What are you adding?'**
  String get editorKindTitle;

  /// Item editor: the intake kind.
  ///
  /// In en, this message translates to:
  /// **'Intake: medicine, supplements, water'**
  String get kindIntake;

  /// Item editor: the habit kind.
  ///
  /// In en, this message translates to:
  /// **'A habit I am growing'**
  String get kindHabit;

  /// Item editor: the task kind.
  ///
  /// In en, this message translates to:
  /// **'A task to get done'**
  String get kindTask;

  /// Item editor: the name step.
  ///
  /// In en, this message translates to:
  /// **'What is it called?'**
  String get editorNameTitle;

  /// Item editor: label of the name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// Item editor: above the presets.
  ///
  /// In en, this message translates to:
  /// **'Or start from one of these'**
  String get orPickOne;

  /// Item editor: the name is empty. Quiet, never an error.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get nameNeeded;

  /// Item editor: on to the next step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Item editor: the owner's question, spec 6.1.2.
  ///
  /// In en, this message translates to:
  /// **'Does this have a time?'**
  String get hasTimeTitle;

  /// Item editor: it has a time.
  ///
  /// In en, this message translates to:
  /// **'Yes, it has a time'**
  String get hasTimeYes;

  /// Item editor: anytime.
  ///
  /// In en, this message translates to:
  /// **'No, any time'**
  String get hasTimeNo;

  /// Item editor: the anytime period step.
  ///
  /// In en, this message translates to:
  /// **'When is it due?'**
  String get anytimeTitle;

  /// Anytime, due today.
  ///
  /// In en, this message translates to:
  /// **'Any time today'**
  String get periodDay;

  /// Anytime, due this week.
  ///
  /// In en, this message translates to:
  /// **'Any time this week'**
  String get periodWeek;

  /// Anytime, due this month.
  ///
  /// In en, this message translates to:
  /// **'Any time this month'**
  String get periodMonth;

  /// Item editor: the timing step.
  ///
  /// In en, this message translates to:
  /// **'When?'**
  String get timingTitle;

  /// Item editor: one of several times in a day; n as written.
  ///
  /// In en, this message translates to:
  /// **'Time {n}'**
  String timingNumber(String n);

  /// Timing: a fixed time.
  ///
  /// In en, this message translates to:
  /// **'At a time'**
  String get modeFixed;

  /// Timing: a window.
  ///
  /// In en, this message translates to:
  /// **'Between two times'**
  String get modeWindow;

  /// Timing: after an anchor.
  ///
  /// In en, this message translates to:
  /// **'After an event'**
  String get modeAfter;

  /// A time given on the clock.
  ///
  /// In en, this message translates to:
  /// **'A clock time'**
  String get refClock;

  /// A time given from an anchor (a prayer, sunrise, a commitment).
  ///
  /// In en, this message translates to:
  /// **'Around an event'**
  String get refEvent;

  /// A window: its start.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get windowFrom;

  /// A window: its end.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get windowUntil;

  /// The hour wheel, to screen readers.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get hourName;

  /// The minute wheel, to screen readers.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get minuteName;

  /// The offset from an anchor.
  ///
  /// In en, this message translates to:
  /// **'How long before or after'**
  String get offsetName;

  /// No offset from the anchor.
  ///
  /// In en, this message translates to:
  /// **'At the time'**
  String get offsetNone;

  /// Minutes before an anchor or an appointment; count picks the form, minutes is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{minutes} min before}}'**
  String offsetBefore(int count, String minutes);

  /// Minutes after an anchor; count picks the form, minutes is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{minutes} min after}}'**
  String offsetAfter(int count, String minutes);

  /// A fixed time: its length.
  ///
  /// In en, this message translates to:
  /// **'How long it lasts'**
  String get durationName;

  /// A fixed time with no length.
  ///
  /// In en, this message translates to:
  /// **'No set length'**
  String get durationNone;

  /// A length in minutes; count picks the form, minutes is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{minutes} min}}'**
  String minutesLong(int count, String minutes);

  /// After an event: add its deadline.
  ///
  /// In en, this message translates to:
  /// **'Add a time to be done by'**
  String get endTimeAdd;

  /// After an event: its deadline.
  ///
  /// In en, this message translates to:
  /// **'Done by'**
  String get endTimeLabel;

  /// After an event: remove its deadline.
  ///
  /// In en, this message translates to:
  /// **'No time to be done by'**
  String get endTimeNone;

  /// Another time in the same day (a dose at 08:00 and 20:00).
  ///
  /// In en, this message translates to:
  /// **'Add another time'**
  String get addTiming;

  /// Removes one of several times.
  ///
  /// In en, this message translates to:
  /// **'Remove this time'**
  String get removeTiming;

  /// An anchor: a prayer's window ends.
  ///
  /// In en, this message translates to:
  /// **'{prayer} ends'**
  String anchorPrayerEnds(String prayer);

  /// An anchor, after an event: sunrise.
  ///
  /// In en, this message translates to:
  /// **'After sunrise'**
  String get afterSunrise;

  /// An anchor: a commitment starts.
  ///
  /// In en, this message translates to:
  /// **'{name} starts'**
  String anchorStarts(String name);

  /// An anchor: a commitment ends.
  ///
  /// In en, this message translates to:
  /// **'{name} ends'**
  String anchorEnds(String name);

  /// An anchor: another item is logged done.
  ///
  /// In en, this message translates to:
  /// **'{name} is done'**
  String anchorDone(String name);

  /// A voluntary-worship habit timed in a disliked time (Bukhari 586, Muslim 831). A note; saving is never blocked.
  ///
  /// In en, this message translates to:
  /// **'This time is one in which voluntary prayer is disliked'**
  String get dislikedNote;

  /// The nearest allowed time, offered.
  ///
  /// In en, this message translates to:
  /// **'Use {time} instead'**
  String useTimeInstead(String time);

  /// Item editor: the repeat step.
  ///
  /// In en, this message translates to:
  /// **'How often?'**
  String get repeatTitle;

  /// Repeat: once.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get repeatOnce;

  /// Repeat: daily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get repeatDaily;

  /// Repeat: chosen weekdays.
  ///
  /// In en, this message translates to:
  /// **'On chosen days'**
  String get repeatWeekdays;

  /// Repeat: X times per week or month.
  ///
  /// In en, this message translates to:
  /// **'A number of times'**
  String get repeatTimesPer;

  /// Repeat: every N days.
  ///
  /// In en, this message translates to:
  /// **'Every few days'**
  String get repeatEveryN;

  /// Repeat: a Gregorian day of the month.
  ///
  /// In en, this message translates to:
  /// **'Monthly, on a date'**
  String get repeatMonthly;

  /// Repeat: a Hijri day of the month.
  ///
  /// In en, this message translates to:
  /// **'Monthly, on a Hijri date'**
  String get repeatHijri;

  /// Repeat: linked to another item.
  ///
  /// In en, this message translates to:
  /// **'On days another item happens'**
  String get repeatLinked;

  /// How many times; count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} time} other{{n} times}}'**
  String timesCount(int count, String n);

  /// Times per week.
  ///
  /// In en, this message translates to:
  /// **'A week'**
  String get perWeek;

  /// Times per month.
  ///
  /// In en, this message translates to:
  /// **'A month'**
  String get perMonth;

  /// Every N days; count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {n} days}}'**
  String everyNDays(int count, String n);

  /// A day of the month; day as written.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dayOfMonth(String day);

  /// Linked repeat: the other item.
  ///
  /// In en, this message translates to:
  /// **'Which item?'**
  String get whichItem;

  /// The start date.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get startsOn;

  /// A one-off: its day.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get onDay;

  /// No end date.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get endNone;

  /// An end date.
  ///
  /// In en, this message translates to:
  /// **'Ends on a date'**
  String get endOn;

  /// Item editor: the last step, its kind fields.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsTitle;

  /// Amount type: tick.
  ///
  /// In en, this message translates to:
  /// **'Just a tick'**
  String get amountTick;

  /// Amount type: count.
  ///
  /// In en, this message translates to:
  /// **'A count'**
  String get amountCount;

  /// Amount type: measure (ml, g, mg).
  ///
  /// In en, this message translates to:
  /// **'An amount'**
  String get amountMeasure;

  /// The unit field.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// A preset's unit.
  ///
  /// In en, this message translates to:
  /// **'Counted in {unit}'**
  String unitIs(String unit);

  /// Intake: an optional target per day.
  ///
  /// In en, this message translates to:
  /// **'Target a day (optional)'**
  String get targetLabel;

  /// Intake: quick-add amounts.
  ///
  /// In en, this message translates to:
  /// **'Quick adds, separated by commas'**
  String get quickAddsLabel;

  /// Intake: the Critical switch (medicine rules).
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get critical;

  /// Under the Critical switch.
  ///
  /// In en, this message translates to:
  /// **'Medicine rules: its own reminder and clear answers'**
  String get criticalHint;

  /// Critical intake: off by default (red line 4).
  ///
  /// In en, this message translates to:
  /// **'Show the name on the lock screen'**
  String get lockScreenName;

  /// Habit class.
  ///
  /// In en, this message translates to:
  /// **'What kind of habit?'**
  String get habitClassTitle;

  /// Habit class: worship-voluntary.
  ///
  /// In en, this message translates to:
  /// **'Worship'**
  String get classWorship;

  /// Habit class: life.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get classLife;

  /// Habit: the floor, the smallest size that counts the day.
  ///
  /// In en, this message translates to:
  /// **'Start with'**
  String get floorTitle;

  /// Worship habit: a night wird (Muslim 747).
  ///
  /// In en, this message translates to:
  /// **'Night wird'**
  String get nightWird;

  /// Under the night wird switch.
  ///
  /// In en, this message translates to:
  /// **'It can be made up the next morning, until Dhuhr'**
  String get nightWirdHint;

  /// Task: notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// Task: location text.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeLabel;

  /// Task: no deadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get deadlineNone;

  /// Task: a deadline.
  ///
  /// In en, this message translates to:
  /// **'Done by a date'**
  String get deadlineOn;

  /// Task: the lead-time reminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get reminderTitle;

  /// Task: no reminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get reminderNone;

  /// Hours before; count picks the form, hours is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{hours} hour before} other{{hours} hours before}}'**
  String hoursBefore(int count, String hours);

  /// A day before.
  ///
  /// In en, this message translates to:
  /// **'A day before'**
  String get dayBefore;

  /// Items allowed during a commitment (spec 6.5).
  ///
  /// In en, this message translates to:
  /// **'Can come up during'**
  String get allowedDuringTitle;

  /// Turns an intake or a recurring task into a habit, keeping its history.
  ///
  /// In en, this message translates to:
  /// **'Make this a habit'**
  String get makeHabit;

  /// Notifications were not allowed. One quiet line; the item is saved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Reminders are off for now; you can turn them on in Settings.'**
  String get remindersOff;

  /// Validation: no timing.
  ///
  /// In en, this message translates to:
  /// **'Add a time, or choose any time'**
  String get errNoTimes;

  /// Validation: measure without unit.
  ///
  /// In en, this message translates to:
  /// **'An amount needs a unit'**
  String get errUnit;

  /// Validation: target <= 0.
  ///
  /// In en, this message translates to:
  /// **'The target must be more than zero'**
  String get errTarget;

  /// Validation: no weekday.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day'**
  String get errWeekdays;

  /// Validation: no Hijri day.
  ///
  /// In en, this message translates to:
  /// **'Choose a Hijri day'**
  String get errHijriDays;

  /// Validation: once date before start.
  ///
  /// In en, this message translates to:
  /// **'That day is before the start'**
  String get errOnceDate;

  /// Validation or saving failed for another reason. Quiet.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be saved yet'**
  String get errCannotSave;

  /// Menu destination: the user's fixed commitments.
  ///
  /// In en, this message translates to:
  /// **'My commitments'**
  String get menuCommitments;

  /// My commitments, empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing fixed yet. Work, study or school can go here.'**
  String get commitmentsNone;

  /// Adds a fixed commitment.
  ///
  /// In en, this message translates to:
  /// **'Add a commitment'**
  String get addCommitment;

  /// A commitment's row: opens its exceptions.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get commitmentChanges;

  /// Title of the commitment editor.
  ///
  /// In en, this message translates to:
  /// **'A fixed commitment'**
  String get axiomTitle;

  /// Commitment: its weekdays.
  ///
  /// In en, this message translates to:
  /// **'On these days'**
  String get axiomDays;

  /// A commitment's hours block, numbered; n as written.
  ///
  /// In en, this message translates to:
  /// **'Block {n}'**
  String axiomBlockNumber(String n);

  /// Adds another block of hours.
  ///
  /// In en, this message translates to:
  /// **'Add another block'**
  String get addBlock;

  /// Removes a block of hours.
  ///
  /// In en, this message translates to:
  /// **'Remove this block'**
  String get removeBlock;

  /// Travel buffer before and after a commitment.
  ///
  /// In en, this message translates to:
  /// **'Time to get there and back'**
  String get travelTitle;

  /// Travel time before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get travelBefore;

  /// Travel time after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get travelAfter;

  /// No travel time.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get travelNone;

  /// Commitment: how long each prayer pauses it.
  ///
  /// In en, this message translates to:
  /// **'Prayer breaks'**
  String get breaksTitle;

  /// A prayer's break length (a wheel's name).
  ///
  /// In en, this message translates to:
  /// **'{prayer} break'**
  String breakLength(String prayer);

  /// Fixes the time of a prayer's break.
  ///
  /// In en, this message translates to:
  /// **'Set a time for {prayer}'**
  String breakAtSet(String prayer);

  /// Goes back to the prayer's own start.
  ///
  /// In en, this message translates to:
  /// **'Start the {prayer} break with the prayer'**
  String breakAtUse(String prayer);

  /// A prayer's break time.
  ///
  /// In en, this message translates to:
  /// **'{prayer} break starts at'**
  String breakAtLabel(String prayer);

  /// Title of a commitment's exceptions.
  ///
  /// In en, this message translates to:
  /// **'Changes to {name}'**
  String exceptionsTitle(String name);

  /// The commitment does not happen today.
  ///
  /// In en, this message translates to:
  /// **'Off today'**
  String get exOffToday;

  /// Other hours for today only.
  ///
  /// In en, this message translates to:
  /// **'Different hours today'**
  String get exHoursToday;

  /// A run of days off or with other hours.
  ///
  /// In en, this message translates to:
  /// **'Exception period'**
  String get exPeriod;

  /// Saves today's other hours.
  ///
  /// In en, this message translates to:
  /// **'Set these hours'**
  String get exSetHours;

  /// Exception period: first day.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get exFirstDay;

  /// Exception period: last day.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get exLastDay;

  /// An exception where the commitment is off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get exPeriodOff;

  /// An exception with other hours.
  ///
  /// In en, this message translates to:
  /// **'Different hours'**
  String get exPeriodHours;

  /// Saves the exception period.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get exApply;

  /// Exceptions from today on.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get exUpcoming;

  /// No exceptions from today on.
  ///
  /// In en, this message translates to:
  /// **'No changes coming up.'**
  String get exNone;

  /// An exception's other hours.
  ///
  /// In en, this message translates to:
  /// **'Hours {start} to {end}'**
  String exRowHours(String start, String end);

  /// An exception's first and last day.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String exRowRange(String from, String to);

  /// Days in an exception period; count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{n} days}}'**
  String exRowDays(int count, String n);

  /// Undoes one exception.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get exUndo;

  /// Undoes every day of an exception period.
  ///
  /// In en, this message translates to:
  /// **'Undo period'**
  String get exUndoPeriod;

  /// Screen reader hint on the status line's commitment.
  ///
  /// In en, this message translates to:
  /// **'Hold for changes'**
  String get holdForChanges;

  /// Task list section: the picks and what is due.
  ///
  /// In en, this message translates to:
  /// **'For today'**
  String get tasksForToday;

  /// Task list section: undone untimed tasks; never 'overdue'.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get tasksStillOpen;

  /// Task list section: timed tasks in the next seven days.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get tasksComingUp;

  /// A task whose deadline is today; never 'overdue'.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// Task list: opens the editor on a task.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// Task list with nothing on it.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksNone;

  /// A still-open task: pick it for today.
  ///
  /// In en, this message translates to:
  /// **'Pick for today'**
  String get pickForToday;

  /// A picked task: take it off today's picks.
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get notToday;

  /// A timed task's day and time; time as written.
  ///
  /// In en, this message translates to:
  /// **'{day} at {time}'**
  String taskWhen(String day, String time);

  /// Habit library: a habit the user makes up, with a path made for it.
  ///
  /// In en, this message translates to:
  /// **'Your own habit'**
  String get ownHabit;

  /// Habit library: the user's habits.
  ///
  /// In en, this message translates to:
  /// **'Your habits'**
  String get yourHabits;

  /// Habit library: the paths a habit can start on.
  ///
  /// In en, this message translates to:
  /// **'Start a path'**
  String get startAPath;

  /// Enrolling: the habit has no time of its own.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get anyTime;

  /// The if-then plan: when, then what the user will do.
  ///
  /// In en, this message translates to:
  /// **'{when}, {what}'**
  String ifThen(String when, String what);

  /// What the user will do on a path, by path id, at a floor (already written: '1 page', 'once a week').
  ///
  /// In en, this message translates to:
  /// **'{path, select, quran_wird{I will read {floor}} qiyam{I will pray the night prayer with {floor}} rawatib{I will pray {floor} of the Sunnah prayers} duha{I will pray {floor} of Duha} adhkar_morning{I will say the morning adhkar {floor}} adhkar_evening{I will say the evening adhkar {floor}} tasbih_after_prayer{I will say the tasbih after {floor}} fast_mon_thu{I will fast {floor}} ayyam_al_beed_path{I will fast {floor}} gym_visits{I will go to the gym {floor}} walking_steps{I will reach my step goal {floor}} reading_pages{I will read {floor}} sleep_bedtime{I will be in bed on time {floor}} other{I will keep it: {floor}}}'**
  String habitPlan(String path, String floor);

  /// A floor that is a count in a week or month; count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{period, select, week{{count, plural, =1{once a week} other{{n} times a week}}} other{{count, plural, =1{once a month} other{{n} times a month}}}}'**
  String timesPer(String period, int count, String n);

  /// A floor that is weekdays: their names, listed.
  ///
  /// In en, this message translates to:
  /// **'on {days}'**
  String onWeekdays(String days);

  /// A floor that is Hijri days of the month, listed as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{on day {days} of each Hijri month} other{on days {days} of each Hijri month}}'**
  String onHijriDays(int count, String days);

  /// Enrolling: real history already counts on the path's current rung. Numbers as written.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already done {done} of {of}'**
  String headStart(String done, String of);

  /// A number of a habit's natural units (day, week, month); n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, week{{count, plural, =1{{n} week} other{{n} weeks}}} month{{count, plural, =1{{n} month} other{{n} months}}} other{{count, plural, =1{{n} day} other{{n} days}}}}'**
  String unitSpan(String unit, int count, String n);

  /// Rolling consistency: done units of the last ones ('21 of the last 28 days').
  ///
  /// In en, this message translates to:
  /// **'{done} of the last {span}'**
  String consistencyLine(String done, String span);

  /// A habit's reserves left (they keep a run going); neutral, never a warning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Reserves refill with the next Hijri month} =1{1 reserve left this Hijri month} other{{n} reserves left this Hijri month}}'**
  String reservesLeft(int count, String n);

  /// A habit's current run, private. Never 'streak'.
  ///
  /// In en, this message translates to:
  /// **'Current run: {span}'**
  String runNow(String span);

  /// A habit's longest run, private.
  ///
  /// In en, this message translates to:
  /// **'Longest run: {span}'**
  String runLongest(String span);

  /// Early in a rung: the progress made.
  ///
  /// In en, this message translates to:
  /// **'{amount} so far'**
  String rungSoFar(String amount);

  /// Near a rung's end: what remains.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String rungToGo(String amount);

  /// Near a rung's end, what remains at the floor in force (per: night or day).
  ///
  /// In en, this message translates to:
  /// **'{per, select, night{{count, plural, =1{At {floor} a night, about {n} night to go} other{At {floor} a night, about {n} nights to go}}} other{{count, plural, =1{At {floor} a day, about {n} day to go} other{At {floor} a day, about {n} days to go}}}}'**
  String paceLeft(String per, int count, String n, String floor);

  /// A path with every rung reached.
  ///
  /// In en, this message translates to:
  /// **'Every rung of this path is reached'**
  String get pathDone;

  /// The quiet step-up offer: the next floor. Never applied without a tap.
  ///
  /// In en, this message translates to:
  /// **'Ready for {floor}?'**
  String readyFor(String floor);

  /// Accepts the step-up offer.
  ///
  /// In en, this message translates to:
  /// **'Yes, from today'**
  String get stepUpYes;

  /// The graduation offer, shown only when eligible.
  ///
  /// In en, this message translates to:
  /// **'Kept steadily for weeks. Graduated, its cards stop and it stays on Today\'s list.'**
  String get graduateWhy;

  /// Accepts graduation.
  ///
  /// In en, this message translates to:
  /// **'Graduate'**
  String get graduate;

  /// A graduated habit.
  ///
  /// In en, this message translates to:
  /// **'Graduated: it lives on Today\'s list'**
  String get graduatedNote;

  /// Habit screen: its mode.
  ///
  /// In en, this message translates to:
  /// **'How it is kept'**
  String get habitModeTitle;

  /// Habit mode: normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get modeNormal;

  /// Habit mode: counts and stats hidden.
  ///
  /// In en, this message translates to:
  /// **'Just mark done, no numbers'**
  String get modeNoNumbers;

  /// Habit mode: paused, no cards.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get modePaused;

  /// A custom path's rung period.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get aMonth;

  /// Eid taper: choose one habit kept in Ramadan.
  ///
  /// In en, this message translates to:
  /// **'Keep one Ramadan habit'**
  String get taperTitle;

  /// Eid taper: what keeping it does.
  ///
  /// In en, this message translates to:
  /// **'It stays at its smallest size. The others stay as they are.'**
  String get taperHint;

  /// Eid taper: keeps the chosen habit.
  ///
  /// In en, this message translates to:
  /// **'Keep this one'**
  String get taperKeep;

  /// My state: excused (menstruation, postpartum). The only place this word is ever shown (red line 10).
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get stateExcused;

  /// My state: sick; also its status line.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get stateSick;

  /// My state: the travelling question, above its two modes.
  ///
  /// In en, this message translates to:
  /// **'Travelling'**
  String get stateTravelling;

  /// Travelling mode: on the road (fiqh D2).
  ///
  /// In en, this message translates to:
  /// **'On the road'**
  String get stateRoad;

  /// Travelling mode: staying in a city (fiqh D2). Arabic «نازل», a traveller stopped, never «إقامة» (residency): Ibn Baz, Majmu' 30/236.
  ///
  /// In en, this message translates to:
  /// **'Staying in a city'**
  String get stateStaying;

  /// Status line while travelling on the road.
  ///
  /// In en, this message translates to:
  /// **'Travelling, on the road'**
  String get stateRoadLine;

  /// Status line while travelling, staying in a city.
  ///
  /// In en, this message translates to:
  /// **'Travelling, staying'**
  String get stateStayingLine;

  /// My state: an optional planned end, chosen before a state starts.
  ///
  /// In en, this message translates to:
  /// **'Planned end, if any'**
  String get statePlannedEnd;

  /// My state: no planned end.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get stateNoEnd;

  /// A state's planned end: the last day it covers.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String stateUntil(String date);

  /// My state: the period's scope; each item can be added or removed.
  ///
  /// In en, this message translates to:
  /// **'What this covers'**
  String get stateCovers;

  /// Excused scope (spec 6.9.1). Worship copy: for scholar review.
  ///
  /// In en, this message translates to:
  /// **'Prayers and fasts are hidden. Prayer times still anchor your items.'**
  String get stateExcusedNote;

  /// What the app does: fast cards become optional while Sick, or Travelling and not resident (spec 6.9.1, fiqh D3). Not a ruling. Worship copy: for scholar review.
  ///
  /// In en, this message translates to:
  /// **'Fast cards are optional.'**
  String get stateFastOptional;

  /// Staying, planned for more than four days, under Ibn Baz's rule (fiqh D3). Neutral. Worship copy: for scholar review.
  ///
  /// In en, this message translates to:
  /// **'Staying more than four days: pray in full, without combining.'**
  String get stateFourDays;

  /// Sick and Travelling: the hadith itself, quoted, never a promise in the app's voice and never a reason to skip (fiqh D8; Bukhari 2996; Ibn Baz, Majmu' 15/421). n is 2996 as written. Worship copy: for scholar review.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ said: «إذا مرض العبد أو سافر كتب الله له مثل ما كان يعمل مقيمًا صحيحًا»\n\"When the servant falls ill or travels, Allah records for him the like of what he used to do when resident and healthy.\" (Bukhari {n})'**
  String stateHadith(String n);

  /// Excused: a hope, «يُرجى», as Ibn Baz words it (binbaz.org.sa fatwa 23550; fiqh D8). Worship copy: for scholar review.
  ///
  /// In en, this message translates to:
  /// **'The full reward is hoped for whoever Allah knows would have prayed but for the excuse (Ibn Baz).'**
  String get stateHope;

  /// Setting quranInExcused: off by default, so Quran habits go on.
  ///
  /// In en, this message translates to:
  /// **'Pause Quran habits while excused'**
  String get stateQuran;

  /// The scholars' positions under the Excused Quran setting, never 'scholars differ' (fiqh D8; rulings check section 3). Worship copy: for scholar review.
  ///
  /// In en, this message translates to:
  /// **'Reciting from memory is allowed (Ibn Baz). Ibn Uthaymeen allows it and holds it more cautious to recite only for a need, and he counts the daily wird as a need. The mushaf is not touched directly; if it is needed, it is held through a barrier such as gloves (Ibn Baz).'**
  String get stateQuranNote;

  /// A scope removal holds from tomorrow: today stays as it was (R27; engine coverage is per day).
  ///
  /// In en, this message translates to:
  /// **'From tomorrow'**
  String get stateFromTomorrow;

  /// Onboarding, page 1: the app's language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get onboardingLanguageTitle;

  /// The Arabic choice, written in Arabic in both languages.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// The English choice, written in English in both languages.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Onboarding, page 2: the location prayer times are worked out for.
  ///
  /// In en, this message translates to:
  /// **'Where are you?'**
  String get onboardingLocationTitle;

  /// Onboarding location page: why it is asked.
  ///
  /// In en, this message translates to:
  /// **'Prayer times are worked out for this place.'**
  String get onboardingLocationHint;

  /// Onboarding: read the phone's location (asks for location permission, only here).
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// Onboarding: while the phone's location is read.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locating;

  /// Onboarding: the phone's location was read and saved; it follows the phone.
  ///
  /// In en, this message translates to:
  /// **'Using this phone\'s location.'**
  String get locationFound;

  /// Onboarding: location permission refused. One line; never blocks.
  ///
  /// In en, this message translates to:
  /// **'Location is off for Mizan. Search for your city instead.'**
  String get locationDenied;

  /// Onboarding: allowed, but no position (location off, timeout).
  ///
  /// In en, this message translates to:
  /// **'Your location could not be read. Search for your city instead.'**
  String get locationUnavailable;

  /// Onboarding: location refused for good; opens the phone's settings for the app.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// Onboarding: the city search field's label. Arabic or Latin names.
  ///
  /// In en, this message translates to:
  /// **'Search for your city'**
  String get searchCity;

  /// Onboarding: the city search found nothing. Quiet.
  ///
  /// In en, this message translates to:
  /// **'No city by that name'**
  String get noCityFound;

  /// Onboarding: Next tapped before a place was chosen. Quiet.
  ///
  /// In en, this message translates to:
  /// **'Choose a city or use your location.'**
  String get chooseLocation;

  /// Location screen, at the top: the label before the place saved now (a city, or phonePlace).
  ///
  /// In en, this message translates to:
  /// **'Saved place'**
  String get savedPlace;

  /// Location screen: the saved place follows the phone, not a city.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s location'**
  String get phonePlace;

  /// Location screen: one quiet toggle when the chosen place's suggested calculation method differs from the one in use. One tap chooses it; it is saved only with the place, on Save. It never switches by itself.
  ///
  /// In en, this message translates to:
  /// **'Use {method}, suggested for this place'**
  String useSuggestedMethod(String method);

  /// Onboarding, page 3: the calculation method.
  ///
  /// In en, this message translates to:
  /// **'How prayer times are calculated'**
  String get onboardingMethodTitle;

  /// Onboarding method page: the suggestion comes first.
  ///
  /// In en, this message translates to:
  /// **'The first is suggested for where you are. You can change it.'**
  String get methodSuggested;

  /// Onboarding, page 4 (spec 6.16), as written. Only shapes which prayers habits are suggested after; never counted or shown.
  ///
  /// In en, this message translates to:
  /// **'Which prayers do you already pray regularly?'**
  String get keptPrayersTitle;

  /// Onboarding kept-prayers page: what the answer is for.
  ///
  /// In en, this message translates to:
  /// **'New habits are suggested after these prayers.'**
  String get keptPrayersHint;

  /// Onboarding, page 5: fixed commitments (skippable).
  ///
  /// In en, this message translates to:
  /// **'Do you work, study or go to school?'**
  String get commitmentsTitle;

  /// Onboarding commitments page.
  ///
  /// In en, this message translates to:
  /// **'Add the days and hours, and Mizan plans around them.'**
  String get commitmentsHint;

  /// Onboarding: go on without adding anything on this page.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Onboarding, page 6: 1-3 habits from the library or the user's own.
  ///
  /// In en, this message translates to:
  /// **'Pick one to three habits'**
  String get habitsTitle;

  /// Onboarding habits page: the smallest floor is pre-selected.
  ///
  /// In en, this message translates to:
  /// **'Each starts at its smallest size. You can add more later.'**
  String get habitsHint;

  /// Onboarding, page 7: optional intake and tasks, now or later.
  ///
  /// In en, this message translates to:
  /// **'Anything else to add?'**
  String get extrasTitle;

  /// Onboarding extras page.
  ///
  /// In en, this message translates to:
  /// **'Medicine, supplements and tasks can go in now, or later.'**
  String get extrasHint;

  /// Onboarding, last page: the honest copy and the privacy line.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get honestTitle;

  /// Spec 6.16, as written. Never '21 days', no streak or identity claims.
  ///
  /// In en, this message translates to:
  /// **'Most habits take two to five months; missing a day won\'t undo your progress.'**
  String get honestHabits;

  /// Spec 6.16: the privacy statement. Nothing leaves the device.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this phone.'**
  String get privacyLine;

  /// A prayer time calculation method, by the engine's CalcMethod name.
  ///
  /// In en, this message translates to:
  /// **'{method, select, ummAlQura{Umm al-Qura, Makkah} muslimWorldLeague{Muslim World League} egyptian{Egyptian General Authority of Survey} karachi{University of Islamic Sciences, Karachi} northAmerica{Islamic Society of North America} moonsightingCommittee{Moonsighting Committee} dubai{Dubai} gulfRegion{Gulf region} kuwait{Kuwait} qatar{Qatar} singapore{Singapore} indonesian{Indonesia} turkiye{Türkiye (Diyanet)} tehran{Institute of Geophysics, Tehran} jafari{Shia Ithna Ashari (Leva Institute, Qum)} jordan{Jordan} morocco{Morocco} algerian{Algeria} tunisia{Tunisia} france{France (UOIF)} russia{Russia} portugal{Portugal} other{Muslim World League}}'**
  String calcMethod(String method);

  /// Settings, at the top when the saved prayer settings cannot be read (plan 02 carry).
  ///
  /// In en, this message translates to:
  /// **'Review your prayer settings'**
  String get settingsReview;

  /// Under the review row: why, and what is in use meanwhile.
  ///
  /// In en, this message translates to:
  /// **'Your saved prayer settings could not be read, so they are replaced: editing starts from the default settings, and until you choose, prayer times use the Muslim World League method.'**
  String get settingsReviewNote;

  /// Settings row and the prayer settings screen's title (spec 6.4).
  ///
  /// In en, this message translates to:
  /// **'Prayer settings'**
  String get settingsPrayer;

  /// Settings row and the notifications screen's title (spec 6.14).
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Settings: shift the computed Hijri date by whole days (spec 6.17).
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment'**
  String get settingsHijri;

  /// Hijri adjustment of zero days.
  ///
  /// In en, this message translates to:
  /// **'As calculated'**
  String get hijriAsCalculated;

  /// Settings: which digits numbers are written in.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get settingsDigits;

  /// Digits choice: 0-9.
  ///
  /// In en, this message translates to:
  /// **'Western digits'**
  String get digitsWestern;

  /// Digits choice: Arabic-Indic digits.
  ///
  /// In en, this message translates to:
  /// **'Arabic digits'**
  String get digitsArabic;

  /// Settings: light, dark or as the phone.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// Theme choice: follow the phone.
  ///
  /// In en, this message translates to:
  /// **'As the phone'**
  String get themeSystem;

  /// Theme choice.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme choice.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Settings switch: haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on taps'**
  String get settingsHaptics;

  /// Settings switch (spec 6.17).
  ///
  /// In en, this message translates to:
  /// **'Calm mode'**
  String get settingsCalm;

  /// What Calm mode turns off (spec 6.17); neutral.
  ///
  /// In en, this message translates to:
  /// **'Hides runs and celebrations, stills animations, and keeps only the notifications that matter: critical intake, timed tasks and adhan.'**
  String get settingsCalmNote;

  /// Settings switch: the occasional one-tap wellbeing question (spec 6.17).
  ///
  /// In en, this message translates to:
  /// **'Ask now and then whether Mizan helps or pressures me'**
  String get settingsWellbeing;

  /// Settings switch: the evening muhasabah reminder.
  ///
  /// In en, this message translates to:
  /// **'A quiet reminder after Isha to look back on the day'**
  String get settingsMuhasabah;

  /// Settings row and the data screen's title (spec 6.13, 6.17).
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsData;

  /// Data screen: the privacy line (plan 02 carry). True: an import keeps the replaced database beside the new one until delete all.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this phone. After an import, the previous data is kept until you delete all.'**
  String get dataPrivacy;

  /// Data screen action: the full JSON backup, handed to the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Export everything (JSON)'**
  String get dataExportJson;

  /// Data screen action: the event history as CSV, handed to the share sheet.
  ///
  /// In en, this message translates to:
  /// **'Export history (CSV)'**
  String get dataExportCsv;

  /// Data screen: an export or the share sheet failed.
  ///
  /// In en, this message translates to:
  /// **'The export could not be made. Nothing was shared.'**
  String get dataExportFailed;

  /// Data screen action: restore from a Mizan JSON backup.
  ///
  /// In en, this message translates to:
  /// **'Import a backup'**
  String get dataImport;

  /// Asked before the file picker opens: an import is a full replace, never a merge.
  ///
  /// In en, this message translates to:
  /// **'An import replaces everything on this phone with the backup you choose.'**
  String get dataImportExplain;

  /// Confirms the import; the picker opens next.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get dataReplace;

  /// Data screen: the import succeeded.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get dataRestored;

  /// Data screen: a quiet line from Replace until the import's result.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get dataRestoring;

  /// Import error unreadable: not a readable JSON file.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read. Nothing was changed.'**
  String get importUnreadable;

  /// Import error wrongFormat: JSON, but not a Mizan backup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Mizan backup. Nothing was changed.'**
  String get importWrongFormat;

  /// Import error unsupportedVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a version of Mizan this one cannot read. Nothing was changed.'**
  String get importUnsupportedVersion;

  /// Import error invalidItem.
  ///
  /// In en, this message translates to:
  /// **'An item in this backup could not be read. Nothing was changed.'**
  String get importInvalidItem;

  /// Import error invalidEvent.
  ///
  /// In en, this message translates to:
  /// **'An entry in this backup\'s history could not be read. Nothing was changed.'**
  String get importInvalidEvent;

  /// Import error invalidData: anything else in the file that does not fit, and any I/O failure (reading the pick, writing the new database).
  ///
  /// In en, this message translates to:
  /// **'Part of this backup could not be read or saved. Nothing was changed.'**
  String get importInvalidData;

  /// Import error swapFailed: the files could not be swapped; the old data was kept.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be put in place. Your data is as it was.'**
  String get importSwapFailed;

  /// Import error swapFailedRecoverable: the swap failed half-way; the next launch restores the old data.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be put in place. Your data is safe: close Mizan and open it again to get it back.'**
  String get importSwapFailedRecoverable;

  /// Data screen action: delete everything; asks twice.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get dataDeleteAll;

  /// Delete all, first ask: what goes.
  ///
  /// In en, this message translates to:
  /// **'This deletes everything Mizan keeps on this phone: your items, history and settings, the data kept from before an import, and any exports.'**
  String get dataDeleteExplain;

  /// Delete all, first ask: on to the second.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get dataContinue;

  /// Delete all, second ask; the app returns to onboarding afterwards.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Mizan starts again from the beginning.'**
  String get dataDeleteFinal;

  /// Delete all, second ask: the final action, on a plain slab (never red).
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get dataDeleteEverything;

  /// Delete all failed part-way.
  ///
  /// In en, this message translates to:
  /// **'Not everything could be deleted. Try again.'**
  String get dataDeleteFailed;

  /// Prayer settings: the Asr method.
  ///
  /// In en, this message translates to:
  /// **'When Asr starts'**
  String get asrTitle;

  /// Asr choice: a shadow equal to its length (Shafi'i, Maliki, Hanbali).
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get asrStandard;

  /// Asr choice: a shadow twice its length.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get asrHanafi;

  /// Fiqh D9 and spec 6.4: what the Hanafi choice changes.
  ///
  /// In en, this message translates to:
  /// **'With Hanafi, Asr starts when a shadow is twice its length, so Asr\'s chosen end does not apply and its time runs to Maghrib. Combining prayers while travelling turns off.'**
  String get asrHanafiNote;

  /// Prayer settings: the high-latitude rule.
  ///
  /// In en, this message translates to:
  /// **'Far north or south'**
  String get highLatTitle;

  /// Prayer settings: per-prayer minute offsets.
  ///
  /// In en, this message translates to:
  /// **'Adjust by minutes'**
  String get adjustTitle;

  /// Moves a prayer time one minute earlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get adjustEarlier;

  /// Moves a prayer time one minute later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get adjustLater;

  /// Prayer settings switch (spec 6.4).
  ///
  /// In en, this message translates to:
  /// **'On Fridays, show Dhuhr instead of Jumu\'ah'**
  String get jumuahKeepDhuhr;

  /// Prayer settings switch (spec 6.4, fiqh D2).
  ///
  /// In en, this message translates to:
  /// **'Combine prayers while travelling on the road'**
  String get travelCombine;

  /// Prayer settings: the stay rule (fiqh D3).
  ///
  /// In en, this message translates to:
  /// **'Staying somewhere while travelling'**
  String get stayRuleTitle;

  /// Stay rule choice, fiqh D3.
  ///
  /// In en, this message translates to:
  /// **'No day limit (Ibn Uthaymeen)'**
  String get stayNoLimit;

  /// Spec 6.4, as written: a switch; on means prayers are not logged.
  ///
  /// In en, this message translates to:
  /// **'Use prayers as anchors only — don\'t log them'**
  String get anchorsOnly;

  /// Prayer settings: the first day of the week.
  ///
  /// In en, this message translates to:
  /// **'The week starts on'**
  String get weekStartTitle;

  /// One quiet line when notifications were asked for and are off. Never a warning.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in your phone\'s settings.'**
  String get notificationsOffLine;

  /// Android only, once: exact alarms are not allowed.
  ///
  /// In en, this message translates to:
  /// **'Adhan and critical reminders can arrive a few minutes off until exact alarms are allowed.'**
  String get exactNotice;

  /// Opens the system setting for exact alarms.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get exactAllow;

  /// Notifications (Android only): opens the battery guidance; also its title. Calm, no blame.
  ///
  /// In en, this message translates to:
  /// **'Reminders not arriving?'**
  String get reliabilityTitle;

  /// Battery guidance: why the steps help. No blame, no alarm words.
  ///
  /// In en, this message translates to:
  /// **'Some phones pause apps in the background to save battery. These steps let Mizan\'s reminders arrive on time.'**
  String get reliabilityIntro;

  /// Battery guidance: opens the phone's battery optimization list (or Mizan's app info).
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get batteryOpen;

  /// Battery guidance: one quiet line when the battery settings could not be opened.
  ///
  /// In en, this message translates to:
  /// **'You\'ll find this setting under Mizan\'s app info, in your phone\'s Settings.'**
  String get batteryFallback;

  /// Battery guidance for Samsung (One UI): one step per line; menu names as the phone shows them.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings, show all apps, and turn optimization off for Mizan.\nIn Settings, open Battery, then Background usage limits.\nIf Mizan is under Sleeping apps or Deep sleeping apps, remove it there.'**
  String get batteryStepsSamsung;

  /// Battery guidance for Xiaomi, Redmi and POCO (MIUI, HyperOS): one step per line.
  ///
  /// In en, this message translates to:
  /// **'In Settings, open Apps, then Manage apps, then Mizan.\nTurn on Autostart.\nUnder Battery saver, choose No restrictions.'**
  String get batteryStepsXiaomi;

  /// Battery guidance for Huawei and Honor (EMUI, MagicOS): one step per line.
  ///
  /// In en, this message translates to:
  /// **'In Settings, open Battery, then App launch.\nFind Mizan and turn off Manage automatically.\nIn the window that opens, leave all three switches on.'**
  String get batteryStepsHuawei;

  /// Battery guidance for OnePlus, OPPO and realme (OxygenOS, ColorOS): one step per line.
  ///
  /// In en, this message translates to:
  /// **'In Settings, open Apps, then Mizan, then Battery usage.\nTurn on Allow background activity.\nIf your phone shows Allow auto launch, turn that on too.'**
  String get batteryStepsOneplus;

  /// Battery guidance for vivo (Funtouch OS, OriginOS): one step per line.
  ///
  /// In en, this message translates to:
  /// **'In Settings, open Battery, then Background power consumption management.\nFind Mizan and choose Allow.\nIf your phone has Autostart, turn it on for Mizan.'**
  String get batteryStepsVivo;

  /// Battery guidance for any other phone (Pixel and stock Android): one step per line.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings below.\nShow all apps, then find Mizan.\nChoose Don\'t optimize, or Unrestricted.'**
  String get batteryStepsGeneric;

  /// Notifications: adhan per prayer.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get adhanTitle;

  /// Notifications: which adhan recording plays (shown only when a cleared one ships).
  ///
  /// In en, this message translates to:
  /// **'Adhan sound'**
  String get adhanSoundTitle;

  /// Notifications: the phone's own notification sound for the adhan.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get adhanSoundDefault;

  /// Notifications: which prayers a digest follows.
  ///
  /// In en, this message translates to:
  /// **'Digests, after'**
  String get digestsTitle;

  /// Spec 6.14: at most three digests a day.
  ///
  /// In en, this message translates to:
  /// **'Up to three a day, each listing what\'s due next.'**
  String get digestsHint;

  /// Notifications switch: the axiom start reminder (off by default).
  ///
  /// In en, this message translates to:
  /// **'A reminder when a commitment starts'**
  String get axiomReminder;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Critical reminders'**
  String get channelCritical;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get channelAdhan;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get channelTasks;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Digests'**
  String get channelDigest;

  /// Android notification channel name.
  ///
  /// In en, this message translates to:
  /// **'Commitments'**
  String get channelAxiom;

  /// A prayer's minute offset, signed, in the user's digits.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String adjustMinutes(String n);

  /// Stay rule choice, fiqh D3 (the default).
  ///
  /// In en, this message translates to:
  /// **'More than {n} days counts as resident (Ibn Baz)'**
  String stayIbnBaz(String n);

  /// A high-latitude rule, by the engine's HighLatRule name.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, recommended{Recommended} middleOfTheNight{Middle of the night} seventhOfTheNight{A seventh of the night} twilightAngle{Twilight angle} other{Recommended}}'**
  String highLatRule(String rule);

  /// The end of a digest's list: how many more are due, in the user's digits.
  ///
  /// In en, this message translates to:
  /// **'and {n} more'**
  String digestMore(String n);

  /// Notifications: a fourth digest was refused; quiet, never a warning.
  ///
  /// In en, this message translates to:
  /// **'Up to three a day: turn one off to choose another.'**
  String get digestsFull;

  /// Muhasabah: the words of Umar ibn al-Khattab (spec 6.13), never attributed to the Prophet. Worship copy: for scholar review.
  ///
  /// In en, this message translates to:
  /// **'“Take yourselves to account before you are taken to account, and weigh yourselves before you are weighed.”'**
  String get muhasabahQuote;

  /// Muhasabah: who said the quote. Umar, not the Prophet (spec 6.13).
  ///
  /// In en, this message translates to:
  /// **'Umar ibn al-Khattab'**
  String get muhasabahQuoteBy;

  /// Muhasabah: what was done today, as blessings to thank Allah for. Never a count, never 'accepted'.
  ///
  /// In en, this message translates to:
  /// **'Blessings to thank for'**
  String get muhasabahBlessings;

  /// Muhasabah: what is still open today, to return to. Never 'missed', never a count.
  ///
  /// In en, this message translates to:
  /// **'To return to'**
  String get muhasabahReturn;

  /// Muhasabah: each prayer's rolling consistency within its window; private.
  ///
  /// In en, this message translates to:
  /// **'Your prayers in their time'**
  String get muhasabahPrayers;

  /// Muhasabah: the prayer consistency is private.
  ///
  /// In en, this message translates to:
  /// **'Only you see this.'**
  String get muhasabahPrivate;

  /// Muhasabah's last line: one open habit with its anchor, for tomorrow.
  ///
  /// In en, this message translates to:
  /// **'One small step for tomorrow'**
  String get muhasabahNextStep;

  /// A value after its label ('Fajr: 19 of the last 28 days').
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String labelled(String label, String value);

  /// Stats: the intake section (medicine, supplements, water).
  ///
  /// In en, this message translates to:
  /// **'Intake'**
  String get statsIntake;

  /// Stats: the fixed commitments (axioms) section.
  ///
  /// In en, this message translates to:
  /// **'Commitments'**
  String get statsCommitments;

  /// Stats: a commitment's hours this week.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// Stats: a commitment's hours last week.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get lastWeek;

  /// A number of hours; count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} hour} other{{n} hours}}'**
  String hoursSpan(int count, String n);

  /// Stats: days a commitment was off or had other hours (its exceptions); count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No days changed in the last 4 weeks} =1{{n} day changed in the last 4 weeks} other{{n} days changed in the last 4 weeks}}'**
  String daysChanged(int count, String n);

  /// Stats: the span of the task counts.
  ///
  /// In en, this message translates to:
  /// **'In the last 4 weeks'**
  String get last4Weeks;

  /// Stats: tasks done; count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} task done} other{{n} tasks done}}'**
  String tasksDone(int count, String n);

  /// Stats: timed tasks done on their day; count picks the form, n is the number as written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} appointment kept} other{{n} appointments kept}}'**
  String appointmentsKept(int count, String n);

  /// Stats: timed tasks whose time was changed; n is the number as written. Descriptive, never a penalty.
  ///
  /// In en, this message translates to:
  /// **'{n} rescheduled'**
  String rescheduledCount(String n);

  /// A Hijri month's name, by its code m1 to m12 (m12 is other).
  ///
  /// In en, this message translates to:
  /// **'{month, select, m1{Muharram} m2{Safar} m3{Rabi al-Awwal} m4{Rabi al-Akhir} m5{Jumada al-Ula} m6{Jumada al-Akhirah} m7{Rajab} m8{Shaban} m9{Ramadan} m10{Shawwal} m11{Dhu al-Qadah} other{Dhu al-Hijjah}}'**
  String hijriMonth(String month);

  /// A Hijri month and year ('Ramadan 1447'); year as written. A recap after it gives the days kept only ('Ramadan 1447: 22 days'), never 'of' a total: the days Excused hides must not be countable (red line 10).
  ///
  /// In en, this message translates to:
  /// **'{month} {year}'**
  String hijriMonthYear(String month, String year);

  /// End of the Now queue while prayers are hidden (Excused): the next prayer's time only, never its name (red line 10).
  ///
  /// In en, this message translates to:
  /// **'Done until {time}'**
  String doneUntil(String time);

  /// Opens an item's or a commitment's editor, from its line in the day view or a task's row.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Takes back the latest log of one line (a mis-tap): written as an undo, nothing deleted.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoLog;

  /// A quiet link in an editor or a habit's screen: asks once, then stops the item from today.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopItem;

  /// The one confirmation before an item stops: it leaves from today; its past stays.
  ///
  /// In en, this message translates to:
  /// **'Stop it from today? The days before stay as they are.'**
  String get stopNote;

  /// Confirms stopping an item from today.
  ///
  /// In en, this message translates to:
  /// **'Stop from today'**
  String get stopFromToday;

  /// Cancels stopping an item.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// Settings row: where prayer times are worked out; opens the same place picker as onboarding.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocation;

  /// Home-screen widget: the heading over the next item due.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get widgetNext;

  /// Home-screen widget: nothing timed is due. Neutral, never a verdict.
  ///
  /// In en, this message translates to:
  /// **'Nothing due now'**
  String get widgetNothingDue;

  /// Home-screen widget with nothing current to show (no or an expired snapshot): a tap opens the app.
  ///
  /// In en, this message translates to:
  /// **'Open Mizan'**
  String get widgetOpenApp;

  /// A Hijri date ('14 Ramadan 1447'), on the home-screen widget; day and year as written.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year}'**
  String hijriDate(String day, String month, String year);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
