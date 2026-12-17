import 'package:flutter/material.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/services/feedback_service.dart';

class StudyPrivacyPage extends StatelessWidget {
  const StudyPrivacyPage({super.key});
  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const StudyPrivacyPage()));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.studyPrivacy)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final (question, answer) in [
                  (l.studyWhoQ, l.studyWhoA),
                  (l.studyWhyQ, l.studyWhyA),
                  (l.studyWhatQ, l.studyWhatA),
                  (l.studyMediaQ, l.studyMediaA),
                  (l.studyStopQ, l.studyStopA),
                  (l.studyContactQ, l.studyContactA),
                ]) ...[
                  Semantics(
                    header: true,
                    child: Text(
                      question,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(answer),
                  const SizedBox(height: 18),
                ],
                const SelectableText(FeedbackDraft.recipient),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l.studyOK),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
