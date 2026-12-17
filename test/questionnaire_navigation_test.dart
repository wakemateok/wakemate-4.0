import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/config/questionnaire_links.dart';
import 'package:my_app/screens/questionnaire_page.dart';
import 'hospital_review_widget_test.dart' as qa;

void main() {
  test('each baseline and daily form stays in its own respondent flow', () {
    for (final entry in QuestionnaireLinks.fallback.allEntries) {
      final form = questionnaireUri(entry.url)!;
      expect(form.queryParameters['embedded'], 'true');
      expect(
        allowsFormNavigation(form, form.resolve('formResponse').toString()),
        isTrue,
      );
      expect(
        allowsFormNavigation(
          form,
          form.resolve('../other/viewform').toString(),
        ),
        isFalse,
      );
      expect(
        allowsFormNavigation(form, 'https://accounts.google.com/'),
        isFalse,
      );
    }
    for (final input in [
      'https://docs.google.com.example.com/forms/d/e/x/viewform',
      'http://docs.google.com/forms/d/e/x/viewform',
      'mailto:test@example.com',
      'https://docs.google.com/forms/d/e/x/edit',
    ]) {
      expect(questionnaireUri(input), isNull);
    }
  });

  testWidgets(
    'in-app form returns to the originating page only after confirmation',
    (tester) async {
      await tester.pumpWidget(
        qa.app(
          Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => QuestionnairePage.open(
                          context,
                          QuestionnaireLinks.fallback.chineseDailyUrl,
                          'Survey',
                        ),
                    child: const Text('Start'),
                  ),
                ),
          ),
          const Locale('en'),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(find.byType(QuestionnairePage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(QuestionnairePage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Back'));
      await tester.pumpAndSettle();
      expect(find.text('Start'), findsOneWidget);
    },
  );
}
