import 'package:flutter/material.dart';
import 'package:my_app/config/app_release.dart';
import 'study_privacy_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'questionnaire_page.dart';

import 'package:my_app/config/questionnaire_links.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';

const baselineQuestionnairePromptSeenKey =
    'baseline_questionnaire_prompt_seen_v2';

class QuestionnaireGate extends StatefulWidget {
  final Widget child;

  const QuestionnaireGate({super.key, required this.child});

  @override
  State<QuestionnaireGate> createState() => _QuestionnaireGateState();
}

class _QuestionnaireGateState extends State<QuestionnaireGate> {
  bool _isLoading = true;
  bool _showPrompt = false;

  @override
  void initState() {
    super.initState();
    _loadPromptState();
  }

  Future<void> _loadPromptState() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenPrompt =
        prefs.getBool(baselineQuestionnairePromptSeenKey) ?? false;

    if (!mounted) return;
    setState(() {
      _showPrompt = !hasSeenPrompt;
      _isLoading = false;
    });
  }

  Future<void> _markPromptSeenAndContinue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(baselineQuestionnairePromptSeenKey, true);

    if (!mounted) return;
    setState(() => _showPrompt = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_showPrompt) {
      return widget.child;
    }

    return QuestionnairePromptPage(onComplete: _markPromptSeenAndContinue);
  }
}

class QuestionnairePromptPage extends StatefulWidget {
  final Future<void> Function() onComplete;

  const QuestionnairePromptPage({super.key, required this.onComplete});

  @override
  State<QuestionnairePromptPage> createState() =>
      _QuestionnairePromptPageState();
}

class _QuestionnairePromptPageState extends State<QuestionnairePromptPage> {
  final Color _primaryColor = const Color(0xFF4B6B7A);
  final Color _accentColor = const Color(0xFF8BB9A1);
  final Color _bgLight = const Color(0xFFF9F9F7);

  QuestionnaireLinkSet _links = QuestionnaireLinks.fallback;
  bool _isLoadingLinks = true;
  bool _formOpened = false;

  @override
  void initState() {
    super.initState();
    _loadLinks();
  }

  Future<void> _loadLinks() async {
    final links = await QuestionnaireLinks.fetch();

    if (!mounted) return;
    setState(() {
      _links = links;
      _isLoadingLinks = false;
    });
  }

  Future<void> _openQuestionnaire(QuestionnaireLinkEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final label = _questionnaireLabel(entry);
    if (questionnaireUri(entry.url) == null) {
      _showMessage('$label ${l10n.linkNotConfiguredSuffix}');
      return;
    }

    final launched = await QuestionnairePage.open(context, entry.url, label);

    if (!mounted) return;
    if (!launched) {
      _showMessage('${l10n.unableToOpenPrefix} $label');
      return;
    }

    if (AppRelease.protocol == 'pvtb') {
      setState(() => _formOpened = true);
    } else {
      _showMessage(l10n.questionnaireReturnInstruction);
      await widget.onComplete();
    }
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = _links.baselineEntries;

    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.assignment_outlined,
                    size: 58,
                    color: _accentColor,
                  ),
                  const SizedBox(height: 20),
                  if (AppRelease.protocol != 'pvtb') ...[
                    Text(
                      l10n.welcomeTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _primaryColor,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.welcomeBody,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _primaryColor.withValues(alpha: 0.84),
                        fontSize: 16,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.welcomeFirstSteps,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _primaryColor.withValues(alpha: 0.78),
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Divider(
                      color: _primaryColor.withValues(alpha: 0.14),
                      thickness: 1,
                    ),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    l10n.baselineQuestionnaireTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _primaryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppRelease.protocol == 'pvtb'
                        ? l10n.studyBeforeForm
                        : l10n.baselineQuestionnaireBody,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _primaryColor.withValues(alpha: 0.82),
                      fontSize: 16,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _formOpened
                        ? l10n.studyFormReturn
                        : l10n.questionnaireReturnInstruction,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _primaryColor.withValues(alpha: 0.7),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (AppRelease.protocol == 'pvtb') ...[
                    ExpansionTile(
                      title: Text(l10n.studySections),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(l10n.studySectionsBody),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => StudyPrivacyPage.open(context),
                      icon: const Icon(Icons.privacy_tip_outlined),
                      label: Text(l10n.studyPrivacy),
                    ),
                  ],
                  if (_isLoadingLinks) ...[
                    LinearProgressIndicator(color: _accentColor),
                    const SizedBox(height: 16),
                  ],
                  for (final entry in entries) ...[
                    _QuestionnaireButton(
                      label: _questionnaireLabel(entry),
                      enabled: !_isLoadingLinks && entry.hasUrl,
                      onPressed: () => _openQuestionnaire(entry),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (!_isLoadingLinks && !_links.hasBaselineLink) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7E6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE9C46A)),
                      ),
                      child: Text(
                        l10n.baselineQuestionnaireNotConfigured,
                        style: TextStyle(
                          color: _primaryColor,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: widget.onComplete,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primaryColor,
                      side: BorderSide(
                        color: _primaryColor.withValues(alpha: 0.55),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _formOpened ? l10n.studyDone : l10n.skipEnterApp,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

class _QuestionnaireButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  const _QuestionnaireButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: enabled ? onPressed : null,
      icon: const Icon(Icons.assignment_outlined),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4B6B7A),
        foregroundColor: Colors.white,
        disabledBackgroundColor: Colors.grey.shade300,
        disabledForegroundColor: Colors.grey.shade700,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
