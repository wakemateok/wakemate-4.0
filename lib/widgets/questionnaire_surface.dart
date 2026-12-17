import 'package:flutter/material.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../config/questionnaire_links.dart';

class QuestionnaireSurface extends StatefulWidget {
  const QuestionnaireSurface({
    super.key,
    required this.uri,
    required this.title,
  });
  final Uri uri;
  final String title;
  @override
  State<QuestionnaireSurface> createState() => _QuestionnaireSurfaceState();
}

class _QuestionnaireSurfaceState extends State<QuestionnaireSurface> {
  WebViewController? _controller;
  bool _failed = false, _loading = true;
  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final controller = WebViewController();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (r) {
            if (!r.isMainFrame || allowsFormNavigation(widget.uri, r.url)) {
              return NavigationDecision.navigate;
            }
            if (mounted)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(context)!.formExternalBlocked,
                  ),
                ),
              );
            return NavigationDecision.prevent;
          },
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) _fail();
          },
          onHttpError: (error) {
            final url = error.request?.uri.toString();
            if (url != null && allowsFormNavigation(widget.uri, url)) _fail();
          },
        ),
      );
      if (!mounted) return;
      setState(() => _controller = controller);
      await controller.loadRequest(widget.uri);
    } catch (_) {
      _fail();
    }
  }

  void _fail() {
    if (mounted)
      setState(() {
        _failed = true;
        _loading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_failed)
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.openFailed),
            TextButton(
              onPressed: () {
                setState(() {
                  _controller = null;
                  _failed = false;
                  _loading = true;
                });
                _open();
              },
              child: Text(l.retry),
            ),
          ],
        ),
      );
    return Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        if (_controller != null)
          Expanded(child: WebViewWidget(controller: _controller!)),
      ],
    );
  }
}
