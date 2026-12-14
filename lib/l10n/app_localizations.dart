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
  /// **'That is all until {prayer} at {time}.'**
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

  /// Placeholder for a screen a later build adds.
  ///
  /// In en, this message translates to:
  /// **'Coming in this build'**
  String get comingSoon;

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
