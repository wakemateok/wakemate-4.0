import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/data/coffee_sticks.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/screens/CaffeineLogPage.dart';
import 'package:my_app/screens/drink_match_page.dart';
import 'package:my_app/utils/coffee_stick_labels.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hospital_review_widget_test.dart' as qa;

void main() {
  test('manual amount removes only conflicting generated sachet counts', () {
    final g7 = coffeeSticks.singleWhere((e) => e.id == 'g7-3in1-16');
    final zh = lookupAppLocalizations(const Locale('zh', 'TW'));
    final original = stickLogLabel(g7, 2, zh);
    for (final lang in AppLocalizations.supportedLocales.map(
      lookupAppLocalizations,
    )) {
      expect(stickNameForAmount(original, 80, lang), original);
      final edited = stickNameForAmount(original, 40, lang);
      expect(edited, original.split(' · ').first);
      final bare = localizedStickHistory(edited, lang);
      expect(bare, contains(g7.name(lang.localeName)));
      expect(localizedStickHistory(original, lang, amount: 40), bare);
      expect(
        stickNameForAmount('$original (custom)', 40, lang),
        '$original (custom)',
      );
    }
  });
  test(
    'catalog history follows the current language without rewriting custom names',
    () {
      final languages =
          AppLocalizations.supportedLocales
              .map(lookupAppLocalizations)
              .toList();
      for (final item in coffeeSticks) {
        for (final source in languages) {
          for (final amount in [0.5, 2.0]) {
            final original = stickLogLabel(item, amount, source);
            for (final language in languages) {
              expect(
                localizedStickHistory(original, language),
                stickLogLabel(item, amount, language),
              );
            }
            expect(localizedStickHistory('$original (custom)', source), isNull);
          }
        }
      }
    },
  );

  final g7 = coffeeSticks.singleWhere((s) => s.id == 'g7-3in1-16');
  test(
    'each SKU has its own label and searchable names, without whole-stick rounding',
    () {
      expect(coffeeSticks.length, greaterThanOrEqualTo(15));
      expect(
        recommendationSticks.map((s) => s.id).toSet().length,
        recommendationSticks.length,
      );
      for (final s in recommendationSticks) {
        expect(s.sourceUrl, startsWith('https://'));
        expect(s.grams, greaterThan(0));
        if (s.studyYear == null) {
          expect(s.packSize, greaterThan(0));
          expect(coffeeSticks, contains(s));
        } else {
          expect(s.packSize, isNull);
          expect(coffeeSticks, isNot(contains(s)));
        }
        for (final locale in ['zh_TW', 'zh', 'id', 'en']) {
          expect(s.matches(s.name(locale)), isTrue);
        }
        for (final mg in [25.0, 50.0, 75.0, 125.0, 500.0]) {
          expect(s.sticksFor(mg)! * s.mg, closeTo(mg, .000001));
        }
        for (final mg in [0.0, -1.0, double.nan, double.infinity, 501.0]) {
          expect(s.sticksFor(mg), isNull);
        }
      }
      expect(g7.sticksFor(50), 1.25);
      expect(stickNumber(coffeeSticks.first.sticksFor(50)!, 'zh_TW'), '1.36');
      expect(stickNumber(50 / 120, 'id'), '0,42');
      expect(CoffeeStick.parseActual('0,5'), .5);
      for (final value in [
        '',
        '0',
        '-1',
        'NaN',
        '1e3',
        '1.2.5',
        '.0001',
        'Infinity',
      ]) {
        expect(CoffeeStick.parseActual(value), isNull);
      }
    },
  );

  test('only the two matching Indonesian samples are added for comparison', () {
    final samples = recommendationSticks.where((s) => s.studyYear != null);
    expect(
      samples.map((s) => (s.id, s.grams, s.mg, s.studyYear)),
      unorderedEquals([
        ('luwak-white-original-20', 20, 40.13, 2018),
        ('indocafe-cappuccino-25', 25, 108, 2010),
      ]),
    );
    expect(
      samples.singleWhere((s) => s.matches('White Coffee')).matches('Koffie'),
      isTrue,
    );
    expect(samples.any((s) => s.matches('Torabika')), isFalse);
  });

  for (final (locale, specs, luwak, indocafe) in [
    (
      const Locale('zh', 'TW'),
      '20 g · 每包約 40.13 mg（2018 年研究）',
      '約 2.49 包 · 僅供參考',
      '約 0.93 包 · 僅供參考',
    ),
    (
      const Locale('zh'),
      '20 g · 每包约 40.13 mg（2018 年研究）',
      '约 2.49 包 · 仅供参考',
      '约 0.93 包 · 仅供参考',
    ),
    (
      const Locale('id'),
      '20 g · sekitar 40,13 mg/saset (studi 2018)',
      '≈ 2,49 saset · hanya perkiraan',
      '≈ 0,93 saset · hanya perkiraan',
    ),
    (
      const Locale('en'),
      '20 g · ~40.13 mg/sachet (2018 study)',
      '≈ 2.49 sachets · estimate only',
      '≈ 0.93 sachets · estimate only',
    ),
  ]) {
    testWidgets(
      'Indonesian samples are searchable and reference only: $locale',
      (tester) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          qa.app(
            DrinkMatchPage(
              userId: 'test',
              targetMg: 100,
              recommendedAt: DateTime(2035, 11, 6, 17),
            ),
            locale,
            scale: 1.3,
          ),
        );
        await tester.pumpAndSettle();
        final search = find.byKey(const ValueKey('stick-search'));
        await tester.enterText(search, 'luwak');
        await tester.pumpAndSettle();
        expect(find.text(specs), findsNothing);
        final details = find.byType(ExpansionTile);
        await tester.ensureVisible(details);
        await tester.pumpAndSettle();
        await tester.tap(details);
        await tester.pumpAndSettle();
        expect(find.text(specs), findsOneWidget);
        expect(find.text(luwak), findsOneWidget);
        expect(find.byIcon(Icons.edit_note), findsNothing);
        await tester.enterText(search, 'CAPPUCCINO');
        await tester.pumpAndSettle();
        expect(find.textContaining('Indocafe'), findsOneWidget);
        expect(find.textContaining('108 mg'), findsOneWidget);
        expect(find.textContaining('2010'), findsNothing);
        await tester.ensureVisible(details);
        await tester.pumpAndSettle();
        await tester.tap(details);
        await tester.pumpAndSettle();
        expect(find.textContaining('2010'), findsOneWidget);
        expect(find.text(indocafe), findsOneWidget);
        expect(find.text(luwak), findsNothing);
        expect(find.byIcon(Icons.edit_note), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'search selects the correct SKU but not the suggested amount or time',
    (tester) async {
      await tester.pumpWidget(
        qa.app(
          DrinkMatchPage(
            userId: 'test',
            targetMg: 50,
            recommendedAt: DateTime(2035, 11, 6, 17),
          ),
          const Locale('zh', 'TW'),
          scale: 1,
        ),
      );
      await tester.pumpAndSettle();
      final search = find.byKey(const ValueKey('stick-search'));
      await tester.enterText(search, 'no such coffee');
      await tester.pumpAndSettle();
      expect(find.text('沒找到這款條裝咖啡。'), findsOneWidget);
      await tester.enterText(search, 'g7');
      await tester.pumpAndSettle();
      expect(find.text('約 1.25 條'), findsOneWidget);
      final action = find.byKey(ValueKey('stick-log-${g7.id}'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
      final screen = tester.widget<CaffeineLogPage>(
        find.byType(CaffeineLogPage),
      );
      expect(screen.initialStick, g7);
      expect(screen.selectedDate.year, isNot(2035));
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('stick-quantity')))
            .controller!
            .text,
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'only explicit save logs actual servings; invalid quantities never post',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final calls = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        qa.app(
          CaffeineLogPage(
            userId: 'test',
            selectedDate: DateTime(2026, 11, 6),
            initialStick: g7,
            initialTimestamp: DateTime(2026, 11, 6, 12, 30),
            client: MockClient((request) async {
              calls.add(jsonDecode(request.body) as Map<String, dynamic>);
              return http.Response('{}', 200);
            }),
          ),
          const Locale('zh', 'TW'),
          scale: 1,
        ),
      );
      final qty = find.byKey(const ValueKey('stick-quantity'));
      final save = find.byKey(const ValueKey('caffeine-save'));
      Future<void> saveNow() async {
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();
      }

      for (final input in ['', '12.51', '-1', '1e3']) {
        await tester.ensureVisible(qty);
        await tester.enterText(qty, input);
        await saveNow();
        expect(calls, isEmpty);
        expect(find.byType(SnackBar), findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(qty);
      await tester.enterText(qty, '0.5');
      await tester.pumpAndSettle();
      expect(find.text('20 mg'), findsOneWidget);
      expect(calls, isEmpty);
      await saveNow();
      expect(calls.single['caffeine_amount'], 20);
      expect(calls.single['drink_name'], contains('0.5 條'));
      expect(calls.single['taking_timestamp'], '2026-11-06T04:30:00.000Z');
      expect(tester.takeException(), isNull);
    },
  );
}
