import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_app/services/notification_service.dart';

class NotificationPermissionGate extends StatefulWidget {
  const NotificationPermissionGate({
    super.key,
    required this.child,
    this.notifications,
  });
  final Widget child;
  final NotificationService? notifications;
  @override
  State<NotificationPermissionGate> createState() =>
      _NotificationPermissionGateState();
}

class _NotificationPermissionGateState
    extends State<NotificationPermissionGate> {
  bool _started = false;
  bool _loading = true;
  bool _showSetup = false;
  bool _finishing = false;
  NotificationSetupState? _status;
  bool _failed = false;
  NotificationService get _notifications =>
      widget.notifications ?? NotificationService.instance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load(Localizations.localeOf(context).languageCode);
    }
  }

  Future<void> _load(String language) async {
    if (!await _notifications.shouldOfferPermissionSetup().timeout(
      const Duration(seconds: 3),
      onTimeout: () => true,
    )) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    NotificationSetupState? status;
    var failed = false;
    try {
      status = await _notifications
          .preparePermissionSetup(languageCode: language)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      failed = true;
    }
    if (!mounted || _finishing) return;
    if (status?.setupComplete == true) {
      await _finish();
      return;
    }
    setState(() {
      _status = status;
      _failed = failed;
      _loading = false;
      _showSetup = true;
    });
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    await _notifications.markPermissionSetupHandled();
    if (mounted) {
      setState(() {
        _loading = false;
        _showSetup = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      final later = switch (Localizations.localeOf(context).languageCode) {
        'en' => 'Later',
        'id' => 'Nanti',
        _ => '稍後設定',
      };
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                TextButton(
                  key: const ValueKey('defer-notification-permissions'),
                  onPressed: _finish,
                  child: Text(later),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (!_showSetup) return widget.child;
    return NotificationPermissionSetupPage(
      notifications: _notifications,
      initialStatus: _status,
      initialFailure: _failed,
      onComplete: _finish,
    );
  }
}

class NotificationPermissionSetupPage extends StatefulWidget {
  const NotificationPermissionSetupPage({
    super.key,
    required this.notifications,
    required this.onComplete,
    this.initialStatus,
    this.initialFailure = false,
  });
  final NotificationService notifications;
  final Future<void> Function() onComplete;
  final NotificationSetupState? initialStatus;
  final bool initialFailure;
  @override
  State<NotificationPermissionSetupPage> createState() =>
      _NotificationPermissionSetupPageState();
}

class _NotificationPermissionSetupPageState
    extends State<NotificationPermissionSetupPage>
    with WidgetsBindingObserver {
  NotificationSetupState? _status;
  bool _busy = false;
  bool _attempted = false;
  bool _failed = false;
  int _generation = 0;
  static const _primary = Color(0xFF1F3D5B);

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _failed = widget.initialFailure;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _refresh();
  }

  String _text(String zh, String en, String id) =>
      switch (Localizations.localeOf(context).languageCode) {
        'en' => en,
        'id' => id,
        _ => zh,
      };

  Future<NotificationSetupState> _read() => widget.notifications
      .preparePermissionSetup(
        languageCode: Localizations.localeOf(context).languageCode,
      )
      .timeout(const Duration(seconds: 8));

  Future<void> _refresh({bool exactHandled = false}) async {
    final generation = ++_generation;
    try {
      final status = await _read();
      if (!mounted || generation != _generation) return;
      setState(() {
        _status = status;
        _failed = false;
      });
      if (status.setupComplete || (exactHandled && status.remindersReady)) {
        await widget.onComplete();
      }
    } catch (_) {
      if (mounted && generation == _generation) setState(() => _failed = true);
    }
  }

  Future<void> _configure() async {
    if (_busy) return;
    ++_generation;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final status = await _read();
      if (!mounted) return;
      final language = Localizations.localeOf(context).languageCode;
      // Only open the setting described by the button the user tapped.
      if (_status?.offerExactReminders == true) {
        if (status.offerExactReminders) {
          await widget.notifications.requestExactReminderPermission(
            languageCode: language,
          );
        }
        if (mounted) await _refresh(exactHandled: true);
        return;
      }
      await widget.notifications.enableReminders(
        status,
        languageCode: language,
      );
      if (!mounted) return;
      _attempted = true;
      await _refresh();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final channelBlocked =
        status != null &&
        status.notificationsReady &&
        !status.channelReady &&
        status.readiness.caffeineChannelEnabled == false;
    final needsSettings =
        channelBlocked ||
        (status != null &&
            !status.notificationsReady &&
            (_attempted || status.sdk < 33));
    final compact = MediaQuery.sizeOf(context).height < 700;
    final offerExact = !_failed && status?.offerExactReminders == true;
    final title =
        offerExact
            ? _text('準時提醒', 'On-time alerts', 'Tepat waktu')
            : _text('咖啡因提醒', 'Caffeine alerts', 'Pengingat kafein');
    final retry =
        _failed ||
        (status != null &&
            status.notificationsReady &&
            !status.channelReady &&
            !channelBlocked);
    final message =
        retry
            ? _text(
              '讀不到設定，請稍後再試。',
              'Could not check settings. Try again later.',
              'Pengaturan tidak terbaca. Coba lagi nanti.',
            )
            : offerExact
            ? _text(
              '允許「鬧鐘與提醒」，\n讓通知更準時。',
              'Allow alarms for on-time alerts. Otherwise, alerts may be late.',
              'Izinkan alarm agar pengingat tidak terlambat.',
            )
            : needsSettings
            ? _text(
              '請在手機設定中開啟 WakeMate 的提醒。',
              'Turn on WakeMate reminders in your phone settings.',
              'Aktifkan pengingat WakeMate di pengaturan ponsel.',
            )
            : _text(
              '推薦算好時通知你，\n到了建議時間再提醒你。',
              'Get alerts when your plan is ready and at drink time.',
              'Kami ingatkan saat saran siap dan saatnya minum.',
            );
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding:
                  compact
                      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
                      : const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/brand/wakemate_symbol.png',
                      width: compact ? 60 : 88,
                      height: compact ? 60 : 88,
                      excludeFromSemantics: true,
                    ),
                  ),
                  SizedBox(height: compact ? 12 : 18),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _primary,
                      fontSize: compact ? 22 : 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: compact ? 8 : 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF435461),
                      fontSize: 16,
                      height: 1.55,
                    ),
                  ),
                  SizedBox(height: compact ? 20 : 36),
                  ElevatedButton.icon(
                    key: const ValueKey('setup-notification-permissions'),
                    onPressed:
                        _busy
                            ? null
                            : retry
                            ? _refresh
                            : _configure,
                    icon: Icon(
                      offerExact
                          ? Icons.alarm_on
                          : Icons.notifications_active_outlined,
                      size: 21,
                    ),
                    label: Text(
                      retry
                          ? _text('重試', 'Retry', 'Coba lagi')
                          : offerExact
                          ? _text('開啟準時提醒', 'Turn on', 'Aktifkan')
                          : needsSettings
                          ? _text('前往設定', 'Open settings', 'Buka pengaturan')
                          : _text('開啟提醒', 'Turn on', 'Aktifkan'),
                      textAlign: TextAlign.center,
                    ),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      minimumSize: const Size(0, 52),
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      textStyle: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    key: const ValueKey('defer-notification-permissions'),
                    onPressed: widget.onComplete,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF416373),
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(_text('稍後設定', 'Later', 'Nanti')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
