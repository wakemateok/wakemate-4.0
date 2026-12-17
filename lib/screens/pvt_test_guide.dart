import 'dart:async';
import 'dart:math' show pi, sin;

import 'package:flutter/material.dart';
import 'package:my_app/config/app_brand.dart';
import 'package:my_app/config/first_login_guide.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _ink = Color(0xFF193D42);
const _body = TextStyle(fontSize: 18, height: 1.5, color: Color(0xFF405558));

class PvtTestGuide extends StatefulWidget {
  const PvtTestGuide({
    super.key,
    required this.userId,
    required this.resumeAtReady,
    required this.interrupted,
    required this.onStart,
  });

  final String userId;
  final bool resumeAtReady;
  final bool interrupted;
  final VoidCallback onStart;

  @override
  State<PvtTestGuide> createState() => _PvtTestGuideState();
}

class _PvtTestGuideState extends State<PvtTestGuide> {
  static const _last = 2;
  PageController? _pages;
  int _page = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _loadGuide();
  }

  Future<void> _loadGuide() async {
    var ready = widget.resumeAtReady;
    if (!ready) {
      try {
        final prefs = await SharedPreferences.getInstance().timeout(
          const Duration(seconds: 2),
        );
        if (!mounted) return;
        ready =
            prefs.getStringList(pvtGuideAccountsKey)?.contains(widget.userId) ??
            false;
      } catch (_) {
        // The guide still works without storage.
      }
    }
    if (!mounted) return;
    setState(() {
      _page = ready ? _last : 0;
      _pages = PageController(initialPage: _page, keepPage: false);
    });
  }

  static Future<void> _rememberStart(String owner) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accounts = prefs.getStringList(pvtGuideAccountsKey) ?? [];
      if (!accounts.contains(owner)) {
        await prefs.setStringList(pvtGuideAccountsKey, [...accounts, owner]);
      }
    } catch (_) {
      // Do not hold up the test for a local preference.
    }
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  bool get _moving => _pages!.position.isScrollingNotifier.value;

  void _go(int page) {
    if (_moving || _started) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages!.jumpToPage(page);
    } else {
      _pages!.animateToPage(
        page,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _start() {
    // onPageChanged fires halfway through a swipe, before it settles.
    if (_started || _moving || _pages!.page != _last) return;
    _started = true;
    unawaited(_rememberStart(widget.userId));
    widget.onStart();
  }

  void _showDetails(AppLocalizations l) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder:
          (context) => SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.pvtbAlertnessIntroTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const CloseButton(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(l.pvtbAlertnessIntroBody, style: _body),
                  const SizedBox(height: 16),
                  Text(l.studyPvtWhen, style: _body),
                ],
              ),
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              AppBrand.symbolAsset,
              width: 32,
              height: 32,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'WakeMate',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child:
                _pages == null
                    ? const CircularProgressIndicator()
                    : Column(
                      children: [Expanded(child: _cards(l)), _navigation(l)],
                    ),
          ),
        ),
      ),
    );
  }

  Widget _cards(AppLocalizations l) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final linkStyle = TextButton.styleFrom(
      foregroundColor: const Color(0xFF16655D),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
    return PageView(
      controller: _pages,
      onPageChanged: (page) => setState(() => _page = page),
      children: [
        _GuidePage(
          title: l.pvtbAlertnessTest,
          visual: const _Symbol(
            Icons.timer_outlined,
            Color(0xFF975213),
            Color(0xFFFFEDD1),
          ),
          children: [
            Text(l.studyPvtWhy, style: _body),
            const SizedBox(height: 12),
            TextButton.icon(
              style: linkStyle,
              onPressed: () => _showDetails(l),
              icon: const Icon(Icons.info_outline, size: 20),
              label: Text(l.pvtGuideDetails),
            ),
          ],
        ),
        _GuidePage(
          title: l.pvtGuideTap,
          visual: _TapPreview(animate: _page == 1 && !reduced),
          children: [Text(l.pvtGuideWait, style: _body)],
        ),
        _GuidePage(
          title: l.pvtGuideReady,
          visual: const _Symbol(
            Icons.checklist_rounded,
            Color(0xFF24665D),
            Color(0xFFDFEFEA),
          ),
          children: [
            if (widget.interrupted)
              Text(
                l.pvtGuideInterrupted,
                key: const ValueKey('alertness-interrupted'),
                style: _body.copyWith(color: const Color(0xFF943F19)),
              ),
            _reminder(Icons.health_and_safety_outlined, l.pvtGuideStop),
            _reminder(Icons.chair_outlined, l.pvtGuideSit),
            _reminder(Icons.phone_android, l.pvtGuideFocus),
            const SizedBox(height: 12),
            TextButton.icon(
              style: linkStyle,
              key: const ValueKey('pvt-guide-review'),
              onPressed: () => _go(0),
              icon: const Icon(Icons.replay, size: 20),
              label: Text(l.pvtGuideReview),
            ),
          ],
        ),
      ],
    );
  }

  Widget _navigation(AppLocalizations l) {
    final last = _page == _last;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            label: MaterialLocalizations.of(
              context,
            ).tabLabel(tabIndex: _page + 1, tabCount: _last + 1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i <= _last; i++)
                  AnimatedContainer(
                    duration:
                        reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _page == i ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i ? _ink : const Color(0xFFC8D6D5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            key: ValueKey(last ? 'alertness-start' : 'pvt-guide-continue'),
            onPressed: last ? _start : () => _go(_page + 1),
            style: FilledButton.styleFrom(
              backgroundColor: _ink,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 52),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            child: Text(
              last ? l.startTest : l.pvtGuideContinue,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reminder(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3, right: 12),
          child: Icon(icon, size: 22, color: const Color(0xFF24665D)),
        ),
        Expanded(child: Text(text, style: _body)),
      ],
    ),
  );
}

class _GuidePage extends StatelessWidget {
  const _GuidePage({
    required this.title,
    required this.visual,
    required this.children,
  });

  final String title;
  final Widget visual;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.textScalerOf(context).scale(18) > 22 ||
        MediaQuery.sizeOf(context).height < 680;
    return LayoutBuilder(
      builder:
          (_, box) => SingleChildScrollView(
            primary: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 20 : 28,
                  vertical: compact ? 8 : 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: SizedBox(
                        height: compact ? 56 : 84,
                        child: FittedBox(fit: BoxFit.scaleDown, child: visual),
                      ),
                    ),
                    SizedBox(height: compact ? 14 : 24),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 24 : 28,
                          height: 1.25,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
    );
  }
}

class _Symbol extends StatelessWidget {
  const _Symbol(this.icon, this.color, this.background);

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: 84,
    height: 84,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Icon(icon, size: 44, color: color),
  );
}

// A single visual example, independent of the reaction timer and input target.
class _TapPreview extends StatelessWidget {
  const _TapPreview({required this.animate});

  final bool animate;

  @override
  Widget build(BuildContext context) {
    const waiting = _Symbol(
      Icons.hourglass_empty_rounded,
      Colors.white,
      Color(0xFF5E91B3),
    );
    const tap = _Symbol(Icons.touch_app, _ink, Color(0xFF32C669));
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          waiting,
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Icon(Icons.arrow_forward_rounded, color: _ink),
          ),
          if (!animate)
            tap
          else
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1800),
              builder: (_, t, _) {
                if (t < 0.7) return waiting;
                final pulse = sin((t - 0.7) / 0.3 * pi);
                return Transform.scale(scale: 1 - 0.09 * pulse, child: tap);
              },
            ),
        ],
      ),
    );
  }
}
