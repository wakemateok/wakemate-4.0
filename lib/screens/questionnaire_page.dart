import 'package:flutter/material.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import '../config/questionnaire_links.dart';
import '../widgets/questionnaire_surface.dart'
    if (dart.library.js_interop) '../widgets/questionnaire_surface_web.dart';

class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({super.key, required this.uri, required this.title});
  final Uri uri;
  final String title;

  static Future<bool> open(
    BuildContext context,
    String url,
    String title,
  ) async {
    final uri = questionnaireUri(url);
    if (uri == null) return false;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => QuestionnairePage(uri: uri, title: title),
      ),
    );
    return true; // Returning is never proof that answers were submitted.
  }

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  bool _leaving = false, _allowPop = false;
  Future<void> _leave() async {
    if (_leaving || _allowPop) return;
    _leaving = true;
    final l = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(l.leaveQuestionnaire),
            content: Text(l.unsentQuestionnaire),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.back),
              ),
            ],
          ),
    );
    _leaving = false;
    if (!mounted || result != true) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: BackButton(onPressed: _leave),
      ),
      body: SafeArea(
        child: QuestionnaireSurface(uri: widget.uri, title: widget.title),
      ),
    ),
  );
}
