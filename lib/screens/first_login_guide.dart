import 'package:flutter/material.dart';
import 'study_privacy_page.dart';
import 'package:my_app/config/app_brand.dart';
import 'package:my_app/config/first_login_guide.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirstLoginGuideGate extends StatefulWidget {
  const FirstLoginGuideGate({
    required super.key,
    required this.userId,
    required this.child,
  });

  final String userId;
  final Widget child;

  @override
  State<FirstLoginGuideGate> createState() => _FirstLoginGuideGateState();
}

class _FirstLoginGuideGateState extends State<FirstLoginGuideGate> {
  bool? _seen;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    final owner = widget.userId;
    var seen = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen =
          prefs.getStringList(firstLoginGuideAccountsKey)?.contains(owner) ??
          false;
    } catch (_) {
      // The optional guide must not block login if local storage is unavailable.
    }
    if (mounted) setState(() => _seen = seen);
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final owner = widget.userId;
    try {
      final prefs = await SharedPreferences.getInstance();
      final accounts = prefs.getStringList(firstLoginGuideAccountsKey) ?? [];
      if (!accounts.contains(owner)) {
        await prefs.setStringList(firstLoginGuideAccountsKey, [
          ...accounts,
          owner,
        ]);
      }
    } catch (_) {
      // Continue to Home even when the device cannot remember this choice.
    } finally {
      if (mounted) setState(() => _seen = true);
    }
  }

  @override
  Widget build(BuildContext context) => switch (_seen) {
    null => const Scaffold(body: Center(child: CircularProgressIndicator())),
    true => widget.child,
    false => _GuidePages(onFinish: _finish),
  };
}

class _GuidePages extends StatefulWidget {
  const _GuidePages({required this.onFinish});
  final VoidCallback onFinish;

  @override
  State<_GuidePages> createState() => _GuidePagesState();
}

class _GuidePagesState extends State<_GuidePages> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cards = [
      (
        l.guideWelcomeTitle,
        l.guideWelcomeBody,
        Icons.wb_twilight,
        const Color(0xFF975213),
        const Color(0xFFFFEDD1),
      ),
      (
        l.guideDrinksTitle,
        l.guideDrinksBody,
        Icons.coffee_outlined,
        const Color(0xFF653D29),
        const Color(0xFFF4E7DE),
      ),
      (
        l.guidePrivacyTitle,
        l.guidePrivacyBody,
        Icons.fact_check_outlined,
        const Color(0xFF24665D),
        const Color(0xFFDFEFEA),
      ),
      (
        l.guideStartTitle,
        l.guideStartBody,
        Icons.bedtime_outlined,
        const Color(0xFF355976),
        const Color(0xFFE4EDF5),
      ),
    ];
    final last = _page == cards.length - 1;
    const ink = Color(0xFF193D42);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 12, 6),
                  child: Row(
                    children: [
                      Image.asset(
                        AppBrand.symbolAsset,
                        width: 32,
                        height: 32,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'WakeMate',
                          style: TextStyle(
                            color: ink,
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onFinish,
                        child: Text(l.guideSkip),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: cards.length,
                    allowImplicitScrolling: true,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) {
                      final (title, body, icon, accent, tint) = cards[i];
                      return LayoutBuilder(
                        builder:
                            (_, box) => SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: box.maxHeight,
                                ),
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    24,
                                    (box.maxHeight * .13).clamp(16.0, 84.0),
                                    24,
                                    18,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: tint,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(18),
                                          child: Icon(
                                            icon,
                                            color: accent,
                                            size: 48,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Semantics(
                                        header: true,
                                        child: Text(
                                          title,
                                          style: const TextStyle(
                                            color: ink,
                                            fontSize: 28,
                                            height: 1.22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        body,
                                        style: const TextStyle(
                                          color: Color(0xFF405558),
                                          fontSize: 18,
                                          height: 1.55,
                                        ),
                                      ),
                                      if (i == 2)
                                        TextButton.icon(
                                          onPressed:
                                              () => StudyPrivacyPage.open(
                                                context,
                                              ),
                                          icon: const Icon(
                                            Icons.privacy_tip_outlined,
                                          ),
                                          label: Text(l.studyPrivacy),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                  child: Column(
                    children: [
                      Semantics(
                        liveRegion: true,
                        label: MaterialLocalizations.of(
                          context,
                        ).tabLabel(tabIndex: _page + 1, tabCount: cards.length),
                        child: ExcludeSemantics(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < cards.length; i++)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: SizedBox(
                                    width: i == _page ? 22 : 8,
                                    height: 6,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color:
                                            i == _page
                                                ? ink
                                                : const Color(0xFFC8D6D5),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          IconButton(
                            tooltip: l.back,
                            onPressed: _page > 0 ? () => _go(_page - 1) : null,
                            icon: const Icon(Icons.arrow_back),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: ink,
                                minimumSize: const Size(0, 48),
                              ),
                              onPressed:
                                  last ? widget.onFinish : () => _go(_page + 1),
                              child: Text(
                                last ? l.guideFinish : l.guideNext,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
