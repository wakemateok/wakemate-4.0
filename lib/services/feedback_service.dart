import 'dart:convert';
import 'dart:typed_data';
import 'package:my_app/api/api_config.dart';
import 'package:my_app/api/authenticated_http.dart' as http;
import 'package:my_app/config/app_release.dart';
import 'package:my_app/utils/feedback_text.dart';

class FeedbackDraft {
  static const recipient = 'wakemateok@gmail.com';
  static const maxScreenshotBytes = 2 * 1024 * 1024;
  static const categories = [
    'general',
    'recommendation',
    'notification',
    'account',
    'suggestion',
  ];

  const FeedbackDraft({
    required this.description,
    this.subject = '',
    this.category = 'general',
    this.language = 'zh',
    this.includeVersion = true,
    this.screenshot,
  });
  final String description, subject, category, language;
  final bool includeVersion;
  final Uint8List? screenshot;

  String get categoryLabel => feedbackText(
    categories.contains(category) ? category : 'general',
    language,
  );
  String get emailSubject {
    final title = subject.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    return '[WakeMate] $categoryLabel${title.isEmpty ? '' : ' - $title'}';
  }

  String get emailBody => [
    '${feedbackText('category', language)}: $categoryLabel',
    '',
    description.trim(),
    if (includeVersion) ...[
      '',
      '---',
      'App: WakeMate',
      'Version: ${AppRelease.label}',
      'Protocol: ${AppRelease.protocol}',
      'Language: $language',
    ],
  ].join('\n');
  String get copyText => '$recipient\n$emailSubject\n\n$emailBody';
  Map<String, Object> get payload => {
    'category': category,
    'subject': subject.trim(),
    'description': description.trim(),
    if (includeVersion)
      'version': '${AppRelease.label} (${AppRelease.protocol})',
    if (screenshot != null) 'screenshot': base64Encode(screenshot!),
  };

  Future<bool> send() async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/feedback/'),
          headers: {'Content-Type': 'application/json; charset=utf-8'},
          body: utf8.encode(jsonEncode(payload)),
        )
        .timeout(const Duration(seconds: 25));
    if (response.statusCode == 429) throw const FeedbackFailure('limited');
    if ([413, 422].contains(response.statusCode) && screenshot != null)
      throw const FeedbackFailure('imageInvalid');
    if (response.statusCode != 202) return false;
    final data = jsonDecode(response.body);
    return data is Map && data['status'] == 'accepted';
  }
}

class FeedbackFailure implements Exception {
  const FeedbackFailure(this.messageKey);
  final String messageKey;
}
