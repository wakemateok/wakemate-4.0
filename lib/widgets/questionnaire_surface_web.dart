import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

class QuestionnaireSurface extends StatelessWidget {
  const QuestionnaireSurface({
    super.key,
    required this.uri,
    required this.title,
  });
  final Uri uri;
  final String title;

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      frame.title = title;
      frame.setAttribute(
        'sandbox',
        'allow-scripts allow-forms allow-same-origin',
      );
      frame.referrerPolicy = 'no-referrer';
      frame.style.cssText = 'width:100%;height:100%;border:0';
      frame.src = uri.toString();
    },
  );
}
