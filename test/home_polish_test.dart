import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/config/app_release.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/screens/CaffeineHistory.dart';
import 'package:my_app/screens/CaffeineLogPage.dart';
import 'package:my_app/screens/CaffeineRecommendationPage.dart';
import 'package:my_app/screens/drink_match_page.dart';
import 'package:my_app/screens/first_login_guide.dart';
import 'package:my_app/screens/home_page.dart';
import 'package:my_app/utils/review_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

import 'hospital_review_widget_test.dart' as qa;
import 'recommendation_actions_test.dart' show DelayedRepository;

void main() {
  if (AppRelease.protocol != 'pvtb') return;
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting();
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

  setUp(
    () =>
        SharedPreferences.setMockInitialValues({'home_guide_seen_owner': true}),
  );
  const zh = Locale('zh', 'TW');
  final l = lookupAppLocalizations(zh);
  final generate = find.byKey(const ValueKey('home-generate-recommendation'));

  Future<void> open(
    WidgetTester t,
    Widget page, {
    double width = 390,
    bool reduced = false,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, width == 320 ? 640 : 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    if (reduced) {
      t.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        t.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    await t.pumpWidget(qa.app(page, zh, scale: width == 320 ? 1.5 : 1));
    await t.pumpAndSettle();
  }

  HomePage home(DelayedRepository repo) => HomePage(
    userId: 'owner',
    repository: repo,
    showQuestionnaireReminder: false,
  );

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'home keeps the action anchored and never shows stale doses on retry $width',
      (t) async {
        final repo = DelayedRepository(qa.fixture());
        await open(t, home(repo), width: width);
        expect(find.text(l.addRecord).hitTestable(), findsOneWidget);
        final calendar = find.byType(TableCalendar<dynamic>);
        expect(
          t.widget<TableCalendar<dynamic>>(calendar).calendarFormat,
          CalendarFormat.week,
        );
        await qa.screenshot(t, 'wm34-home-$width');
        for (final label in [l.calendarMonth, l.calendarWeek]) {
          await t.tap(find.text(label));
          await t.pumpAndSettle();
          expect(
            t.widget<TableCalendar<dynamic>>(calendar).calendarFormat,
            label == l.calendarMonth
                ? CalendarFormat.month
                : CalendarFormat.week,
          );
          expect(repo.loads, 1);
        }
        final dose = find.text('18:00 · 75 mg');
        final view = find.text(reviewText('viewDrinks', 'zh'));
        await t.drag(find.byType(ListView).first, const Offset(0, -2000));
        await t.pumpAndSettle();
        await t.ensureVisible(generate);
        await t.pumpAndSettle();
        final y = t.getTopLeft(generate).dy;
        await qa.screenshot(t, 'wm34-result-$width');
        await t.tap(generate);
        await t.pump();
        await t.pump(const Duration(milliseconds: 350));
        expect(find.text(l.calculatingRecommendation), findsOneWidget);
        expect(dose, findsNothing);
        expect(view, findsNothing);
        expect(t.getTopLeft(generate).dy, closeTo(y, 1));
        await qa.screenshot(t, 'wm34-loading-$width');
        repo.pending!.completeError(StateError('offline'));
        await t.pumpAndSettle();
        expect(dose, findsNothing);
        expect(t.getTopLeft(generate).dy, closeTo(y, 1));
        final retry = find.byKey(const ValueKey('retry-recommendation'));
        await qa.screenshot(t, 'wm34-error-$width');
        await t.ensureVisible(retry);
        await t.pumpAndSettle();
        await t.tap(retry);
        await t.pump();
        expect(repo.loads, 3);
        expect(repo.lastRecalculate, isTrue);
        repo.pending!.complete(repo.snapshot);
        await t.pumpAndSettle();
        expect(dose, findsOneWidget);
        expect(view.hitTestable(), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }

  for (final reduced in [false, true]) {
    testWidgets(
      'entry page never shares a frame with the sheet, reduced=$reduced',
      (t) async {
        await open(t, home(DelayedRepository(qa.fixture())), reduced: reduced);
        await t.tap(find.text(l.addRecord));
        await t.pumpAndSettle();
        await t.tap(find.text(l.addCaffeineRecord));
        for (var frame = 0; frame < 24; frame++) {
          await t.pump(const Duration(milliseconds: 16));
          final visible =
              find
                  .byType(CaffeineLogPage, skipOffstage: false)
                  .evaluate()
                  .isNotEmpty;
          if (visible) {
            expect(find.byType(BottomSheet, skipOffstage: false), findsNothing);
          }
          if (reduced && frame == 3) expect(visible, isTrue);
        }
        await t.pumpAndSettle();
        expect(find.byType(CaffeineLogPage), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );

    testWidgets(
      'history shows progress immediately, starts once, reduced=$reduced',
      (t) async {
        final repo = DelayedRepository(qa.fixture());
        await open(
          t,
          CaffeineHistoryPage(
            userId: 'owner',
            selectedDate: taipeiNow(),
            repository: repo,
            confirmedEntries: repo.snapshot.recommendations,
          ),
          reduced: reduced,
        );
        final button = find.text(l.calculateAgain);
        await t.ensureVisible(button);
        await t.pumpAndSettle();
        final position = t.getCenter(button);
        await t.tapAt(position);
        await t.tapAt(position);
        await t.pump();
        await t.pump();
        expect(repo.loads, 1);
        final progress = find.text(l.calculatingRecommendation);
        expect(progress.hitTestable(), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(CaffeineRecommendationPage),
            matching: find.byType(FadeTransition),
          ),
          findsNothing,
        );
        await qa.screenshot(t, 'wm34-history-loading');
        repo.pending!.complete(repo.snapshot);
        await t.pumpAndSettle();
        expect(find.byType(CaffeineHistoryPage), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('all welcome pages align their icons and titles', (t) async {
    await open(
      t,
      const FirstLoginGuideGate(
        key: ValueKey('owner'),
        userId: 'owner',
        child: SizedBox(),
      ),
    );
    final icons = [
      Icons.wb_twilight,
      Icons.coffee_outlined,
      Icons.fact_check_outlined,
      Icons.bedtime_outlined,
    ];
    final titles = [
      l.guideWelcomeTitle,
      l.guideDrinksTitle,
      l.guidePrivacyTitle,
      l.guideStartTitle,
    ];
    final iconY = t.getTopLeft(find.byIcon(icons.first)).dy;
    final titleY = t.getTopLeft(find.text(titles.first)).dy;
    for (var i = 0; i < 4; i++) {
      if (i > 0) {
        await t.tap(find.text(l.guideNext));
        await t.pumpAndSettle();
      }
      expect(t.getTopLeft(find.byIcon(icons[i])).dy, closeTo(iconY, 1));
      expect(t.getTopLeft(find.text(titles[i])).dy, closeTo(titleY, 1));
      await qa.screenshot(t, 'wm34-guide-$i');
    }
  });

  testWidgets(
    'stick and cup use the same explicit log action and collapsible sources',
    (t) async {
      await open(
        t,
        DrinkMatchPage(
          userId: 'owner',
          targetMg: 75,
          recommendedAt: taipeiNow(),
        ),
      );
      for (final type in ['sticks', 'cups']) {
        if (type == 'cups') {
          await t.tap(find.byKey(const ValueKey('cup-catalog')));
          await t.pumpAndSettle();
        }
        await qa.screenshot(t, 'wm34-$type');
        final source = find.textContaining(l.source);
        expect(source, findsNothing);
        final details = find.byType(ExpansionTile).first;
        await t.ensureVisible(details);
        await t.pumpAndSettle();
        await t.tap(details);
        await t.pumpAndSettle();
        expect(source, findsOneWidget);
        expect(find.text('記錄實際飲用量'), findsWidgets);
        expect(find.byType(CaffeineLogPage), findsNothing);
        await t.tap(details);
        await t.pumpAndSettle();
        await t.drag(find.byType(ListView), const Offset(0, 900));
        await t.pumpAndSettle();
      }
    },
  );
}
