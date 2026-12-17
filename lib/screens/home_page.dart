import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, appFlavor;
import 'package:intl/intl.dart';
import 'package:my_app/api/home_data.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/config/app_brand.dart';
import 'package:my_app/config/questionnaire_links.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:my_app/services/notification_service.dart';
import 'package:my_app/services/recommendation_invalidation.dart';
import 'package:my_app/utils/feedback_text.dart';
import 'package:my_app/utils/line_bind_flow.dart';
import 'package:my_app/utils/line_bind_navigation.dart';
import 'package:my_app/utils/recommendation_deduplication.dart';
import 'package:my_app/utils/review_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'questionnaire_page.dart';

import 'CaffeineLogPage.dart';
import 'CaffeineHistory.dart';
import 'SleepTimeLogPage.dart';
import 'UserInputHistoryPage.dart';
import 'WakeTimeLogPage.dart';
import 'alertness_test.dart';
import 'custom_drawer.dart';
import 'drink_match_page.dart';
import 'personalSettingsPage.dart';
import 'feedback_page.dart';
import 'notification_center_page.dart';
import 'package:my_app/config/first_login_guide.dart';
import 'package:my_app/widgets/app_page_route.dart';
import 'package:my_app/widgets/record_styles.dart';

class HomePage extends StatefulWidget {
  final String userId, userName, email;
  final HomeRepository? repository;
  final bool showQuestionnaireReminder;
  final bool? showStudyPrompts;
  const HomePage({
    super.key,
    required this.userId,
    this.userName = '',
    this.email = '',
    this.repository,
    this.showQuestionnaireReminder = true,
    this.showStudyPrompts,
  });
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late DateTime _selectedDate, _focusedDate;
  late final HomeRepository _repository;
  HomeSnapshot? _snapshot;
  bool _loading = true, _showGuide = false;
  bool _recordsSaved = false;
  String? _error, _reminderSignature;
  String? _lastLanguage;
  int? _tourStep;
  bool _quickTour = false;
  late CalendarFormat _format;
  final _resultKey = GlobalKey();
  double _resultHeight = 0;
  bool _calculating = false;
  bool _choosingRecord = false;
  bool _guideLoaded = false, _openingPrompt = false, _dailyChecked = false;
  bool _homeWasBackgrounded = false;
  bool _suspendReads = false;
  String? _sleepPromptDay;
  final _tourNoteKey = GlobalKey();
  bool get _studyPrompts =>
      _pvtb && (widget.showStudyPrompts ?? widget.showQuestionnaireReminder);
  int _requestEpoch = 0;
  static const _network = MethodChannel('wakemate/network');
  Timer? _readRetry;
  int _retrySeconds = 30;
  int _alarmRetries = 0;
  Set<int> _confirmedAlarms = const {};
  final Color _primaryColor = const Color(0xFF24534E);
  final Color _accentColor = const Color(0xFF197F72);
  QuestionnaireLinkSet _questionnaireLinks = QuestionnaireLinks.fallback;
  bool _isLoadingQuestionnaireLinks = true,
      _showDailyQuestionnaireBadge = false;
  String get _language => Localizations.localeOf(context).languageCode;
  String text(String key) => reviewText(key, _language);
  bool get _pvtb =>
      const String.fromEnvironment('WAKEMATE_ALERTNESS_MODE') == 'pvtb' ||
      appFlavor == 'pvtb';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_pvtb) {
      _network.setMethodCallHandler((call) async {
        if (call.method == 'online' && _readRetry?.isActive == true) {
          _retryRead(_requestEpoch);
        }
      });
    }
    _selectedDate = taipeiDateOnly(taipeiNow());
    _focusedDate = _selectedDate;
    _format = _pvtb ? CalendarFormat.week : CalendarFormat.month;
    _repository = widget.repository ?? HomeRepository();
    _refreshData();
    _loadGuide();
    _openLineBindResult();
    if (widget.showQuestionnaireReminder) {
      _loadQuestionnaireLinks();
    } else {
      _isLoadingQuestionnaireLinks = false;
    }
  }

  void _openLineBindResult() {
    if (!kIsWeb) return;
    final result = lineBindResult(Uri.base);
    if (result == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      clearLineBindQuery();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => NotificationCenterPage(lineBindResult: result),
        ),
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = _language;
    final previous = _lastLanguage;
    _lastLanguage = language;
    if (previous != null && previous != language) {
      _reminderSignature = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refreshData();
      });
    }
  }

  @override
  void dispose() {
    _readRetry?.cancel();
    if (_pvtb) _network.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    if (widget.repository == null) _repository.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _suspendReads = state != AppLifecycleState.resumed;
    if (state == AppLifecycleState.paused &&
        !_openingPrompt &&
        ModalRoute.of(context)?.isCurrent == true) {
      _homeWasBackgrounded = true;
    }
    if (state == AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true) {
      _reminderSignature = null;
      if (_homeWasBackgrounded) {
        _sleepPromptDay = null;
        _homeWasBackgrounded = false;
      }
      _refreshData();
      if (widget.showQuestionnaireReminder) _refreshDailyQuestionnaireBadge();
    }
  }

  Future<void> _loadGuide() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _showGuide = prefs.getBool('home_guide_seen_${widget.userId}') != true;
        if (_studyPrompts &&
            !(prefs.getStringList(homeTourAccountsKey) ?? []).contains(
              widget.userId,
            )) {
          _quickTour = true;
          _tourStep = 1;
        }
      });
    } catch (error) {
      debugPrint('Optional welcome-guide cache unavailable: $error');
    } finally {
      if (mounted) {
        _guideLoaded = true;
        _revealTourStep();
        _queuePrompts();
      }
    }
  }

  void _revealTourStep() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tourStep == null || _quickTour) return;
      final anchor = _tourNoteKey.currentContext;
      if (anchor != null)
        Scrollable.ensureVisible(
          anchor,
          alignment: 0,
          duration:
              MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
        );
    });
  }

  Future<void> _finishTour() async {
    setState(() {
      _quickTour = false;
      _tourStep = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final seen = prefs.getStringList(homeTourAccountsKey) ?? [];
      if (!seen.contains(widget.userId))
        await prefs.setStringList(homeTourAccountsKey, [
          ...seen,
          widget.userId,
        ]);
    } catch (_) {
      // Losing this optional preference must not prevent use of Home.
    }
    if (mounted) _queuePrompts();
  }

  Widget _tourNote(int step) {
    final l = AppLocalizations.of(context)!;
    if (_quickTour) {
      return Container(
        key: const ValueKey('quick-add-guide'),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F4F0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(child: Text(l.studyTourAdd)),
            TextButton(onPressed: _finishTour, child: Text(l.guideSkip)),
          ],
        ),
      );
    }
    return Container(
      key: _tourNoteKey,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F4F0),
        border: Border.all(color: _accentColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                step == 3 ? Icons.north_west : Icons.south,
                color: _primaryColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    '${l.studyTour}  ${step + 1}/4',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              [
                l.studyTourCalendar,
                l.studyTourAdd,
                l.studyTourDose,
                l.studyTourMenu,
              ][step],
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              TextButton(onPressed: _finishTour, child: Text(l.guideSkip)),
              FilledButton(
                onPressed: () {
                  if (step == 3) {
                    _finishTour();
                    return;
                  }
                  setState(() => _tourStep = step + 1);
                  _revealTourStep();
                },
                child: Text(step == 3 ? l.studyDone : l.studyNext),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _queuePrompts() {
    if (!mounted || !_studyPrompts) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tryPrompts();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _tryPrompts() async {
    if (!_guideLoaded ||
        _tourStep != null ||
        _openingPrompt ||
        _loading ||
        _snapshot == null ||
        _error == 'refreshFailed' ||
        ModalRoute.of(context)?.isCurrent != true)
      return;
    _openingPrompt = true;
    try {
      final today = taipeiDateOnly(taipeiNow());
      final key = dayKey(today);
      if (_sleepPromptDay != key && !_snapshot!.summary(today).hasSleepRecord) {
        _sleepPromptDay = key;
        final l = AppLocalizations.of(context)!;
        final record = await showDialog<bool>(
          context: context,
          builder:
              (ctx) => AlertDialog(
                title: Text(l.studySleepMissing),
                content: Text(l.studySleepPrompt),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(l.studySleepLater),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(l.studySleepNow),
                  ),
                ],
              ),
        );
        if (record == true && mounted) await _openPage(_sleepPage(today));
        // Leave the daily questionnaire available in the menu instead of stacking reminders.
        _dailyChecked = true;
      } else if (widget.showQuestionnaireReminder &&
          !_isLoadingQuestionnaireLinks &&
          !_dailyChecked) {
        _dailyChecked = true;
        await _maybeShowDailyQuestionnaireReminder();
      }
    } finally {
      _openingPrompt = false;
    }
  }

  Future<void> _hideGuide() async {
    setState(() => _showGuide = false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('home_guide_seen_${widget.userId}', true);
    } catch (error) {
      debugPrint('Optional welcome-guide cache could not be saved: $error');
    }
  }

  // Android notifies us when the network is validated. The timer also covers
  // a server outage or a missed network event. Never replay writes here.
  void _scheduleRead(int epoch) {
    if (!mounted ||
        epoch != _requestEpoch ||
        AuthService.instance.userId != widget.userId) {
      return;
    }
    _readRetry?.cancel();
    _readRetry = Timer(
      Duration(seconds: _retrySeconds),
      () => _retryRead(epoch),
    );
    if (_retrySeconds < 120) _retrySeconds *= 2;
  }

  void _retryRead(int epoch) {
    if (!mounted ||
        epoch != _requestEpoch ||
        AuthService.instance.userId != widget.userId) {
      return;
    }
    if (_suspendReads || ModalRoute.of(context)?.isCurrent != true) {
      _scheduleRead(epoch);
      return;
    }
    unawaited(_refreshData(retry: true));
  }

  Future<void> _refreshData({
    bool recalculate = false,
    bool recordsSaved = false,
    bool retry = false,
  }) async {
    if (!mounted) return;
    _readRetry?.cancel();
    _readRetry = null;
    if (!retry) {
      _retrySeconds = 30;
      _alarmRetries = 0;
      _confirmedAlarms = const {};
    }
    if (recalculate) _reminderSignature = null;
    final epoch = ++_requestEpoch;

    // Keep the previous footprint, never the previous dose, while reloading.
    final result = _resultKey.currentContext?.findRenderObject();
    setState(() {
      if (!_loading && result is RenderBox && result.hasSize) {
        _resultHeight = result.size.height;
      }
      _calculating = recalculate;
      _loading = true;
      _error = null;
      _recordsSaved = recordsSaved;
    });
    try {
      if (recordsSaved) {
        await invalidateFutureRecommendations(userId: widget.userId);
      }
      final snapshot = await _repository.load(
        widget.userId,
        recalculate: recalculate,
      );
      if (!mounted || epoch != _requestEpoch) return;
      final preserveSchedule =
          !recordsSaved &&
          snapshot.recommendationReadUnavailable &&
          snapshot.hasWake &&
          snapshot.hasSleep &&
          (_snapshot == null ||
              _snapshot!.inputFingerprint == snapshot.inputFingerprint);
      setState(() {
        _snapshot = snapshot;
        _loading = false;
        _error = snapshot.calculationFailed ? 'calculationFailed' : null;
      });
      if (snapshot.recommendationReadUnavailable) _scheduleRead(epoch);
      // A failed read is not a confirmed empty plan. Never display an
      // unconfirmed dose, but don't erase unchanged alarms and cached history.
      if (preserveSchedule) {
        _reminderSignature = null;
        return;
      }
      final signature = jsonEncode(
        snapshot.recommendations
            .map(
              (row) => [
                row['recommended_caffeine_intake_timing'],
                row['recommended_caffeine_amount'],
                row['source_data_latest_at'],
              ],
            )
            .toList(),
      );
      _queuePrompts();
      if (_reminderSignature != signature) {
        unawaited(
          _syncRecommendations(
            snapshot,
            announce: recalculate && !snapshot.calculationFailed,
            epoch: epoch,
            signature: signature,
          ),
        );
      }
    } catch (_) {
      if (mounted && epoch == _requestEpoch) {
        setState(() {
          _loading = false;
          _error = 'refreshFailed';
        });
        if (_pvtb) _scheduleRead(epoch);
      }
    }
  }

  Future<void> _syncRecommendations(
    HomeSnapshot snapshot, {
    required bool announce,
    required int epoch,
    required String signature,
  }) async {
    if (!mounted || AuthService.instance.userId != widget.userId) return;
    try {
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'caffeine_recommendations_${widget.userId}';
        List<Map<String, dynamic>> previous;
        try {
          previous = recommendationMapsFrom(
            jsonDecode(prefs.getString(key) ?? '[]'),
          );
        } catch (_) {
          previous = [];
        }
        final now = taipeiNow();
        final history = previous.where(
          (row) => recommendationTiming(row)?.isBefore(now) == true,
        );
        if (!mounted ||
            epoch != _requestEpoch ||
            AuthService.instance.userId != widget.userId)
          return;
        await prefs.setString(
          key,
          jsonEncode(
            dedupeRecommendations([...history, ...snapshot.recommendations]),
          ),
        );
      } catch (error) {
        debugPrint(
          'Confirmed home recommendation cache could not be saved: $error',
        );
      }
      if (!mounted ||
          epoch != _requestEpoch ||
          AuthService.instance.userId != widget.userId)
        return;
      final result = await NotificationService.instance.syncCaffeineReminders(
        recommendations: snapshot.recommendations,
        languageCode: _language,
        userId: widget.userId,
        confirmedIds: _confirmedAlarms,
      );
      if (!mounted ||
          epoch != _requestEpoch ||
          AuthService.instance.userId != widget.userId)
        return;
      if (_pvtb && result.failed) {
        _reminderSignature = null;
        _confirmedAlarms = result.scheduledIds;
        // Re-read, never recalculate or schedule from an outdated snapshot.
        if (_alarmRetries < 3) {
          _alarmRetries++;
          _scheduleRead(epoch);
        }
      } else {
        _reminderSignature = signature;
        _confirmedAlarms = const {};
      }
      if (announce &&
          mounted &&
          epoch == _requestEpoch &&
          AuthService.instance.userId == widget.userId)
        await NotificationService.instance.showCalculationComplete(
          recommendationCount: snapshot.recommendations.length,
          scheduledCount: result.scheduledIds.length,
          languageCode: _language,
        );
    } catch (_) {
      if (epoch == _requestEpoch) _reminderSignature = null;
      // Recommendation data remains usable when a phone notification permission is unavailable.
    }
  }

  Future<void> _loadQuestionnaireLinks() async {
    final links = await QuestionnaireLinks.fetch();

    if (!mounted) return;
    setState(() {
      _questionnaireLinks = links;
      _isLoadingQuestionnaireLinks = false;
    });
    await _refreshDailyQuestionnaireBadge();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        if (_studyPrompts) {
          _queuePrompts();
        } else {
          _maybeShowDailyQuestionnaireReminder();
        }
      }
    });
  }

  String get _dailyQuestionnaireReminderKey =>
      'daily_questionnaire_reminder_${widget.userId}';

  Future<void> _maybeShowDailyQuestionnaireReminder() async {
    if (!_questionnaireLinks.hasDailyLink) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = taipeiTodayKey();
      if (prefs.getString(_dailyQuestionnaireReminderKey) == today) return;

      if (mounted) {
        if (ModalRoute.of(context)?.isCurrent == true)
          await _showDailyQuestionnaireDialog(markAsSeenOnClose: true);
      }
    } catch (error) {
      debugPrint('Optional questionnaire reminder cache unavailable: $error');
    }
  }

  Future<void> _refreshDailyQuestionnaireBadge() async {
    if (!_questionnaireLinks.hasDailyLink) {
      if (mounted) setState(() => _showDailyQuestionnaireBadge = false);
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final today = taipeiTodayKey();
      final shouldShow =
          prefs.getString(_dailyQuestionnaireReminderKey) != today;

      if (mounted) setState(() => _showDailyQuestionnaireBadge = shouldShow);
    } catch (error) {
      debugPrint('Optional questionnaire badge cache unavailable: $error');
    }
  }

  Future<void> _markDailyQuestionnaireReminderSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_dailyQuestionnaireReminderKey, taipeiTodayKey());
    } catch (error) {
      debugPrint(
        'Optional questionnaire badge cache could not be saved: $error',
      );
    }
    if (mounted) setState(() => _showDailyQuestionnaireBadge = false);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _questionnaireLabel(QuestionnaireLinkEntry entry) {
    final l10n = AppLocalizations.of(context)!;
    switch (entry.kind) {
      case QuestionnaireLinkKind.chineseBaseline:
        return l10n.chineseBaselineQuestionnaire;
      case QuestionnaireLinkKind.indonesianBaseline:
        return l10n.indonesianBaselineQuestionnaire;
      case QuestionnaireLinkKind.chineseDaily:
        return l10n.chineseDailyQuestionnaire;
      case QuestionnaireLinkKind.indonesianDaily:
        return l10n.indonesianDailyQuestionnaire;
    }
  }

  Future<void> _openQuestionnaire(QuestionnaireLinkEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final label = _questionnaireLabel(entry);
    if (questionnaireUri(entry.url) == null) {
      _showMessage('$label: ${l10n.questionnaireNotConfigured}');
      return;
    }

    await QuestionnairePage.open(context, entry.url, label);
  }

  Future<void> _showDailyQuestionnaireDialog({
    bool markAsSeenOnClose = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoadingQuestionnaireLinks) {
      _showMessage(l10n.questionnaireLoading);
      return;
    }

    final entries = _questionnaireLinks.dailyEntries
        .where((entry) => entry.hasUrl)
        .toList(growable: false);

    if (entries.isEmpty) {
      _showMessage(l10n.questionnaireNotConfigured);
      return;
    }

    final shouldMarkSeen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.dailyQuestionnaireReminder),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.dailyQuestionnaireMessage),
                if (_pvtb) ...[const SizedBox(height: 8), Text(l10n.studyCare)],
                const SizedBox(height: 8),
                Text(
                  l10n.questionnaireReturnInstruction,
                  style: TextStyle(
                    color: _primaryColor.withValues(alpha: 0.72),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                for (final entry in entries) ...[
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(true);
                      _openQuestionnaire(entry);
                    },
                    icon: const Icon(Icons.assignment_outlined),
                    label: Text(_questionnaireLabel(entry)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.remindLater),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.skipToday),
            ),
          ],
        );
      },
    );

    if (markAsSeenOnClose && shouldMarkSeen == true) {
      await _markDailyQuestionnaireReminderSeen();
    }
  }

  Future<void> _openPage(Widget page) async {
    var savedInPage = false;
    var needsRecheck = false;
    if (page is UserInputHistoryPage) {
      page = UserInputHistoryPage(
        userId: page.userId,
        selectedDate: page.selectedDate,
        client: page.client,
        onDataChanged: () => savedInPage = true,
        onWriteUnconfirmed: () => needsRecheck = true,
      );
    } else if (page is SettingsPage) {
      page = SettingsPage(
        userId: page.userId,
        client: page.client,
        onDataChanged: () => savedInPage = true,
      );
    }
    // Saving wake goals replaces the whole day. Never open a stale draft.
    if (page is TargetWakeTimePage) {
      if (_loading || _snapshot == null || _error == 'refreshFailed') {
        _showMessage(text(_loading ? 'updating' : 'refreshFailed'));
        return;
      }
      page = _wakePage();
    }
    final changed = await Navigator.of(
      context,
    ).push(appPageRoute<dynamic>(context, page));
    if (mounted) {
      final saved = changed == true || savedInPage;
      if (!saved &&
          !needsRecheck &&
          (page is UserInputHistoryPage || page is SettingsPage)) {
        return;
      }
      final intake = page is CaffeineLogPage || page is DrinkMatchPage;
      // A child can retire or replace alarms even when it returns without a save.
      if (needsRecheck || intake || page is CaffeineHistoryPage) {
        _reminderSignature = null;
      }
      await _refreshData(recordsSaved: saved, recalculate: saved);
    }
  }

  // Future goals can use today's sleep, without asking for future actual sleep.
  DateTime get _sleepDay {
    final today = taipeiDateOnly(taipeiNow());
    return _selectedDate.isAfter(today) ? today : _selectedDate;
  }

  bool get _hasSleep => _snapshot?.summary(_sleepDay).hasSleepRecord == true;
  bool get _hasWake => _snapshot?.hasWakeOn(_selectedDate) == true;

  ActualSleepTimePage _sleepPage(DateTime day) => ActualSleepTimePage(
    userId: widget.userId,
    selectedDate: day,
    originalIds: _snapshot?.sleepIdsOn,
  );

  TargetWakeTimePage _wakePage() => TargetWakeTimePage(
    originalIds: _snapshot?.wakeIdsOn,
    userId: widget.userId,
    selectedDate: _selectedDate,
    initialPeriods: _snapshot?.wakePeriodsStartingOn(_selectedDate) ?? const [],
  );

  Future<void> _showAddOptions() async {
    if (_choosingRecord) return;
    _choosingRecord = true;
    try {
      final day = taipeiDateOnly(_selectedDate);
      final l10n = AppLocalizations.of(context)!;
      ModalRoute<dynamic>? closingSheet;
      final page = await showModalBottomSheet<Widget>(
        context: context,
        sheetAnimationStyle:
            MediaQuery.disableAnimationsOf(context)
                ? AnimationStyle.noAnimation
                : null,
        useSafeArea: true,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
        ),
        builder:
            (sheetContext) => SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        DateFormat('yyyy/MM/dd').format(day),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      for (final entry in <(String, IconData, Widget)>[
                        (
                          l10n.actualSleepPeriod,
                          Icons.bed_outlined,
                          _sleepPage(day),
                        ),
                        (
                          l10n.targetWakePeriod,
                          Icons.wb_sunny_outlined,
                          _wakePage(),
                        ),
                        (
                          l10n.addCaffeineRecord,
                          Icons.local_cafe_outlined,
                          CaffeineLogPage(
                            userId: widget.userId,
                            selectedDate: day,
                          ),
                        ),
                      ])
                        ListTile(
                          leading: Icon(entry.$2, color: _accentColor),
                          title: Text(entry.$1),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            final route = ModalRoute.of(sheetContext);
                            if (route?.isCurrent != true ||
                                closingSheet != null) {
                              return;
                            }
                            closingSheet = route;
                            Navigator.pop(sheetContext, entry.$3);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
      );
      if (page == null) return;
      // pop returns the choice before the bottom sheet's overlay is removed.
      await closingSheet?.completed;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (_quickTour) unawaited(_finishTour());
      await _openPage(page);
    } finally {
      _choosingRecord = false;
    }
  }

  Widget _guide() {
    final l = AppLocalizations.of(context)!;
    final tasks = <(String, bool, Widget)>[
      (
        text('profile'),
        _snapshot?.hasProfile == true,
        SettingsPage(userId: widget.userId),
      ),
      (text('sleep'), _hasSleep, _sleepPage(_sleepDay)),
      (text('wake'), _hasWake, _wakePage()),
      (
        text('test'),
        _snapshot?.hasTest == true,
        _pvtb
            ? AlertnessTestPage.pvtb(
              userId: widget.userId,
              firstKnownTest: _snapshot?.hasTest == false,
            )
            : AlertnessTestPage(userId: widget.userId),
      ),
    ];
    final count = tasks.where((task) => task.$2).length;
    final complete = count == tasks.length;
    return ExpansionTile(
      key: ValueKey(('home-checklist', dayKey(_selectedDate), complete)),
      initiallyExpanded: !_pvtb && !complete,
      tilePadding: EdgeInsets.zero,
      title: Row(
        children: [
          Expanded(
            child: Text(
              complete ? l.checklistComplete : text('firstSteps'),
              style: TextStyle(
                color: _primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: _hideGuide,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      leading: Text(
        '$count/${tasks.length}',
        style: TextStyle(color: _accentColor, fontWeight: FontWeight.bold),
      ),
      children: [
        for (final task in tasks)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              task.$2 ? Icons.check_circle : Icons.radio_button_unchecked,
              color: task.$2 ? _accentColor : null,
            ),
            title: Text(task.$1),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openPage(task.$3),
          ),
      ],
    );
  }

  Widget _calendarCell(
    DateTime day, {
    bool selected = false,
    bool outside = false,
  }) {
    final stats = _snapshot?.summary(day);
    final caffeine = stats?.caffeineMg ?? 0;
    final sleep = stats?.sleepHours ?? 0;
    var maxCaffeine = 1.0, maxSleep = 1.0;
    for (final entry
        in _snapshot?.days.entries ?? <MapEntry<String, DaySummary>>[]) {
      if (entry.key.startsWith(
        '${_focusedDate.year}-${_focusedDate.month.toString().padLeft(2, '0')}',
      )) {
        if (entry.value.caffeineMg > maxCaffeine)
          maxCaffeine = entry.value.caffeineMg;
        if (entry.value.sleepHours > maxSleep)
          maxSleep = entry.value.sleepHours;
      }
    }
    Widget amount(String value, Color color, double ratio) => Expanded(
      child: Container(
        alignment: Alignment.center,
        width: double.infinity,
        color: color.withValues(
          alpha: ratio == 0 ? 0 : .12 + .4 * ratio.clamp(0, 1),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: Color(0xFF20323B)),
          ),
        ),
      ),
    );
    return Semantics(
      label: [
        dayKey(day),
        if (stats?.hasSleepRecord == true)
          '${text('sleep')}: ${sleep.toStringAsFixed(1)} h',
        if (stats?.hasCaffeineRecord == true)
          '${text('caffeine')}: ${caffeine.round()} mg',
      ].join(', '),
      selected: selected,
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? _accentColor : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Opacity(
          opacity: outside ? .5 : 1,
          child: Column(
            children: [
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              amount(
                stats?.hasCaffeineRecord == true
                    ? NumberFormat.compact(locale: _language).format(caffeine)
                    : '',
                const Color(0xFFE0A32A),
                caffeine / maxCaffeine,
              ),
              amount(
                stats?.hasSleepRecord == true ? sleep.toStringAsFixed(1) : '',
                const Color(0xFF329D8E),
                sleep / maxSleep,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recommendations() {
    final l10n = AppLocalizations.of(context)!;
    final rows =
        _loading || _error != null
            ? <Map<String, dynamic>>[]
            : _snapshot?.recommendationsOn(_selectedDate) ?? [];
    final snapshot = _snapshot;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_pvtb) ...[
            if (_tourStep == 2) _tourNote(2),
            DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              child: Wrap(
                spacing: 8,
                children: [
                  Text(DateFormat('MM/dd').format(_selectedDate)),
                  Text(text('recommendations')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder:
                  (context, constraints) => Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth,
                        ),
                        child: FilledButton(
                          key: const ValueKey('home-generate-recommendation'),
                          style: RecordStyles.filled,
                          onPressed:
                              !_loading &&
                                      _error != 'refreshFailed' &&
                                      _hasSleep &&
                                      _hasWake
                                  ? () => _refreshData(recalculate: true)
                                  : null,
                          child: Text(
                            text('generateRecommendation'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth,
                        ),
                        child: OutlinedButton(
                          key: const ValueKey('home-recommendation-history'),
                          style: RecordStyles.outlined,
                          onPressed:
                              _loading
                                  ? null
                                  : () => _openPage(
                                    CaffeineHistoryPage(
                                      userId: widget.userId,
                                      selectedDate: _selectedDate,
                                      confirmedEntries:
                                          _error == null
                                              ? _snapshot?.recommendations
                                              : const [],
                                    ),
                                  ),
                          child: Text(
                            text('viewRecommendations'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
            ),
          ] else
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${DateFormat('MM/dd').format(_selectedDate)} ${text('recommendations')}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.recommendationHistory,
                  icon: const Icon(Icons.history),
                  onPressed:
                      () => _openPage(
                        CaffeineHistoryPage(
                          userId: widget.userId,
                          selectedDate: _selectedDate,
                          confirmedEntries:
                              _error == null && !_loading
                                  ? _snapshot?.recommendations
                                  : const [],
                        ),
                      ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          ConstrainedBox(
            key: _resultKey,
            constraints: BoxConstraints(
              minHeight:
                  _loading || _error != null || rows.isEmpty
                      ? _resultHeight
                      : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_loading) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _calculating
                          ? l10n.calculatingRecommendation
                          : text('updating'),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(color: _accentColor),
                ],
                if (_error != null && _recordsSaved)
                  Text(
                    text('savedRecommendationPending'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _error == 'calculationFailed' &&
                              _snapshot?.recommendationFailure != null
                          ? _snapshot!.recommendationFailure!.message(_language)
                          : text(_error!),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (_error != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      key: const ValueKey('retry-recommendation'),
                      style: RecordStyles.outlined,
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.retry),
                      onPressed:
                          () => _refreshData(
                            recalculate:
                                _calculating &&
                                _snapshot?.recommendationReadUnavailable !=
                                    true,
                          ),
                    ),
                  ),
                if (!_loading && snapshot != null && !_hasSleep)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.bed_outlined),
                    title: Text(text('missingSleep')),
                    trailing: const Icon(Icons.add),
                    onTap: () => _openPage(_sleepPage(_sleepDay)),
                  ),
                if (!_loading && snapshot != null && !_hasWake)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.wb_sunny_outlined),
                    title: Text(text('missingWake')),
                    trailing: const Icon(Icons.add),
                    onTap: () => _openPage(_wakePage()),
                  ),
                if (!_loading &&
                    snapshot != null &&
                    _hasSleep &&
                    _hasWake &&
                    _error == null &&
                    !snapshot.calculationFailed &&
                    rows.isEmpty)
                  Text(text('noDose')),
                for (final row in rows) ...[
                  if (_pvtb)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${DateFormat('HH:mm').format(recommendationTiming(row)!)} · ${row['recommended_caffeine_amount']} mg',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(l10n.recommendedAmount),
                          const SizedBox(height: 8),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: OutlinedButton(
                              key: ValueKey(
                                'home-view-drinks-${recommendationTiming(row)!.toIso8601String()}',
                              ),
                              style: RecordStyles.outlined,
                              onPressed:
                                  () => _openPage(
                                    DrinkMatchPage(
                                      userId: widget.userId,
                                      targetMg:
                                          (row['recommended_caffeine_amount']
                                                  as num)
                                              .toDouble(),
                                      recommendedAt: recommendationTiming(row)!,
                                    ),
                                  ),
                              child: Text(
                                text('viewDrinks'),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule),
                      title: Text(
                        '${DateFormat('HH:mm').format(recommendationTiming(row)!)} · ${row['recommended_caffeine_amount']} mg',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(l10n.recommendedAmount),
                      trailing: IconButton(
                        tooltip: text('drinkOptions'),
                        icon: const Icon(Icons.local_cafe_outlined),
                        onPressed:
                            () => _openPage(
                              DrinkMatchPage(
                                userId: widget.userId,
                                targetMg:
                                    (row['recommended_caffeine_amount'] as num)
                                        .toDouble(),
                                recommendedAt: recommendationTiming(row)!,
                              ),
                            ),
                      ),
                    ),
                  const Divider(height: 1),
                ],
              ],
            ),
          ),
          if (_pvtb) ...[
            Text(l10n.studyDoseNote),
            ExpansionTile(
              key: const ValueKey('mg-explanation'),
              leading: const Icon(Icons.help_outline),
              title: Text(l10n.studyMgTitle),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(l10n.studyMgBody),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _menuIcon() => Stack(
    clipBehavior: Clip.none,
    children: [
      const Icon(Icons.menu),
      if (_showDailyQuestionnaireBadge)
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Colors.redAccent,
              shape: BoxShape.circle,
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summary = _snapshot?.summary(_selectedDate);
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: CustomDrawer(
        userId: widget.userId,
        userName: widget.userName,
        userEmail: widget.email,
        firstKnownTest: _snapshot?.hasTest == false,
        onDataChanged:
            () => _refreshData(recalculate: true, recordsSaved: true),
        onGuideTap: () {
          if (!_studyPrompts) {
            setState(() => _showGuide = !_showGuide);
            return;
          }
          setState(() {
            _quickTour = false;
            _showGuide = true;
            _tourStep = 0;
          });
          _revealTourStep();
        },
        showDailyQuestionnaireBadge: _showDailyQuestionnaireBadge,
        onDailyQuestionnaireTap:
            _isLoadingQuestionnaireLinks || !_questionnaireLinks.hasDailyLink
                ? null
                : () => _showDailyQuestionnaireDialog(markAsSeenOnClose: true),
      ),
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 4,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (AppBrand.enabled) ...[
                Image.asset(
                  AppBrand.symbolAsset,
                  key: const ValueKey('home-logo'),
                  width: 42,
                  height: 42,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                'WakeMate',
                key: const ValueKey('home-brand'),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                  color: AppBrand.enabled ? AppBrand.wordmarkColor : null,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: const Color(0xFFEFF8F5),
        foregroundColor: _primaryColor,
        leading: Builder(
          builder:
              (context) => IconButton(
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
                style:
                    _tourStep == 3
                        ? IconButton.styleFrom(
                          backgroundColor: const Color(0xFFB7E7DC),
                        )
                        : null,
                icon: _menuIcon(),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
        ),
        actions: [
          IconButton(
            key: const ValueKey('home-feedback'),
            tooltip: feedbackText('title', _language),
            icon: const Icon(Icons.feedback_outlined),
            onPressed:
                () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const FeedbackPage())),
          ),
          IconButton(
            key: const ValueKey('home-refresh'),
            tooltip: l10n.retry,
            onPressed:
                _loading
                    ? null
                    : () => _refreshData(
                      recalculate:
                          _hasSleep &&
                          _hasWake &&
                          _snapshot?.recommendationReadUnavailable != true,
                    ),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refreshData(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_tourStep == 3) _tourNote(3),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            DateFormat('yyyy/MM/dd').format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_pvtb)
                            SegmentedButton<CalendarFormat>(
                              key: const ValueKey('calendar-format'),
                              showSelectedIcon: false,
                              style: SegmentedButton.styleFrom(
                                backgroundColor: const Color(0xFFE9F3F0),
                                foregroundColor: _primaryColor,
                                side: BorderSide(color: _primaryColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                selectedBackgroundColor: _primaryColor,
                                selectedForegroundColor: Colors.white,
                              ),
                              segments: [
                                ButtonSegment(
                                  value: CalendarFormat.week,
                                  label: Text(l10n.calendarWeek),
                                ),
                                ButtonSegment(
                                  value: CalendarFormat.month,
                                  label: Text(l10n.calendarMonth),
                                ),
                              ],
                              selected: {_format},
                              onSelectionChanged: (selection) {
                                setState(() {
                                  _format = selection.single;
                                  _focusedDate = _selectedDate;
                                });
                              },
                            ),
                        ],
                      ),
                      Wrap(
                        spacing: 24,
                        runSpacing: 8,
                        children: [
                          if (summary?.hasCaffeineRecord == true)
                            Text(
                              '${text('caffeine')}: ${summary?.caffeineMg.round() ?? '-'} mg',
                              style: const TextStyle(fontSize: 17),
                            ),
                          if (summary?.hasSleepRecord == true)
                            Text(
                              '${text('sleep')}: ${summary?.sleepHours.toStringAsFixed(1) ?? '-'} h',
                              style: const TextStyle(fontSize: 17),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_tourStep == 1) _tourNote(1),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            style: RecordStyles.filled,
                            onPressed: _showAddOptions,
                            icon: const Icon(Icons.add),
                            label: Text(l10n.addRecord),
                          ),
                          OutlinedButton.icon(
                            style: RecordStyles.outlined,
                            onPressed:
                                () => _openPage(
                                  UserInputHistoryPage(
                                    userId: widget.userId,
                                    selectedDate: _selectedDate,
                                  ),
                                ),
                            icon: const Icon(Icons.edit_note),
                            label: Text(l10n.inputHistory),
                          ),
                        ],
                      ),
                      if (_showGuide && _tourStep == null) _guide(),
                      if (_pvtb &&
                          _snapshot?.hasSevenDayLogStreak(
                                taipeiDateOnly(taipeiNow()),
                              ) ==
                              true)
                        Text(l10n.studyStreak),
                      if (_tourStep == 0) _tourNote(0),
                      TableCalendar(
                        calendarFormat: _format,
                        availableCalendarFormats: {
                          CalendarFormat.month: l10n.calendarMonth,
                          CalendarFormat.week: l10n.calendarWeek,
                        },
                        formatAnimationDuration:
                            MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                        pageAnimationEnabled:
                            !MediaQuery.disableAnimationsOf(context),
                        locale: _language == 'zh' ? 'zh_TW' : _language,
                        firstDay: DateTime(2020),
                        lastDay: DateTime(2100, 12, 31),
                        focusedDay: _focusedDate,
                        rowHeight:
                            76 +
                            (MediaQuery.textScalerOf(context).scale(16) - 16)
                                    .clamp(0, 40) *
                                2,
                        daysOfWeekHeight: 36,
                        availableGestures: AvailableGestures.horizontalSwipe,
                        selectedDayPredicate:
                            (day) => isSameDay(day, _selectedDate),
                        onDaySelected: (selected, focused) {
                          setState(() {
                            _selectedDate = taipeiDateOnly(selected);
                            _focusedDate = taipeiDateOnly(focused);
                            _resultHeight = 0;
                          });
                        },
                        onPageChanged:
                            (focused) => setState(
                              () => _focusedDate = taipeiDateOnly(focused),
                            ),
                        headerStyle: const HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        calendarBuilders: CalendarBuilders(
                          dowBuilder:
                              (context, day) => Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _language == 'zh'
                                        ? DateFormat(
                                          'EEEEE',
                                          'zh_TW',
                                        ).format(day)
                                        : DateFormat.E(_language).format(day),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                          defaultBuilder:
                              (context, day, focused) => _calendarCell(day),
                          todayBuilder:
                              (context, day, focused) => _calendarCell(day),
                          selectedBuilder:
                              (context, day, focused) =>
                                  _calendarCell(day, selected: true),
                          outsideBuilder:
                              (context, day, focused) =>
                                  _calendarCell(day, outside: true),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_cafe,
                                color: Color(0xFFC28A13),
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Flexible(child: Text('mg · ${text('caffeine')}')),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bed, color: _accentColor, size: 20),
                              const SizedBox(width: 6),
                              Flexible(child: Text('h · ${text('sleep')}')),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        text('sleepByWakeDate'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF52636D),
                        ),
                      ),
                      const Divider(height: 28),
                      _recommendations(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
