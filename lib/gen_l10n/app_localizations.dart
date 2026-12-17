import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen_l10n/app_localizations.dart';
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
    Locale('en'),
    Locale('id'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @stickCatalog.
  ///
  /// In en, this message translates to:
  /// **'Instant coffee sticks'**
  String get stickCatalog;

  /// No description provided for @cupCatalog.
  ///
  /// In en, this message translates to:
  /// **'Café drinks'**
  String get cupCatalog;

  /// No description provided for @stickSearch.
  ///
  /// In en, this message translates to:
  /// **'Search brand or flavor'**
  String get stickSearch;

  /// No description provided for @stickNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching coffee sticks.'**
  String get stickNoMatch;

  /// No description provided for @stickBasis.
  ///
  /// In en, this message translates to:
  /// **'Each row is an alternative for the same target, not an extra serving. Check your package label.'**
  String get stickBasis;

  /// No description provided for @stickActual.
  ///
  /// In en, this message translates to:
  /// **'Sachets you actually drank'**
  String get stickActual;

  /// No description provided for @stickActualHint.
  ///
  /// In en, this message translates to:
  /// **'For example: 0.5, 1 or 1.25'**
  String get stickActualHint;

  /// No description provided for @stickAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount you drank (up to 2 decimal places).'**
  String get stickAmountError;

  /// No description provided for @stickSpecs.
  ///
  /// In en, this message translates to:
  /// **'{grams} g × {count} · ~{mg} mg/sachet'**
  String stickSpecs(String grams, String count, String mg);

  /// No description provided for @stickEquivalent.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} sachets'**
  String stickEquivalent(String amount);

  /// No description provided for @studyStickSpecs.
  ///
  /// In en, this message translates to:
  /// **'{grams} g · ~{mg} mg/sachet ({year} study)'**
  String studyStickSpecs(String grams, String mg, String year);

  /// No description provided for @studyStickEquivalent.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} sachets · estimate only'**
  String studyStickEquivalent(String amount);

  /// No description provided for @stickCount.
  ///
  /// In en, this message translates to:
  /// **'{amount} sachets'**
  String stickCount(String amount);

  /// No description provided for @stickSavedPrecision.
  ///
  /// In en, this message translates to:
  /// **'The log stores caffeine to the nearest mg.'**
  String get stickSavedPrecision;

  /// No description provided for @studyFirstTestSaved.
  ///
  /// In en, this message translates to:
  /// **'Your first alertness test is complete and saved. Thank you!'**
  String get studyFirstTestSaved;

  /// No description provided for @studyPvtWhen.
  ///
  /// In en, this message translates to:
  /// **'The study suggests testing 30 to 60 minutes after waking, up to three times a day. Follow any different schedule your study team gives you.'**
  String get studyPvtWhen;

  /// No description provided for @studyPvtWhy.
  ///
  /// In en, this message translates to:
  /// **'The test records your reaction time to help estimate alertness and inform personalized suggestions.'**
  String get studyPvtWhy;

  /// No description provided for @studyPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy questions'**
  String get studyPrivacy;

  /// No description provided for @studyWhoQ.
  ///
  /// In en, this message translates to:
  /// **'Who can see my records?'**
  String get studyWhoQ;

  /// No description provided for @studyWhoA.
  ///
  /// In en, this message translates to:
  /// **'Your study consent form explains who can access study data. You can ask the team before answering.'**
  String get studyWhoA;

  /// No description provided for @studyWhyQ.
  ///
  /// In en, this message translates to:
  /// **'Why keep records?'**
  String get studyWhyQ;

  /// No description provided for @studyWhyA.
  ///
  /// In en, this message translates to:
  /// **'Sleep, alertness goals and caffeine records inform the suggestions. The separate study questionnaires cover care work, symptoms and sleep.'**
  String get studyWhyA;

  /// No description provided for @studyWhatQ.
  ///
  /// In en, this message translates to:
  /// **'What is recorded?'**
  String get studyWhatQ;

  /// No description provided for @studyWhatA.
  ///
  /// In en, this message translates to:
  /// **'The app records the profile, sleep, drinks and alertness goals you enter and the test results you submit. Separate study forms ask about night care, physical symptoms and mood.'**
  String get studyWhatA;

  /// No description provided for @studyMediaQ.
  ///
  /// In en, this message translates to:
  /// **'Do I need to share my location, photos or recordings?'**
  String get studyMediaQ;

  /// No description provided for @studyMediaA.
  ///
  /// In en, this message translates to:
  /// **'Daily logs do not require your location, photos, audio or chat history. Hide personal details in any screenshot you choose to share.'**
  String get studyMediaA;

  /// No description provided for @studyStopQ.
  ///
  /// In en, this message translates to:
  /// **'Can I skip or stop?'**
  String get studyStopQ;

  /// No description provided for @studyStopA.
  ///
  /// In en, this message translates to:
  /// **'You can skip the questionnaires and still use the app. Contact the study team to withdraw from the study or ask about data already submitted.'**
  String get studyStopA;

  /// No description provided for @studyContactQ.
  ///
  /// In en, this message translates to:
  /// **'How do I contact the team?'**
  String get studyContactQ;

  /// No description provided for @studyContactA.
  ///
  /// In en, this message translates to:
  /// **'Use Feedback on the home screen or write to the address below. Do not include passwords or identifiable patient information.'**
  String get studyContactA;

  /// No description provided for @studyOK.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get studyOK;

  /// No description provided for @studyTour.
  ///
  /// In en, this message translates to:
  /// **'Home tour'**
  String get studyTour;

  /// No description provided for @studyTourCalendar.
  ///
  /// In en, this message translates to:
  /// **'Tap a date to see that day’s sleep and caffeine records.'**
  String get studyTourCalendar;

  /// No description provided for @studyTourAdd.
  ///
  /// In en, this message translates to:
  /// **'Use Add record to log sleep or a drink, or set a time when you want to be alert.'**
  String get studyTourAdd;

  /// No description provided for @studyTourDose.
  ///
  /// In en, this message translates to:
  /// **'Here you can see suggested caffeine amounts and times for the selected date.'**
  String get studyTourDose;

  /// No description provided for @studyTourMenu.
  ///
  /// In en, this message translates to:
  /// **'Open the top-left menu to find the three-minute alertness test.'**
  String get studyTourMenu;

  /// No description provided for @studyNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get studyNext;

  /// No description provided for @studyDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get studyDone;

  /// No description provided for @studySleepMissing.
  ///
  /// In en, this message translates to:
  /// **'Last night’s sleep is not recorded'**
  String get studySleepMissing;

  /// No description provided for @studySleepNow.
  ///
  /// In en, this message translates to:
  /// **'Log now'**
  String get studySleepNow;

  /// No description provided for @studySleepLater.
  ///
  /// In en, this message translates to:
  /// **'Remind me next time'**
  String get studySleepLater;

  /// No description provided for @studySleepPrompt.
  ///
  /// In en, this message translates to:
  /// **'It takes about 30 seconds to enter when you went to bed and got up.'**
  String get studySleepPrompt;

  /// No description provided for @studySleepHint.
  ///
  /// In en, this message translates to:
  /// **'Take about 30 seconds to enter your approximate bedtime and wake time. If you went to bed Nov 19 and woke Nov 20, enter both dates; Home counts the sleep on Nov 20. Use the daily form for awakenings and naps, including short dozes.'**
  String get studySleepHint;

  /// No description provided for @studyWakeHint.
  ///
  /// In en, this message translates to:
  /// **'When do you want to be alert, for example to accompany someone to rehab? You can set a time for today or a future day.'**
  String get studyWakeHint;

  /// No description provided for @studyDrinkHint.
  ///
  /// In en, this message translates to:
  /// **'Log coffee, tea, milk tea or energy drinks, even later in the day. If the amount is unknown, estimate by type and portion and mark it as uncertain.'**
  String get studyDrinkHint;

  /// No description provided for @studyManual.
  ///
  /// In en, this message translates to:
  /// **'For a custom drink, use the caffeine amount on the label. If no mg value is available, use a similar drink type for an estimate instead of guessing a number.'**
  String get studyManual;

  /// No description provided for @studyMgTitle.
  ///
  /// In en, this message translates to:
  /// **'What does mg mean?'**
  String get studyMgTitle;

  /// No description provided for @studyMgBody.
  ///
  /// In en, this message translates to:
  /// **'Milligrams (mg) measure caffeine, not drink volume. Amounts vary by brand and size. Open the drink options to see approximate portions.'**
  String get studyMgBody;

  /// No description provided for @studyDoseNote.
  ///
  /// In en, this message translates to:
  /// **'Suggestions are for reference, not a diagnosis or a record of intake. You may choose not to drink close to bedtime. Log the amount you actually drank.'**
  String get studyDoseNote;

  /// No description provided for @studyBeforeForm.
  ///
  /// In en, this message translates to:
  /// **'Let’s get to know you. The initial questionnaire takes about five minutes. There are no right or wrong answers; skipping it does not block the app.'**
  String get studyBeforeForm;

  /// No description provided for @studySections.
  ///
  /// In en, this message translates to:
  /// **'What do the sections cover?'**
  String get studySections;

  /// No description provided for @studySectionsBody.
  ///
  /// In en, this message translates to:
  /// **'Profile and work: your shifts and night care.\nSleep: think about the period specified in the form.\nPhysical symptoms: what has been bothering you?\nMood: how have you been feeling? Answer based on your own experience.'**
  String get studySectionsBody;

  /// No description provided for @studyFormReturn.
  ///
  /// In en, this message translates to:
  /// **'Opening or leaving the form does not submit your answers.'**
  String get studyFormReturn;

  /// No description provided for @studyCare.
  ///
  /// In en, this message translates to:
  /// **'Night care: recall whether you got up to help, how often, and whether the person seemed more confused or harder to wake than usual. Record what you saw; this is not a diagnosis. If worried, contact family or a healthcare professional.'**
  String get studyCare;

  /// No description provided for @studyPvt.
  ///
  /// In en, this message translates to:
  /// **'Sit somewhere quiet and hold the phone steady. Tap only when the cue appears; do not hold the screen in advance. Stop if you feel dizzy or uncomfortable. Follow the study schedule; you need not test every time you open the app.'**
  String get studyPvt;

  /// No description provided for @studyPvtResult.
  ///
  /// In en, this message translates to:
  /// **'Fewer milliseconds mean a faster response on this test. Compare with your own earlier results, not other people. This is not a diagnosis.'**
  String get studyPvtResult;

  /// No description provided for @studyStreak.
  ///
  /// In en, this message translates to:
  /// **'You logged seven days in a row. Thank you for keeping a record!'**
  String get studyStreak;

  /// No description provided for @studyIssue.
  ///
  /// In en, this message translates to:
  /// **'Include the date and time. Hide any personal information before attaching a screenshot.'**
  String get studyIssue;

  /// No description provided for @studyFutureSleep.
  ///
  /// In en, this message translates to:
  /// **'Log actual sleep after waking. Check the wake-up date and time.'**
  String get studyFutureSleep;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @checklistComplete.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get checklistComplete;

  /// No description provided for @stickUnitMg.
  ///
  /// In en, this message translates to:
  /// **'~{mg} mg/sachet'**
  String stickUnitMg(Object mg);

  /// No description provided for @stickSingleMg.
  ///
  /// In en, this message translates to:
  /// **'~{mg} mg/stick'**
  String stickSingleMg(Object mg);

  /// No description provided for @guideWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Want to stay alert and sleep well?'**
  String get guideWelcomeTitle;

  /// No description provided for @guideWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'WakeMate uses your sleep and drink records to suggest when and how much caffeine to have. The suggestions are for reference.'**
  String get guideWelcomeBody;

  /// No description provided for @guideDrinksTitle.
  ///
  /// In en, this message translates to:
  /// **'More than just coffee'**
  String get guideDrinksTitle;

  /// No description provided for @guideDrinksBody.
  ///
  /// In en, this message translates to:
  /// **'Log coffee, tea, milk tea or energy drinks. Choose the drink and portion, then record when you had it.'**
  String get guideDrinksBody;

  /// No description provided for @guidePrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'What are my records for?'**
  String get guidePrivacyTitle;

  /// No description provided for @guidePrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'The app uses your sleep and caffeine records for suggestions. The research questionnaires help the team understand caregiving and sleep.'**
  String get guidePrivacyBody;

  /// No description provided for @guideStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with last night'**
  String get guideStartTitle;

  /// No description provided for @guideStartBody.
  ///
  /// In en, this message translates to:
  /// **'Check your profile on the home screen. Then log last night’s sleep and set the times you want to stay alert today.'**
  String get guideStartBody;

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get guideSkip;

  /// No description provided for @guideNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideNext;

  /// No description provided for @guideFinish.
  ///
  /// In en, this message translates to:
  /// **'Start using WakeMate'**
  String get guideFinish;

  /// No description provided for @languageSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettingsTitle;

  /// No description provided for @selectYourLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language'**
  String get selectYourLanguage;

  /// No description provided for @caffeineIntake.
  ///
  /// In en, this message translates to:
  /// **'Caffeine Intake'**
  String get caffeineIntake;

  /// No description provided for @sleepDuration.
  ///
  /// In en, this message translates to:
  /// **'Sleep Duration'**
  String get sleepDuration;

  /// No description provided for @addRecord.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get addRecord;

  /// No description provided for @caffeineIntakeToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Caffeine Intake'**
  String get caffeineIntakeToday;

  /// No description provided for @sleepDurationToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sleep Duration'**
  String get sleepDurationToday;

  /// No description provided for @unitMg.
  ///
  /// In en, this message translates to:
  /// **' mg'**
  String get unitMg;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **' hours'**
  String get unitHours;

  /// No description provided for @wakeTime.
  ///
  /// In en, this message translates to:
  /// **'Wake Time'**
  String get wakeTime;

  /// No description provided for @sleepTime.
  ///
  /// In en, this message translates to:
  /// **'Sleep Time'**
  String get sleepTime;

  /// No description provided for @caffeineLog.
  ///
  /// In en, this message translates to:
  /// **'Caffeine Log'**
  String get caffeineLog;

  /// No description provided for @inputHistory.
  ///
  /// In en, this message translates to:
  /// **'Input History'**
  String get inputHistory;

  /// No description provided for @calculateRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculateRecommendation;

  /// No description provided for @recommendationHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get recommendationHistory;

  /// No description provided for @recommendationHistoryNotice.
  ///
  /// In en, this message translates to:
  /// **'For reference only.'**
  String get recommendationHistoryNotice;

  /// No description provided for @dailyQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'Daily Questionnaire'**
  String get dailyQuestionnaire;

  /// No description provided for @personalSettings.
  ///
  /// In en, this message translates to:
  /// **'Personal Settings'**
  String get personalSettings;

  /// No description provided for @alertnessTest.
  ///
  /// In en, this message translates to:
  /// **'Alertness Test'**
  String get alertnessTest;

  /// No description provided for @briefAlertnessTest.
  ///
  /// In en, this message translates to:
  /// **'Alertness Test (Short)'**
  String get briefAlertnessTest;

  /// No description provided for @pvtbAlertnessTest.
  ///
  /// In en, this message translates to:
  /// **'3-Minute Alertness Test'**
  String get pvtbAlertnessTest;

  /// No description provided for @pvtGuideContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pvtGuideContinue;

  /// No description provided for @pvtGuideDetails.
  ///
  /// In en, this message translates to:
  /// **'Test details and timing'**
  String get pvtGuideDetails;

  /// No description provided for @pvtGuideTap.
  ///
  /// In en, this message translates to:
  /// **'Tap as soon as you see green!'**
  String get pvtGuideTap;

  /// No description provided for @pvtGuideWait.
  ///
  /// In en, this message translates to:
  /// **'The button turns green after a random wait of 1 to 4 seconds. Tap it once right away. Don’t tap early or hold it down.'**
  String get pvtGuideWait;

  /// No description provided for @pvtGuideReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to start?'**
  String get pvtGuideReady;

  /// No description provided for @pvtGuideSit.
  ///
  /// In en, this message translates to:
  /// **'Sit somewhere you won’t be interrupted.'**
  String get pvtGuideSit;

  /// No description provided for @pvtGuideFocus.
  ///
  /// In en, this message translates to:
  /// **'Hold your phone steady and focus on the button.'**
  String get pvtGuideFocus;

  /// No description provided for @pvtGuideStop.
  ///
  /// In en, this message translates to:
  /// **'Stop the test if you feel dizzy or unwell.'**
  String get pvtGuideStop;

  /// No description provided for @pvtGuideReview.
  ///
  /// In en, this message translates to:
  /// **'Review instructions'**
  String get pvtGuideReview;

  /// No description provided for @pvtGuideInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Test interrupted. No result was saved. Please start again.'**
  String get pvtGuideInterrupted;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logout;

  /// No description provided for @userFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userFallback;

  /// No description provided for @addData.
  ///
  /// In en, this message translates to:
  /// **'Add Data'**
  String get addData;

  /// No description provided for @targetWakePeriod.
  ///
  /// In en, this message translates to:
  /// **'Target Wake Period'**
  String get targetWakePeriod;

  /// No description provided for @actualSleepPeriod.
  ///
  /// In en, this message translates to:
  /// **'Actual Sleep Period'**
  String get actualSleepPeriod;

  /// No description provided for @addCaffeineRecord.
  ///
  /// In en, this message translates to:
  /// **'Add Caffeine Record'**
  String get addCaffeineRecord;

  /// No description provided for @dailyQuestionnaireReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily Questionnaire Reminder'**
  String get dailyQuestionnaireReminder;

  /// No description provided for @dailyQuestionnaireMessage.
  ///
  /// In en, this message translates to:
  /// **'Please fill in today\'s daily questionnaire. If you have completed it or want to do it later, you can skip it for now.'**
  String get dailyQuestionnaireMessage;

  /// No description provided for @remindLater.
  ///
  /// In en, this message translates to:
  /// **'Remind Later'**
  String get remindLater;

  /// No description provided for @skipToday.
  ///
  /// In en, this message translates to:
  /// **'Skip Today'**
  String get skipToday;

  /// No description provided for @questionnaireLoading.
  ///
  /// In en, this message translates to:
  /// **'Questionnaire links are loading. Please try again later.'**
  String get questionnaireLoading;

  /// No description provided for @questionnaireNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Questionnaire link is not configured yet.'**
  String get questionnaireNotConfigured;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open the link.'**
  String get openFailed;

  /// No description provided for @allInputHistory.
  ///
  /// In en, this message translates to:
  /// **'All Input History'**
  String get allInputHistory;

  /// No description provided for @allInputHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Showing all active records. You can edit or delete old entries here.'**
  String get allInputHistorySubtitle;

  /// No description provided for @historyLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading input history...'**
  String get historyLoading;

  /// No description provided for @noInputRecords.
  ///
  /// In en, this message translates to:
  /// **'No input records found.'**
  String get noInputRecords;

  /// No description provided for @noSleepRecords.
  ///
  /// In en, this message translates to:
  /// **'No sleep records'**
  String get noSleepRecords;

  /// No description provided for @noWakeRecords.
  ///
  /// In en, this message translates to:
  /// **'No target wake periods'**
  String get noWakeRecords;

  /// No description provided for @noCaffeineRecords.
  ///
  /// In en, this message translates to:
  /// **'No caffeine records'**
  String get noCaffeineRecords;

  /// No description provided for @startTime.
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In en, this message translates to:
  /// **'End Time'**
  String get endTime;

  /// No description provided for @drinkingTime.
  ///
  /// In en, this message translates to:
  /// **'Drinking Time'**
  String get drinkingTime;

  /// No description provided for @drinkName.
  ///
  /// In en, this message translates to:
  /// **'Drink Name'**
  String get drinkName;

  /// No description provided for @caffeineAmountMg.
  ///
  /// In en, this message translates to:
  /// **'Caffeine Amount (mg)'**
  String get caffeineAmountMg;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this record? The backend will recalculate after deletion.'**
  String get deleteConfirmMessage;

  /// No description provided for @chooseDateTime.
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get chooseDateTime;

  /// No description provided for @dateTimeHelper.
  ///
  /// In en, this message translates to:
  /// **'You can type manually, e.g. 2026-06-23 19:30'**
  String get dateTimeHelper;

  /// No description provided for @invalidDateTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'Please use yyyy-MM-dd HH:mm format.'**
  String get invalidDateTimeFormat;

  /// No description provided for @endAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be later than start time.'**
  String get endAfterStart;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated.'**
  String get updated;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get deleted;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the update. Please try again later.'**
  String get updateFailed;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm deletion. Please try again later.'**
  String get deleteFailed;

  /// No description provided for @drinkNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the name of the drink.'**
  String get drinkNameRequired;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get networkError;

  /// No description provided for @wakePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Set Target Wake Period'**
  String get wakePageTitle;

  /// No description provided for @wakeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter the time period when you need to stay awake or focused. Future periods can be used for recommendation testing.'**
  String get wakeInstruction;

  /// No description provided for @wakeSlot.
  ///
  /// In en, this message translates to:
  /// **'Wake Period'**
  String get wakeSlot;

  /// No description provided for @addWakeSlot.
  ///
  /// In en, this message translates to:
  /// **'Add Period'**
  String get addWakeSlot;

  /// No description provided for @saveWakeSlots.
  ///
  /// In en, this message translates to:
  /// **'Save Target Wake Period'**
  String get saveWakeSlots;

  /// No description provided for @wakeSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Target wake period saved.'**
  String get wakeSaveSuccess;

  /// No description provided for @wakeSavePartial.
  ///
  /// In en, this message translates to:
  /// **'Some target wake periods were not saved.'**
  String get wakeSavePartial;

  /// No description provided for @wakeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save target wake period.'**
  String get wakeSaveFailed;

  /// No description provided for @deleteOldRecordsWarning.
  ///
  /// In en, this message translates to:
  /// **'Old records could not be cleared, but the new record was still submitted. Please remove duplicates from input history if needed.'**
  String get deleteOldRecordsWarning;

  /// No description provided for @sleepPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Actual Sleep Period'**
  String get sleepPageTitle;

  /// No description provided for @sleepInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter when you actually fell asleep and when you finally woke up.'**
  String get sleepInstruction;

  /// No description provided for @sleepStart.
  ///
  /// In en, this message translates to:
  /// **'Sleep Start'**
  String get sleepStart;

  /// No description provided for @sleepEnd.
  ///
  /// In en, this message translates to:
  /// **'Sleep End'**
  String get sleepEnd;

  /// No description provided for @saveSleep.
  ///
  /// In en, this message translates to:
  /// **'Save Sleep Period'**
  String get saveSleep;

  /// No description provided for @sleepTooLong.
  ///
  /// In en, this message translates to:
  /// **'Sleep period cannot exceed 48 hours.'**
  String get sleepTooLong;

  /// No description provided for @sleepSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sleep period saved.'**
  String get sleepSaveSuccess;

  /// No description provided for @sleepSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save sleep period.'**
  String get sleepSaveFailed;

  /// No description provided for @recommendationTitle.
  ///
  /// In en, this message translates to:
  /// **'Caffeine Recommendation'**
  String get recommendationTitle;

  /// No description provided for @calculatingRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Calculating caffeine recommendation...'**
  String get calculatingRecommendation;

  /// No description provided for @recommendationNote.
  ///
  /// In en, this message translates to:
  /// **'This may take a moment if the server is waking up.'**
  String get recommendationNote;

  /// No description provided for @recommendationFetched.
  ///
  /// In en, this message translates to:
  /// **'Recommendation updated.'**
  String get recommendationFetched;

  /// No description provided for @recommendationFailed.
  ///
  /// In en, this message translates to:
  /// **'Recommendation failed'**
  String get recommendationFailed;

  /// No description provided for @noRecommendationTitle.
  ///
  /// In en, this message translates to:
  /// **'No recommendation yet'**
  String get noRecommendationTitle;

  /// No description provided for @noRecommendationBody.
  ///
  /// In en, this message translates to:
  /// **'Make sure future target wake period and actual sleep period have been saved. If alertness is predicted to be acceptable, the model may return no caffeine recommendation.'**
  String get noRecommendationBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @recommendationItem.
  ///
  /// In en, this message translates to:
  /// **'Caffeine Recommendation'**
  String get recommendationItem;

  /// No description provided for @recommendedTiming.
  ///
  /// In en, this message translates to:
  /// **'Recommended Time'**
  String get recommendedTiming;

  /// No description provided for @recommendedAmount.
  ///
  /// In en, this message translates to:
  /// **'Recommended Amount'**
  String get recommendedAmount;

  /// No description provided for @calculateAgain.
  ///
  /// In en, this message translates to:
  /// **'Recalculate'**
  String get calculateAgain;

  /// No description provided for @noRecommendationsForDate.
  ///
  /// In en, this message translates to:
  /// **'No recommendation for this date.'**
  String get noRecommendationsForDate;

  /// No description provided for @productCatalog.
  ///
  /// In en, this message translates to:
  /// **'Product Catalog'**
  String get productCatalog;

  /// No description provided for @manualEstimate.
  ///
  /// In en, this message translates to:
  /// **'Manual Estimate'**
  String get manualEstimate;

  /// No description provided for @chooseStore.
  ///
  /// In en, this message translates to:
  /// **'Choose Store'**
  String get chooseStore;

  /// No description provided for @chooseProduct.
  ///
  /// In en, this message translates to:
  /// **'Choose Product'**
  String get chooseProduct;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @estimateCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Estimated Caffeine'**
  String get estimateCaffeine;

  /// No description provided for @chooseDrinkType.
  ///
  /// In en, this message translates to:
  /// **'Choose Drink Type'**
  String get chooseDrinkType;

  /// No description provided for @chooseAmount.
  ///
  /// In en, this message translates to:
  /// **'Choose Amount'**
  String get chooseAmount;

  /// No description provided for @strength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get strength;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @normal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normal;

  /// No description provided for @strong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strong;

  /// No description provided for @uncertainAmount.
  ///
  /// In en, this message translates to:
  /// **'The amount is uncertain'**
  String get uncertainAmount;

  /// No description provided for @uncertainAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'Mark this when the serving size or concentration is only approximate.'**
  String get uncertainAmountHelp;

  /// No description provided for @otherDrink.
  ///
  /// In en, this message translates to:
  /// **'Other Drink'**
  String get otherDrink;

  /// No description provided for @manualInput.
  ///
  /// In en, this message translates to:
  /// **'Manual Input'**
  String get manualInput;

  /// No description provided for @saveCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Save Caffeine Record'**
  String get saveCaffeine;

  /// No description provided for @caffeineSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Caffeine record saved.'**
  String get caffeineSaveSuccess;

  /// No description provided for @caffeineSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your caffeine record. Please try again later.'**
  String get caffeineSaveFailed;

  /// No description provided for @studyFutureIntake.
  ///
  /// In en, this message translates to:
  /// **'Log your drink after you have it. Check the date and time.'**
  String get studyFutureIntake;

  /// No description provided for @enterDrinkingTime.
  ///
  /// In en, this message translates to:
  /// **'Please enter drinking time.'**
  String get enterDrinkingTime;

  /// No description provided for @enterPositiveCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Please enter a caffeine amount greater than 0.'**
  String get enterPositiveCaffeine;

  /// No description provided for @caffeineIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a product near NTU Hospital or estimate caffeine manually. Product details are shown in the selected app language when available.'**
  String get caffeineIntro;

  /// No description provided for @loginWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get loginWelcome;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your Email and password'**
  String get loginSubtitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// No description provided for @loginMissingCredentials.
  ///
  /// In en, this message translates to:
  /// **'Please enter Email and password.'**
  String get loginMissingCredentials;

  /// No description provided for @loginSuccessPrefix.
  ///
  /// In en, this message translates to:
  /// **'Login successful'**
  String get loginSuccessPrefix;

  /// No description provided for @loginMissingUserId.
  ///
  /// In en, this message translates to:
  /// **'Login succeeded, but user ID was not returned.'**
  String get loginMissingUserId;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Login failed: Email or password is incorrect.'**
  String get loginInvalidCredentials;

  /// No description provided for @loginFailedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Login failed'**
  String get loginFailedPrefix;

  /// No description provided for @serverUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown server error.'**
  String get serverUnknownError;

  /// No description provided for @serverInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid response.'**
  String get serverInvalidResponse;

  /// No description provided for @serverConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to the server.'**
  String get serverConnectionError;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get noAccountPrompt;

  /// No description provided for @registerLink.
  ///
  /// In en, this message translates to:
  /// **'Register here'**
  String get registerLink;

  /// No description provided for @registerPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerPageTitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a New Account'**
  String get registerTitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerButton;

  /// No description provided for @registerMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all fields.'**
  String get registerMissingFields;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid Email format.'**
  String get invalidEmailFormat;

  /// No description provided for @registerSuccessLogin.
  ///
  /// In en, this message translates to:
  /// **'Registration successful. Please sign in.'**
  String get registerSuccessLogin;

  /// No description provided for @registerEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registration failed: this Email is already registered.'**
  String get registerEmailAlreadyRegistered;

  /// No description provided for @registerFailedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Registration failed'**
  String get registerFailedPrefix;

  /// No description provided for @bodySettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Body Information'**
  String get bodySettingsTitle;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @maleLabel.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get maleLabel;

  /// No description provided for @femaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get femaleLabel;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @ageHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your age'**
  String get ageHint;

  /// No description provided for @ageRequired.
  ///
  /// In en, this message translates to:
  /// **'Age is required.'**
  String get ageRequired;

  /// No description provided for @invalidAge.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid age.'**
  String get invalidAge;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightLabel;

  /// No description provided for @heightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your height'**
  String get heightHint;

  /// No description provided for @heightRequired.
  ///
  /// In en, this message translates to:
  /// **'Height is required.'**
  String get heightRequired;

  /// No description provided for @invalidHeight.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid height.'**
  String get invalidHeight;

  /// No description provided for @weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightLabel;

  /// No description provided for @weightHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your weight'**
  String get weightHint;

  /// No description provided for @weightRequired.
  ///
  /// In en, this message translates to:
  /// **'Weight is required.'**
  String get weightRequired;

  /// No description provided for @invalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid weight.'**
  String get invalidWeight;

  /// No description provided for @bmiHint.
  ///
  /// In en, this message translates to:
  /// **'BMI will be calculated automatically.'**
  String get bmiHint;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save settings'**
  String get settingsSaveFailed;

  /// No description provided for @settingsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load data'**
  String get settingsLoadFailed;

  /// No description provided for @settingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Data loading error'**
  String get settingsLoadError;

  /// No description provided for @settingsServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server is currently unavailable. Please try again later or contact the administrator.'**
  String get settingsServerUnavailable;

  /// No description provided for @settingsRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server response timed out. Please check your network and try again.'**
  String get settingsRequestTimeout;

  /// No description provided for @completeRequiredFieldsAndGender.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields and select gender.'**
  String get completeRequiredFieldsAndGender;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to WakeMate'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'WakeMate helps you record daily caffeine intake, sleep, and alertness, and uses personalized analysis to help you understand how caffeine may affect your daily routine and mental state.'**
  String get welcomeBody;

  /// No description provided for @welcomeFirstSteps.
  ///
  /// In en, this message translates to:
  /// **'For first-time use, please complete your basic profile first. After that, you can start recording daily caffeine intake and alertness tests.'**
  String get welcomeFirstSteps;

  /// No description provided for @baselineQuestionnaireTitle.
  ///
  /// In en, this message translates to:
  /// **'Baseline Research Questionnaire'**
  String get baselineQuestionnaireTitle;

  /// No description provided for @baselineQuestionnaireBody.
  ///
  /// In en, this message translates to:
  /// **'This questionnaire only needs to be completed once at the beginning of the study. If you have already completed it or cannot fill it in now, you may skip it and enter WakeMate.'**
  String get baselineQuestionnaireBody;

  /// No description provided for @questionnaireReturnInstruction.
  ///
  /// In en, this message translates to:
  /// **'Fill out and submit the form here. Then tap Back.'**
  String get questionnaireReturnInstruction;

  /// No description provided for @leaveQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'Leave the questionnaire?'**
  String get leaveQuestionnaire;

  /// No description provided for @unsentQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'If you haven’t submitted your answers, leaving may discard them.'**
  String get unsentQuestionnaire;

  /// No description provided for @formExternalBlocked.
  ///
  /// In en, this message translates to:
  /// **'Only this questionnaire opens here.'**
  String get formExternalBlocked;

  /// No description provided for @baselineQuestionnaireNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Baseline questionnaire links are not configured yet. You may skip and enter the app for now, or update the links later.'**
  String get baselineQuestionnaireNotConfigured;

  /// No description provided for @skipEnterApp.
  ///
  /// In en, this message translates to:
  /// **'Skip and Enter App'**
  String get skipEnterApp;

  /// No description provided for @linkNotConfiguredSuffix.
  ///
  /// In en, this message translates to:
  /// **'link is not configured yet.'**
  String get linkNotConfiguredSuffix;

  /// No description provided for @unableToOpenPrefix.
  ///
  /// In en, this message translates to:
  /// **'Unable to open'**
  String get unableToOpenPrefix;

  /// No description provided for @chineseBaselineQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'Chinese Baseline Questionnaire'**
  String get chineseBaselineQuestionnaire;

  /// No description provided for @indonesianBaselineQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'Indonesian Baseline Questionnaire'**
  String get indonesianBaselineQuestionnaire;

  /// No description provided for @chineseDailyQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'Chinese Daily Questionnaire'**
  String get chineseDailyQuestionnaire;

  /// No description provided for @indonesianDailyQuestionnaire.
  ///
  /// In en, this message translates to:
  /// **'Indonesian Daily Questionnaire'**
  String get indonesianDailyQuestionnaire;

  /// No description provided for @notificationCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationCenterTitle;

  /// No description provided for @alertnessIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Alertness Test'**
  String get alertnessIntroTitle;

  /// No description provided for @alertnessIntroBody.
  ///
  /// In en, this message translates to:
  /// **'You will complete 6 alertness test trials.\n\nDuring the test, the color on the screen will change at random times. When you see the prompt, press the button as quickly as possible.\n\nThe system records your reaction time to estimate your current alertness.\n\nWhen you are ready, tap Start Test.'**
  String get alertnessIntroBody;

  /// No description provided for @pvtbAlertnessIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'3-Minute Alertness Test (PVT-B)'**
  String get pvtbAlertnessIntroTitle;

  /// No description provided for @pvtbAlertnessIntroBody.
  ///
  /// In en, this message translates to:
  /// **'You will complete a 3-minute alertness test.\n\nDuring the test, stimuli appear after random intervals of 1 to 4 seconds. When the prompt appears, press the button as quickly as possible.\n\nThe system records average reaction time, responses over 500 ms, and early presses for later comparison with the short test and published results.\n\nWhen you are ready, tap Start Test.'**
  String get pvtbAlertnessIntroBody;

  /// No description provided for @alertnessTapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap Start'**
  String get alertnessTapToStart;

  /// No description provided for @alertnessWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get alertnessWait;

  /// No description provided for @alertnessTapNow.
  ///
  /// In en, this message translates to:
  /// **'Tap now!'**
  String get alertnessTapNow;

  /// No description provided for @alertnessTooEarly.
  ///
  /// In en, this message translates to:
  /// **'Too early. Try again.'**
  String get alertnessTooEarly;

  /// No description provided for @alertnessNoResponse.
  ///
  /// In en, this message translates to:
  /// **'No response within the time limit.'**
  String get alertnessNoResponse;

  /// No description provided for @alertnessTrialPrefix.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get alertnessTrialPrefix;

  /// No description provided for @alertnessTrialSuffix.
  ///
  /// In en, this message translates to:
  /// **''**
  String get alertnessTrialSuffix;

  /// No description provided for @millisecondsUnit.
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get millisecondsUnit;

  /// No description provided for @alertnessTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time Remaining'**
  String get alertnessTimeRemaining;

  /// No description provided for @alertnessCompletedTrials.
  ///
  /// In en, this message translates to:
  /// **'Completed Trials'**
  String get alertnessCompletedTrials;

  /// No description provided for @alertnessLapses.
  ///
  /// In en, this message translates to:
  /// **'Responses over 500 ms'**
  String get alertnessLapses;

  /// No description provided for @alertnessFalseStarts.
  ///
  /// In en, this message translates to:
  /// **'Early Presses'**
  String get alertnessFalseStarts;

  /// No description provided for @alertnessResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Result'**
  String get alertnessResultTitle;

  /// No description provided for @alertnessEachReactionTime.
  ///
  /// In en, this message translates to:
  /// **'Reaction time for each trial:'**
  String get alertnessEachReactionTime;

  /// No description provided for @alertnessAverageReactionTime.
  ///
  /// In en, this message translates to:
  /// **'Average reaction time'**
  String get alertnessAverageReactionTime;

  /// No description provided for @alertnessChooseKss.
  ///
  /// In en, this message translates to:
  /// **'Select your current alertness level (KSS):'**
  String get alertnessChooseKss;

  /// No description provided for @alertnessChooseKssHint.
  ///
  /// In en, this message translates to:
  /// **'Select KSS score'**
  String get alertnessChooseKssHint;

  /// No description provided for @alertnessRetest.
  ///
  /// In en, this message translates to:
  /// **'Test Again'**
  String get alertnessRetest;

  /// No description provided for @alertnessDoneClose.
  ///
  /// In en, this message translates to:
  /// **'Done and Close'**
  String get alertnessDoneClose;

  /// No description provided for @alertnessDataSent.
  ///
  /// In en, this message translates to:
  /// **'Data submitted successfully.'**
  String get alertnessDataSent;

  /// No description provided for @alertnessSubmitFailedStatus.
  ///
  /// In en, this message translates to:
  /// **'Submit failed. Status code:'**
  String get alertnessSubmitFailedStatus;

  /// No description provided for @alertnessNetworkSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Network error. Unable to submit data.'**
  String get alertnessNetworkSubmitFailed;

  /// No description provided for @tapHere.
  ///
  /// In en, this message translates to:
  /// **'Tap Here'**
  String get tapHere;

  /// No description provided for @startTest.
  ///
  /// In en, this message translates to:
  /// **'Start Test'**
  String get startTest;

  /// No description provided for @kss1.
  ///
  /// In en, this message translates to:
  /// **'Extremely alert'**
  String get kss1;

  /// No description provided for @kss2.
  ///
  /// In en, this message translates to:
  /// **'Very alert'**
  String get kss2;

  /// No description provided for @kss3.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get kss3;

  /// No description provided for @kss4.
  ///
  /// In en, this message translates to:
  /// **'Rather alert'**
  String get kss4;

  /// No description provided for @kss5.
  ///
  /// In en, this message translates to:
  /// **'Neither alert nor sleepy'**
  String get kss5;

  /// No description provided for @kss6.
  ///
  /// In en, this message translates to:
  /// **'Some signs of sleepiness'**
  String get kss6;

  /// No description provided for @kss7.
  ///
  /// In en, this message translates to:
  /// **'Sleepy, but no effort to stay awake'**
  String get kss7;

  /// No description provided for @kss8.
  ///
  /// In en, this message translates to:
  /// **'Sleepy, some effort to stay awake'**
  String get kss8;

  /// No description provided for @kss9.
  ///
  /// In en, this message translates to:
  /// **'Very sleepy, great effort to stay awake'**
  String get kss9;

  /// No description provided for @notificationChannelName.
  ///
  /// In en, this message translates to:
  /// **'WakeMate reminders'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'WakeMate caffeine recommendation and reminder notifications'**
  String get notificationChannelDescription;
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
      <String>['en', 'id', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
