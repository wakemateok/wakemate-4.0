import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/config/first_login_guide.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/screens/first_login_guide.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget app(
  String owner, {
  Locale locale = const Locale('zh', 'TW'),
  double scale = 1,
  bool reduce = false,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder:
        (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduce,
            padding: const EdgeInsets.only(bottom: 64),
          ),
          child: child!,
        ),
    home: FirstLoginGuideGate(
      key: ValueKey(owner),
      userId: owner,
      child: const Scaffold(body: Text('home-marker')),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('swipe both ways, navigate all four cards and finish once', (
    t,
  ) async {
    await t.pumpWidget(app('a'));
    await t.pumpAndSettle();
    final pages = find.byType(PageView);
    double? page() => t.widget<PageView>(pages).controller!.page;
    expect(page(), 0);
    await t.drag(pages, const Offset(-560, 0));
    await t.pumpAndSettle();
    expect(page(), 1);
    expect(find.text('不只咖啡，茶也可以記').hitTestable(), findsOneWidget);
    await t.drag(pages, const Offset(560, 0));
    await t.pumpAndSettle();
    expect(page(), 0);
    for (var i = 1; i <= 3; i++) {
      await t.tap(find.text('下一張'));
      await t.pumpAndSettle();
      expect(page(), i);
    }
    await t.tap(find.text('開始使用 WakeMate'));
    await t.pumpAndSettle();
    expect(find.text('home-marker'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(app('a'));
    await t.pumpAndSettle();
    expect(find.text('home-marker'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getStringList(
        firstLoginGuideAccountsKey,
      ),
      ['a'],
    );
  });

  testWidgets('skip is per account; stopping partway is not completion', (
    t,
  ) async {
    await t.pumpWidget(app('a'));
    await t.pumpAndSettle();
    await t.tap(find.text('略過'));
    await t.pumpAndSettle();
    expect(find.text('home-marker'), findsOneWidget);
    await t.pumpWidget(app('b'));
    await t.pumpAndSettle();
    await t.tap(find.text('下一張'));
    await t.pumpAndSettle();
    await t.pumpWidget(app('a'));
    await t.pumpAndSettle();
    expect(find.text('home-marker'), findsOneWidget);
    await t.pumpWidget(app('b'));
    await t.pumpAndSettle();
    expect(t.widget<PageView>(find.byType(PageView)).controller!.page, 0);
    expect(find.text('想提神，又怕睡不好？').hitTestable(), findsOneWidget);
  });

  testWidgets('Indonesian on a small phone, large text and reduced motion', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      app('b', locale: const Locale('id'), scale: 1.6, reduce: true),
    );
    await t.pumpAndSettle();
    expect(find.text('Lewati'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await t.tap(find.text('Berikutnya'));
      await t.pump();
    }
    final finish = find.text('Mulai pakai WakeMate');
    expect(t.getBottomRight(finish).dy, lessThan(568 - 64));
    await t.tap(finish);
    await t.pumpAndSettle();
    expect(find.text('home-marker'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
