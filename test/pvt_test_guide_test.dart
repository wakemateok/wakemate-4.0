import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/config/first_login_guide.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/screens/alertness_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hospital_review_widget_test.dart' as qa;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (const bool.fromEnvironment('WAKEMATE_CAPTURE_QA')) {
      for (final entry
          in {
            'ReviewQA': 'C:/Windows/Fonts/msjh.ttc',
            'MaterialIcons':
                'C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          }.entries) {
        final loader = FontLoader(entry.key);
        loader.addFont(
          File(entry.value).readAsBytes().then(ByteData.sublistView),
        );
        await loader.load();
      }
    }
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  final next = find.byKey(const ValueKey('pvt-guide-continue'));
  final start = find.byKey(const ValueKey('alertness-start'));
  final review = find.byKey(const ValueKey('pvt-guide-review'));
  final target = find.byKey(const ValueKey('alertness-response-target'));
  const zh = Locale('zh', 'TW');

  Future<void> open(
    WidgetTester tester, {
    String user = 'a',
    Locale locale = zh,
    Size size = const Size(390, 800),
    double scale = 1,
    bool reduced = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      qa.app(
        Builder(
          builder:
              (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduced),
                child: AlertnessTestPage.pvtb(userId: user),
              ),
        ),
        locale,
        scale: scale,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> advance(WidgetTester tester) async {
    expect(next.hitTestable(), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'the demo changes color but never runs a trial; swipe back and review',
    (tester) async {
      await open(tester);
      expect(find.text('三分鐘清醒度測試'), findsOneWidget);
      expect(start, findsNothing);
      expect(target, findsNothing);
      await tester.ensureVisible(find.text('測試內容與建議時間'));
      await tester.tap(find.text('測試內容與建議時間'));
      await tester.pumpAndSettle();
      expect(find.textContaining('500 毫秒'), findsOneWidget);
      expect(find.textContaining('30 到 60'), findsOneWidget);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 320));
      expect(find.byIcon(Icons.hourglass_empty_rounded), findsNWidgets(2));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.byIcon(Icons.touch_app), findsOneWidget);
      await tester.tap(find.byIcon(Icons.touch_app));
      await tester.pump(const Duration(minutes: 4));
      expect(target, findsNothing);
      expect(start, findsNothing);
      await tester.drag(find.byType(PageView), const Offset(320, 0));
      await tester.pumpAndSettle();
      expect(find.text('三分鐘清醒度測試'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.drag(find.byType(PageView), const Offset(-320, 0));
        await tester.pumpAndSettle();
      }
      expect(start.hitTestable(), findsOneWidget);
      expect(target, findsNothing);
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.pumpAndSettle();
      expect(find.text('三分鐘清醒度測試'), findsOneWidget);
      expect(start, findsNothing);
    },
  );

  testWidgets('only Start remembers the guide and only for this account', (
    tester,
  ) async {
    await open(tester);
    await advance(tester);
    await advance(tester);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(pvtGuideAccountsKey), isFalse);
    await open(tester);
    await advance(tester);
    await advance(tester);
    await tester.tap(start);
    await tester.pump();
    expect(target, findsOneWidget);
    expect(prefs.getStringList(pvtGuideAccountsKey), ['a']);
    await open(tester);
    expect(start, findsOneWidget);
    expect(target, findsNothing);
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(next, findsOneWidget);
    await open(tester, user: 'b');
    expect(find.text('三分鐘清醒度測試'), findsOneWidget);
    expect(start, findsNothing);
  });

  testWidgets(
    'tapping again while sliding into Ready does not start the test',
    (tester) async {
      await open(tester);
      await advance(tester);
      await tester.tap(next);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 170));
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(target, findsNothing);
      expect(start, findsOneWidget);
    },
  );

  testWidgets('reduced motion shows both colors without waiting', (
    tester,
  ) async {
    await open(tester, reduced: true);
    await tester.tap(next);
    await tester.pump();
    expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
    expect(find.byIcon(Icons.touch_app), findsOneWidget);
    expect(target, findsNothing);
    await tester.tap(next);
    await tester.pump();
    expect(start, findsOneWidget);
  });

  for (final (locale, width, height, scale) in [
    (zh, 390.0, 800.0, 1.0),
    (zh, 320.0, 600.0, 1.6),
    (const Locale('zh'), 320.0, 600.0, 1.5),
    (const Locale('en'), 320.0, 600.0, 1.5),
    (const Locale('id'), 320.0, 600.0, 1.5),
  ]) {
    testWidgets(
      'guide actions stay visible at $locale $width x $height scale $scale',
      (tester) async {
        await open(
          tester,
          locale: locale,
          size: Size(width, height),
          scale: scale,
        );
        final l =
            AppLocalizations.of(
              tester.element(find.byType(AlertnessTestPage)),
            )!;
        final titles = [l.pvtbAlertnessTest, l.pvtGuideTap, l.pvtGuideReady];
        for (var i = 0; i < 3; i++) {
          if (i > 0) await advance(tester);
          expect(tester.takeException(), isNull);
          expect(find.text(titles[i]), findsOneWidget);
          final cta = i < 2 ? next : start;
          expect(cta.hitTestable(), findsOneWidget);
          expect(tester.getBottomRight(cta).dy, lessThanOrEqualTo(height - 48));
          expect(target, findsNothing);
          await qa.screenshot(
            tester,
            'pvt-1232-$locale-${width.toInt()}-${i + 1}',
          );
        }
        await tester.ensureVisible(review);
        await tester.pumpAndSettle();
        expect(review.hitTestable(), findsOneWidget);
        expect(start.hitTestable(), findsOneWidget);
      },
    );
  }
}
