import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:my_app/api/home_data.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/config/app_release.dart';
import 'package:my_app/config/first_login_guide.dart';
import 'package:my_app/screens/home_page.dart';
import 'package:my_app/screens/study_privacy_page.dart';
import 'package:my_app/services/feedback_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hospital_review_widget_test.dart' as qa;

void main() {
  setUpAll(() => initializeDateFormatting());
  setUp(() => SharedPreferences.setMockInitialValues({}));
  HomeSnapshot empty() => HomeSnapshot(
    sleeps: [],
    wakes: [],
    intakes: [],
    recommendations: [],
    hasProfile: false,
  );
  Widget home(HomeSnapshot snapshot, {String owner = 'a'}) => qa.app(
    HomePage(
      key: ValueKey(owner),
      userId: owner,
      repository: qa.FixtureHomeRepository(snapshot),
      showQuestionnaireReminder: false,
      showStudyPrompts: true,
    ),
    const Locale('zh', 'TW'),
    scale: 1.3,
  );

  testWidgets(
    'four tour targets are reachable, saved once per account, no extra missing-sleep prompt after logging',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(340, 680);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(home(qa.fixture()));
      await t.pumpAndSettle();
      final quick = find.byKey(const ValueKey('quick-add-guide'));
      expect(quick, findsOneWidget);
      expect(find.text('首頁導覽  1/4'), findsNothing);
      await t.tap(find.text('略過'));
      await t.pumpAndSettle();
      expect(quick, findsNothing);
      t.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await t.pumpAndSettle();
      final replay = find.byIcon(Icons.checklist_outlined);
      await t.ensureVisible(replay);
      await t.pumpAndSettle();
      await t.tap(replay);
      await t.pumpAndSettle();
      for (var i = 1; i <= 4; i++) {
        expect(find.text('首頁導覽  $i/4').hitTestable(), findsOneWidget);
        final control = find.text(i == 4 ? '完成' : '下一步');
        expect(control.hitTestable(), findsOneWidget);
        await t.tap(control);
        await t.pumpAndSettle();
      }
      expect(find.byType(AlertDialog), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList(homeTourAccountsKey), ['a']);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(home(qa.fixture()));
      await t.pumpAndSettle();
      expect(quick, findsNothing);
      await t.pumpWidget(home(qa.fixture(), owner: 'b'));
      await t.pumpAndSettle();
      expect(quick, findsOneWidget);
    },
    skip: AppRelease.protocol != 'pvtb',
  );

  testWidgets(
    'tour precedes sleep prompt; later does not loop, next open shows it again',
    (t) async {
      await t.pumpWidget(home(empty()));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await t.tap(find.text('略過'));
      await t.pumpAndSettle();
      expect(find.text('昨晚的睡眠還沒記'), findsOneWidget);
      await t.tap(find.text('下次再提醒'));
      await t.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(home(empty()));
      await t.pumpAndSettle();
      await t.tap(find.text('現在填'));
      await t.pumpAndSettle();
      expect(find.byType(TextField), findsNWidgets(2));
    },
    skip: AppRelease.protocol != 'pvtb',
  );

  testWidgets(
    'Indonesian privacy page fits a narrow phone and shows a real contact',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(qa.app(const StudyPrivacyPage(), const Locale('id')));
      await t.pumpAndSettle();
      expect(find.text('Tanya jawab privasi'), findsOneWidget);
      await t.scrollUntilVisible(find.text(FeedbackDraft.recipient), 180);
      expect(find.text(FeedbackDraft.recipient), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  test('seven-day message uses actual consecutive Taipei log dates', () {
    final today = DateTime(2026, 12, 3);
    final rows = List.generate(
      7,
      (i) => {
        'taking_timestamp': taipeiInputToUtcIso(
          '${dayKey(today.subtract(Duration(days: i)))} 00:05',
        ),
        'caffeine_amount': 1,
      },
    );
    HomeSnapshot make() => HomeSnapshot(
      sleeps: [],
      wakes: [],
      intakes: rows,
      recommendations: [],
      hasProfile: true,
    );
    expect(make().hasSevenDayLogStreak(today), isTrue);
    rows.removeAt(3);
    rows.add(rows.first);
    expect(make().hasSevenDayLogStreak(today), isFalse);
  });
}
