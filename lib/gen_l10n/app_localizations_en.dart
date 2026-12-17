// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get stickCatalog => 'Instant coffee sticks';

  @override
  String get cupCatalog => 'Café drinks';

  @override
  String get stickSearch => 'Search brand or flavor';

  @override
  String get stickNoMatch => 'No matching coffee sticks.';

  @override
  String get stickBasis =>
      'Each row is an alternative for the same target, not an extra serving. Check your package label.';

  @override
  String get stickActual => 'Sachets you actually drank';

  @override
  String get stickActualHint => 'For example: 0.5, 1 or 1.25';

  @override
  String get stickAmountError =>
      'Enter the amount you drank (up to 2 decimal places).';

  @override
  String stickSpecs(String grams, String count, String mg) {
    return '$grams g × $count · ~$mg mg/sachet';
  }

  @override
  String stickEquivalent(String amount) {
    return '≈ $amount sachets';
  }

  @override
  String studyStickSpecs(String grams, String mg, String year) {
    return '$grams g · ~$mg mg/sachet ($year study)';
  }

  @override
  String studyStickEquivalent(String amount) {
    return '≈ $amount sachets · estimate only';
  }

  @override
  String stickCount(String amount) {
    return '$amount sachets';
  }

  @override
  String get stickSavedPrecision =>
      'The log stores caffeine to the nearest mg.';

  @override
  String get studyFirstTestSaved =>
      'Your first alertness test is complete and saved. Thank you!';

  @override
  String get studyPvtWhen =>
      'The study suggests testing 30 to 60 minutes after waking, up to three times a day. Follow any different schedule your study team gives you.';

  @override
  String get studyPvtWhy =>
      'The test records your reaction time to help estimate alertness and inform personalized suggestions.';

  @override
  String get studyPrivacy => 'Privacy questions';

  @override
  String get studyWhoQ => 'Who can see my records?';

  @override
  String get studyWhoA =>
      'Your study consent form explains who can access study data. You can ask the team before answering.';

  @override
  String get studyWhyQ => 'Why keep records?';

  @override
  String get studyWhyA =>
      'Sleep, alertness goals and caffeine records inform the suggestions. The separate study questionnaires cover care work, symptoms and sleep.';

  @override
  String get studyWhatQ => 'What is recorded?';

  @override
  String get studyWhatA =>
      'The app records the profile, sleep, drinks and alertness goals you enter and the test results you submit. Separate study forms ask about night care, physical symptoms and mood.';

  @override
  String get studyMediaQ =>
      'Do I need to share my location, photos or recordings?';

  @override
  String get studyMediaA =>
      'Daily logs do not require your location, photos, audio or chat history. Hide personal details in any screenshot you choose to share.';

  @override
  String get studyStopQ => 'Can I skip or stop?';

  @override
  String get studyStopA =>
      'You can skip the questionnaires and still use the app. Contact the study team to withdraw from the study or ask about data already submitted.';

  @override
  String get studyContactQ => 'How do I contact the team?';

  @override
  String get studyContactA =>
      'Use Feedback on the home screen or write to the address below. Do not include passwords or identifiable patient information.';

  @override
  String get studyOK => 'Got it';

  @override
  String get studyTour => 'Home tour';

  @override
  String get studyTourCalendar =>
      'Tap a date to see that day’s sleep and caffeine records.';

  @override
  String get studyTourAdd =>
      'Use Add record to log sleep or a drink, or set a time when you want to be alert.';

  @override
  String get studyTourDose =>
      'Here you can see suggested caffeine amounts and times for the selected date.';

  @override
  String get studyTourMenu =>
      'Open the top-left menu to find the three-minute alertness test.';

  @override
  String get studyNext => 'Next';

  @override
  String get studyDone => 'Done';

  @override
  String get studySleepMissing => 'Last night’s sleep is not recorded';

  @override
  String get studySleepNow => 'Log now';

  @override
  String get studySleepLater => 'Remind me next time';

  @override
  String get studySleepPrompt =>
      'It takes about 30 seconds to enter when you went to bed and got up.';

  @override
  String get studySleepHint =>
      'Take about 30 seconds to enter your approximate bedtime and wake time. If you went to bed Nov 19 and woke Nov 20, enter both dates; Home counts the sleep on Nov 20. Use the daily form for awakenings and naps, including short dozes.';

  @override
  String get studyWakeHint =>
      'When do you want to be alert, for example to accompany someone to rehab? You can set a time for today or a future day.';

  @override
  String get studyDrinkHint =>
      'Log coffee, tea, milk tea or energy drinks, even later in the day. If the amount is unknown, estimate by type and portion and mark it as uncertain.';

  @override
  String get studyManual =>
      'For a custom drink, use the caffeine amount on the label. If no mg value is available, use a similar drink type for an estimate instead of guessing a number.';

  @override
  String get studyMgTitle => 'What does mg mean?';

  @override
  String get studyMgBody =>
      'Milligrams (mg) measure caffeine, not drink volume. Amounts vary by brand and size. Open the drink options to see approximate portions.';

  @override
  String get studyDoseNote =>
      'Suggestions are for reference, not a diagnosis or a record of intake. You may choose not to drink close to bedtime. Log the amount you actually drank.';

  @override
  String get studyBeforeForm =>
      'Let’s get to know you. The initial questionnaire takes about five minutes. There are no right or wrong answers; skipping it does not block the app.';

  @override
  String get studySections => 'What do the sections cover?';

  @override
  String get studySectionsBody =>
      'Profile and work: your shifts and night care.\nSleep: think about the period specified in the form.\nPhysical symptoms: what has been bothering you?\nMood: how have you been feeling? Answer based on your own experience.';

  @override
  String get studyFormReturn =>
      'Opening or leaving the form does not submit your answers.';

  @override
  String get studyCare =>
      'Night care: recall whether you got up to help, how often, and whether the person seemed more confused or harder to wake than usual. Record what you saw; this is not a diagnosis. If worried, contact family or a healthcare professional.';

  @override
  String get studyPvt =>
      'Sit somewhere quiet and hold the phone steady. Tap only when the cue appears; do not hold the screen in advance. Stop if you feel dizzy or uncomfortable. Follow the study schedule; you need not test every time you open the app.';

  @override
  String get studyPvtResult =>
      'Fewer milliseconds mean a faster response on this test. Compare with your own earlier results, not other people. This is not a diagnosis.';

  @override
  String get studyStreak =>
      'You logged seven days in a row. Thank you for keeping a record!';

  @override
  String get studyIssue =>
      'Include the date and time. Hide any personal information before attaching a screenshot.';

  @override
  String get studyFutureSleep =>
      'Log actual sleep after waking. Check the wake-up date and time.';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarMonth => 'Month';

  @override
  String get checklistComplete => 'All done';

  @override
  String stickUnitMg(Object mg) {
    return '~$mg mg/sachet';
  }

  @override
  String stickSingleMg(Object mg) {
    return '~$mg mg/stick';
  }

  @override
  String get guideWelcomeTitle => 'Want to stay alert and sleep well?';

  @override
  String get guideWelcomeBody =>
      'WakeMate uses your sleep and drink records to suggest when and how much caffeine to have. The suggestions are for reference.';

  @override
  String get guideDrinksTitle => 'More than just coffee';

  @override
  String get guideDrinksBody =>
      'Log coffee, tea, milk tea or energy drinks. Choose the drink and portion, then record when you had it.';

  @override
  String get guidePrivacyTitle => 'What are my records for?';

  @override
  String get guidePrivacyBody =>
      'The app uses your sleep and caffeine records for suggestions. The research questionnaires help the team understand caregiving and sleep.';

  @override
  String get guideStartTitle => 'Start with last night';

  @override
  String get guideStartBody =>
      'Check your profile on the home screen. Then log last night’s sleep and set the times you want to stay alert today.';

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideNext => 'Next';

  @override
  String get guideFinish => 'Start using WakeMate';

  @override
  String get languageSettingsTitle => 'Language Settings';

  @override
  String get selectYourLanguage => 'Select your preferred language';

  @override
  String get caffeineIntake => 'Caffeine Intake';

  @override
  String get sleepDuration => 'Sleep Duration';

  @override
  String get addRecord => 'Add Record';

  @override
  String get caffeineIntakeToday => 'Today\'s Caffeine Intake';

  @override
  String get sleepDurationToday => 'Today\'s Sleep Duration';

  @override
  String get unitMg => ' mg';

  @override
  String get unitHours => ' hours';

  @override
  String get wakeTime => 'Wake Time';

  @override
  String get sleepTime => 'Sleep Time';

  @override
  String get caffeineLog => 'Caffeine Log';

  @override
  String get inputHistory => 'Input History';

  @override
  String get calculateRecommendation => 'Calculate';

  @override
  String get recommendationHistory => 'History';

  @override
  String get recommendationHistoryNotice => 'For reference only.';

  @override
  String get dailyQuestionnaire => 'Daily Questionnaire';

  @override
  String get personalSettings => 'Personal Settings';

  @override
  String get alertnessTest => 'Alertness Test';

  @override
  String get briefAlertnessTest => 'Alertness Test (Short)';

  @override
  String get pvtbAlertnessTest => '3-Minute Alertness Test';

  @override
  String get pvtGuideContinue => 'Continue';

  @override
  String get pvtGuideDetails => 'Test details and timing';

  @override
  String get pvtGuideTap => 'Tap as soon as you see green!';

  @override
  String get pvtGuideWait =>
      'The button turns green after a random wait of 1 to 4 seconds. Tap it once right away. Don’t tap early or hold it down.';

  @override
  String get pvtGuideReady => 'Ready to start?';

  @override
  String get pvtGuideSit => 'Sit somewhere you won’t be interrupted.';

  @override
  String get pvtGuideFocus => 'Hold your phone steady and focus on the button.';

  @override
  String get pvtGuideStop => 'Stop the test if you feel dizzy or unwell.';

  @override
  String get pvtGuideReview => 'Review instructions';

  @override
  String get pvtGuideInterrupted =>
      'Test interrupted. No result was saved. Please start again.';

  @override
  String get logout => 'Log Out';

  @override
  String get userFallback => 'User';

  @override
  String get addData => 'Add Data';

  @override
  String get targetWakePeriod => 'Target Wake Period';

  @override
  String get actualSleepPeriod => 'Actual Sleep Period';

  @override
  String get addCaffeineRecord => 'Add Caffeine Record';

  @override
  String get dailyQuestionnaireReminder => 'Daily Questionnaire Reminder';

  @override
  String get dailyQuestionnaireMessage =>
      'Please fill in today\'s daily questionnaire. If you have completed it or want to do it later, you can skip it for now.';

  @override
  String get remindLater => 'Remind Later';

  @override
  String get skipToday => 'Skip Today';

  @override
  String get questionnaireLoading =>
      'Questionnaire links are loading. Please try again later.';

  @override
  String get questionnaireNotConfigured =>
      'Questionnaire link is not configured yet.';

  @override
  String get openFailed => 'Unable to open the link.';

  @override
  String get allInputHistory => 'All Input History';

  @override
  String get allInputHistorySubtitle =>
      'Showing all active records. You can edit or delete old entries here.';

  @override
  String get historyLoading => 'Loading input history...';

  @override
  String get noInputRecords => 'No input records found.';

  @override
  String get noSleepRecords => 'No sleep records';

  @override
  String get noWakeRecords => 'No target wake periods';

  @override
  String get noCaffeineRecords => 'No caffeine records';

  @override
  String get startTime => 'Start Time';

  @override
  String get endTime => 'End Time';

  @override
  String get drinkingTime => 'Drinking Time';

  @override
  String get drinkName => 'Drink Name';

  @override
  String get caffeineAmountMg => 'Caffeine Amount (mg)';

  @override
  String get duration => 'Duration';

  @override
  String get hours => 'hours';

  @override
  String get minutes => 'minutes';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get deleteConfirmMessage =>
      'Delete this record? The backend will recalculate after deletion.';

  @override
  String get chooseDateTime => 'Choose date and time';

  @override
  String get dateTimeHelper => 'You can type manually, e.g. 2026-06-23 19:30';

  @override
  String get invalidDateTimeFormat => 'Please use yyyy-MM-dd HH:mm format.';

  @override
  String get endAfterStart => 'End time must be later than start time.';

  @override
  String get updated => 'Updated.';

  @override
  String get deleted => 'Deleted.';

  @override
  String get updateFailed =>
      'Could not confirm the update. Please try again later.';

  @override
  String get deleteFailed =>
      'Could not confirm deletion. Please try again later.';

  @override
  String get drinkNameRequired => 'Enter the name of the drink.';

  @override
  String get networkError => 'Network error';

  @override
  String get wakePageTitle => 'Set Target Wake Period';

  @override
  String get wakeInstruction =>
      'Enter the time period when you need to stay awake or focused. Future periods can be used for recommendation testing.';

  @override
  String get wakeSlot => 'Wake Period';

  @override
  String get addWakeSlot => 'Add Period';

  @override
  String get saveWakeSlots => 'Save Target Wake Period';

  @override
  String get wakeSaveSuccess => 'Target wake period saved.';

  @override
  String get wakeSavePartial => 'Some target wake periods were not saved.';

  @override
  String get wakeSaveFailed => 'Failed to save target wake period.';

  @override
  String get deleteOldRecordsWarning =>
      'Old records could not be cleared, but the new record was still submitted. Please remove duplicates from input history if needed.';

  @override
  String get sleepPageTitle => 'Add Actual Sleep Period';

  @override
  String get sleepInstruction =>
      'Enter when you actually fell asleep and when you finally woke up.';

  @override
  String get sleepStart => 'Sleep Start';

  @override
  String get sleepEnd => 'Sleep End';

  @override
  String get saveSleep => 'Save Sleep Period';

  @override
  String get sleepTooLong => 'Sleep period cannot exceed 48 hours.';

  @override
  String get sleepSaveSuccess => 'Sleep period saved.';

  @override
  String get sleepSaveFailed => 'Failed to save sleep period.';

  @override
  String get recommendationTitle => 'Caffeine Recommendation';

  @override
  String get calculatingRecommendation =>
      'Calculating caffeine recommendation...';

  @override
  String get recommendationNote =>
      'This may take a moment if the server is waking up.';

  @override
  String get recommendationFetched => 'Recommendation updated.';

  @override
  String get recommendationFailed => 'Recommendation failed';

  @override
  String get noRecommendationTitle => 'No recommendation yet';

  @override
  String get noRecommendationBody =>
      'Make sure future target wake period and actual sleep period have been saved. If alertness is predicted to be acceptable, the model may return no caffeine recommendation.';

  @override
  String get retry => 'Retry';

  @override
  String get back => 'Back';

  @override
  String get recommendationItem => 'Caffeine Recommendation';

  @override
  String get recommendedTiming => 'Recommended Time';

  @override
  String get recommendedAmount => 'Recommended Amount';

  @override
  String get calculateAgain => 'Recalculate';

  @override
  String get noRecommendationsForDate => 'No recommendation for this date.';

  @override
  String get productCatalog => 'Product Catalog';

  @override
  String get manualEstimate => 'Manual Estimate';

  @override
  String get chooseStore => 'Choose Store';

  @override
  String get chooseProduct => 'Choose Product';

  @override
  String get source => 'Source';

  @override
  String get estimateCaffeine => 'Estimated Caffeine';

  @override
  String get chooseDrinkType => 'Choose Drink Type';

  @override
  String get chooseAmount => 'Choose Amount';

  @override
  String get strength => 'Strength';

  @override
  String get light => 'Light';

  @override
  String get normal => 'Normal';

  @override
  String get strong => 'Strong';

  @override
  String get uncertainAmount => 'The amount is uncertain';

  @override
  String get uncertainAmountHelp =>
      'Mark this when the serving size or concentration is only approximate.';

  @override
  String get otherDrink => 'Other Drink';

  @override
  String get manualInput => 'Manual Input';

  @override
  String get saveCaffeine => 'Save Caffeine Record';

  @override
  String get caffeineSaveSuccess => 'Caffeine record saved.';

  @override
  String get caffeineSaveFailed =>
      'Could not save your caffeine record. Please try again later.';

  @override
  String get studyFutureIntake =>
      'Log your drink after you have it. Check the date and time.';

  @override
  String get enterDrinkingTime => 'Please enter drinking time.';

  @override
  String get enterPositiveCaffeine =>
      'Please enter a caffeine amount greater than 0.';

  @override
  String get caffeineIntro =>
      'Choose a product near NTU Hospital or estimate caffeine manually. Product details are shown in the selected app language when available.';

  @override
  String get loginWelcome => 'Welcome Back';

  @override
  String get loginTitle => 'Sign In';

  @override
  String get loginSubtitle => 'Enter your Email and password';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Sign In';

  @override
  String get loginMissingCredentials => 'Please enter Email and password.';

  @override
  String get loginSuccessPrefix => 'Login successful';

  @override
  String get loginMissingUserId =>
      'Login succeeded, but user ID was not returned.';

  @override
  String get loginInvalidCredentials =>
      'Login failed: Email or password is incorrect.';

  @override
  String get loginFailedPrefix => 'Login failed';

  @override
  String get serverUnknownError => 'Unknown server error.';

  @override
  String get serverInvalidResponse =>
      'The server returned an invalid response.';

  @override
  String get serverConnectionError => 'Unable to connect to the server.';

  @override
  String get noAccountPrompt => 'No account yet?';

  @override
  String get registerLink => 'Register here';

  @override
  String get registerPageTitle => 'Create Account';

  @override
  String get registerTitle => 'Create a New Account';

  @override
  String get nameLabel => 'Name';

  @override
  String get registerButton => 'Register';

  @override
  String get registerMissingFields => 'Please fill in all fields.';

  @override
  String get invalidEmailFormat => 'Invalid Email format.';

  @override
  String get registerSuccessLogin => 'Registration successful. Please sign in.';

  @override
  String get registerEmailAlreadyRegistered =>
      'Registration failed: this Email is already registered.';

  @override
  String get registerFailedPrefix => 'Registration failed';

  @override
  String get bodySettingsTitle => 'Body Information';

  @override
  String get genderLabel => 'Gender';

  @override
  String get maleLabel => 'Male';

  @override
  String get femaleLabel => 'Female';

  @override
  String get ageLabel => 'Age';

  @override
  String get ageHint => 'Enter your age';

  @override
  String get ageRequired => 'Age is required.';

  @override
  String get invalidAge => 'Please enter a valid age.';

  @override
  String get heightLabel => 'Height (cm)';

  @override
  String get heightHint => 'Enter your height';

  @override
  String get heightRequired => 'Height is required.';

  @override
  String get invalidHeight => 'Please enter a valid height.';

  @override
  String get weightLabel => 'Weight (kg)';

  @override
  String get weightHint => 'Enter your weight';

  @override
  String get weightRequired => 'Weight is required.';

  @override
  String get invalidWeight => 'Please enter a valid weight.';

  @override
  String get bmiHint => 'BMI will be calculated automatically.';

  @override
  String get saving => 'Saving...';

  @override
  String get saveSettings => 'Save Settings';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get settingsSaveFailed => 'Failed to save settings';

  @override
  String get settingsLoadFailed => 'Failed to load data';

  @override
  String get settingsLoadError => 'Data loading error';

  @override
  String get settingsServerUnavailable =>
      'The server is currently unavailable. Please try again later or contact the administrator.';

  @override
  String get settingsRequestTimeout =>
      'The server response timed out. Please check your network and try again.';

  @override
  String get completeRequiredFieldsAndGender =>
      'Please fill in all required fields and select gender.';

  @override
  String get welcomeTitle => 'Welcome to WakeMate';

  @override
  String get welcomeBody =>
      'WakeMate helps you record daily caffeine intake, sleep, and alertness, and uses personalized analysis to help you understand how caffeine may affect your daily routine and mental state.';

  @override
  String get welcomeFirstSteps =>
      'For first-time use, please complete your basic profile first. After that, you can start recording daily caffeine intake and alertness tests.';

  @override
  String get baselineQuestionnaireTitle => 'Baseline Research Questionnaire';

  @override
  String get baselineQuestionnaireBody =>
      'This questionnaire only needs to be completed once at the beginning of the study. If you have already completed it or cannot fill it in now, you may skip it and enter WakeMate.';

  @override
  String get questionnaireReturnInstruction =>
      'Fill out and submit the form here. Then tap Back.';

  @override
  String get leaveQuestionnaire => 'Leave the questionnaire?';

  @override
  String get unsentQuestionnaire =>
      'If you haven’t submitted your answers, leaving may discard them.';

  @override
  String get formExternalBlocked => 'Only this questionnaire opens here.';

  @override
  String get baselineQuestionnaireNotConfigured =>
      'Baseline questionnaire links are not configured yet. You may skip and enter the app for now, or update the links later.';

  @override
  String get skipEnterApp => 'Skip and Enter App';

  @override
  String get linkNotConfiguredSuffix => 'link is not configured yet.';

  @override
  String get unableToOpenPrefix => 'Unable to open';

  @override
  String get chineseBaselineQuestionnaire => 'Chinese Baseline Questionnaire';

  @override
  String get indonesianBaselineQuestionnaire =>
      'Indonesian Baseline Questionnaire';

  @override
  String get chineseDailyQuestionnaire => 'Chinese Daily Questionnaire';

  @override
  String get indonesianDailyQuestionnaire => 'Indonesian Daily Questionnaire';

  @override
  String get notificationCenterTitle => 'Notifications';

  @override
  String get alertnessIntroTitle => 'Alertness Test';

  @override
  String get alertnessIntroBody =>
      'You will complete 6 alertness test trials.\n\nDuring the test, the color on the screen will change at random times. When you see the prompt, press the button as quickly as possible.\n\nThe system records your reaction time to estimate your current alertness.\n\nWhen you are ready, tap Start Test.';

  @override
  String get pvtbAlertnessIntroTitle => '3-Minute Alertness Test (PVT-B)';

  @override
  String get pvtbAlertnessIntroBody =>
      'You will complete a 3-minute alertness test.\n\nDuring the test, stimuli appear after random intervals of 1 to 4 seconds. When the prompt appears, press the button as quickly as possible.\n\nThe system records average reaction time, responses over 500 ms, and early presses for later comparison with the short test and published results.\n\nWhen you are ready, tap Start Test.';

  @override
  String get alertnessTapToStart => 'Tap Start';

  @override
  String get alertnessWait => 'Please wait...';

  @override
  String get alertnessTapNow => 'Tap now!';

  @override
  String get alertnessTooEarly => 'Too early. Try again.';

  @override
  String get alertnessNoResponse => 'No response within the time limit.';

  @override
  String get alertnessTrialPrefix => 'Trial';

  @override
  String get alertnessTrialSuffix => '';

  @override
  String get millisecondsUnit => 'ms';

  @override
  String get alertnessTimeRemaining => 'Time Remaining';

  @override
  String get alertnessCompletedTrials => 'Completed Trials';

  @override
  String get alertnessLapses => 'Responses over 500 ms';

  @override
  String get alertnessFalseStarts => 'Early Presses';

  @override
  String get alertnessResultTitle => 'Test Result';

  @override
  String get alertnessEachReactionTime => 'Reaction time for each trial:';

  @override
  String get alertnessAverageReactionTime => 'Average reaction time';

  @override
  String get alertnessChooseKss => 'Select your current alertness level (KSS):';

  @override
  String get alertnessChooseKssHint => 'Select KSS score';

  @override
  String get alertnessRetest => 'Test Again';

  @override
  String get alertnessDoneClose => 'Done and Close';

  @override
  String get alertnessDataSent => 'Data submitted successfully.';

  @override
  String get alertnessSubmitFailedStatus => 'Submit failed. Status code:';

  @override
  String get alertnessNetworkSubmitFailed =>
      'Network error. Unable to submit data.';

  @override
  String get tapHere => 'Tap Here';

  @override
  String get startTest => 'Start Test';

  @override
  String get kss1 => 'Extremely alert';

  @override
  String get kss2 => 'Very alert';

  @override
  String get kss3 => 'Alert';

  @override
  String get kss4 => 'Rather alert';

  @override
  String get kss5 => 'Neither alert nor sleepy';

  @override
  String get kss6 => 'Some signs of sleepiness';

  @override
  String get kss7 => 'Sleepy, but no effort to stay awake';

  @override
  String get kss8 => 'Sleepy, some effort to stay awake';

  @override
  String get kss9 => 'Very sleepy, great effort to stay awake';

  @override
  String get notificationChannelName => 'WakeMate reminders';

  @override
  String get notificationChannelDescription =>
      'WakeMate caffeine recommendation and reminder notifications';
}
