import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/screens/alertness_test.dart';
import 'package:my_app/utils/review_text.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  const target = ValueKey('alertness-response-target');

  Future<void> openTest(
    WidgetTester tester, {
    required bool pvtb,
    http.Client? client,
    Locale locale = const Locale('en'),
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale),
                padding: const EdgeInsets.only(bottom: 48),
                viewPadding: const EdgeInsets.only(bottom: 48),
              ),
              child: child!,
            ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder:
              (context) => Scaffold(
                body: ElevatedButton(
                  onPressed:
                      () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder:
                              (_) =>
                                  pvtb
                                      ? AlertnessTestPage.pvtb(
                                        userId: 'test-user',
                                        client: client,
                                      )
                                      : AlertnessTestPage(
                                        userId: 'test-user',
                                        client: client,
                                      ),
                        ),
                      ),
                  child: const Text('Open test'),
                ),
              ),
        ),
      ),
    );
    await tester.tap(find.text('Open test'));
    await tester.pumpAndSettle();
    if (pvtb) {
      final next = find.byKey(const ValueKey('pvt-guide-continue'));
      for (var i = 0; i < 2 && next.evaluate().isNotEmpty; i++) {
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
    }
    await tester.ensureVisible(find.byKey(const ValueKey('alertness-start')));
    await tester.tap(find.byKey(const ValueKey('alertness-start')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(target));
  }

  Future<void> waitForStimulus(WidgetTester tester) async {
    final l10n =
        AppLocalizations.of(tester.element(find.byType(AlertnessTestPage)))!;
    for (var i = 0; i < 100; i++) {
      if (find.text(l10n.alertnessTapNow).evaluate().isNotEmpty) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    fail('Stimulus did not appear');
  }

  for (final status in [null, 400, 422]) {
    testWidgets(
      'PVT-B: ${status ?? "slow mean"} offers a fresh test instead of resending',
      (tester) async {
        var requests = 0;
        await openTest(
          tester,
          pvtb: true,
          client: MockClient((request) async {
            requests++;
            return http.Response('invalid', status ?? 200);
          }),
        );
        await waitForStimulus(tester);
        await tester.runAsync(
          () => Future<void>.delayed(
            Duration(milliseconds: status == null ? 3200 : 250),
          ),
        );
        await tester.tap(find.byKey(target));
        await tester.pump(const Duration(minutes: 3));
        await tester.pumpAndSettle();
        final save = find.byKey(const ValueKey('alertness-save-result'));
        if (status != null) {
          tester
              .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
              .onChanged!(5);
          await tester.pump();
          await tester.tap(save);
          await tester.pumpAndSettle();
        } else {
          expect(find.textContaining('3 seconds'), findsOneWidget);
        }
        expect(
          find.byKey(const ValueKey('alertness-invalid-result')),
          findsOneWidget,
        );
        expect(save, findsNothing);
        if (status == 400) {
          await tester.tap(find.text('Leave'));
          await tester.pumpAndSettle();
          expect(find.text('Open test'), findsOneWidget);
        } else {
          await tester.tap(find.byKey(const ValueKey('alertness-retest')));
          await tester.pump();
          expect(find.byKey(target), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
        }
        expect(requests, status == null ? 0 : 1);
      },
    );
  }

  for (final pvtb in [false, true]) {
    testWidgets(
      '${pvtb ? 'PVT-B' : 'brief'}: early press is detected on down and release is not a response',
      (tester) async {
        await openTest(tester, pvtb: pvtb);
        final l10n =
            AppLocalizations.of(
              tester.element(find.byType(AlertnessTestPage)),
            )!;
        final held = await tester.startGesture(
          tester.getCenter(find.byKey(target)),
        );
        await tester.pump();
        expect(find.text(l10n.alertnessTooEarly), findsWidgets);
        await waitForStimulus(tester);
        await held.up();
        await tester.pump();
        expect(find.text(l10n.alertnessTapNow), findsWidgets);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final language in ['zh', 'en', 'id']) {
    testWidgets(
      '$language test feedback and KSS fit large text above navigation area',
      (tester) async {
        await openTest(
          tester,
          pvtb: true,
          locale: Locale(language),
          scale: 1.5,
        );
        await tester.pump(const Duration(minutes: 3));
        await tester.pumpAndSettle();
        tester.view.physicalSize = const Size(320, 640);
        tester
            .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
            .onChanged!(8);
        await tester.pumpAndSettle();
        expect(find.text(reviewText('feedback', language)), findsOneWidget);
        expect(find.text(reviewText('sleepyAdvice', language)), findsOneWidget);
        final save = find.byKey(const ValueKey('alertness-save-result'));
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        expect(tester.getBottomRight(save).dy, lessThanOrEqualTo(592));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('PVT-B interrupted in background requires a fresh test', (
    tester,
  ) async {
    final posts = <http.Request>[];
    await openTest(
      tester,
      pvtb: true,
      client: MockClient((request) async {
        posts.add(request);
        return http.Response('{}', 200);
      }),
    );
    await waitForStimulus(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 220)),
    );
    await tester.tap(find.byKey(target));
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 181));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('alertness-interrupted')), findsOneWidget);
    expect(find.byKey(const ValueKey('alertness-save-result')), findsNothing);
    expect(posts, isEmpty);
    final start = find.byKey(const ValueKey('alertness-start'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    expect(find.byKey(const ValueKey('alertness-interrupted')), findsNothing);
    await waitForStimulus(tester);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'PVT result stays open on failure, prevents double submit, and retries one timestamp',
    (tester) async {
      final bodies = <Map<String, dynamic>>[];
      final successfulReply = Completer<http.Response>();
      final client = MockClient((request) {
        bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
        return bodies.length == 1
            ? Future.value(http.Response('unavailable', 503))
            : successfulReply.future;
      });
      await openTest(tester, pvtb: true, client: client);
      await waitForStimulus(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.tap(find.byKey(target));
      await tester.pump(const Duration(minutes: 3));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Your test summary'), findsOneWidget);
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .onChanged!(8);
      await tester.pump();
      expect(
        find.textContaining('Rest first and avoid driving'),
        findsOneWidget,
      );
      final save = find.byKey(const ValueKey('alertness-save-result'));
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(bodies.length, 1);
      await tester.tap(find.text('Discard result'));
      await tester.pumpAndSettle();
      expect(find.text('Discard this result?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(320, 640);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pump();
      expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(bodies.length, 2);
      expect(bodies[0]['test_at'], bodies[1]['test_at']);
      expect(bodies[0]['valid_responses'], 1);
      expect(bodies[0]['interrupted'], false);
      expect(bodies[0]['mean_rt'], greaterThanOrEqualTo(100));
      successfulReply.complete(http.Response('{"status":"success"}', 200));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Open test'), findsOneWidget);
    },
  );

  for (final fault in [
    'matched',
    'absent',
    'owner',
    'time',
    'score',
    'rt',
    'offline',
  ]) {
    testWidgets('PVT-B checks a failed save against the exact record: $fault', (
      tester,
    ) async {
      final requests = <String>[];
      late Map<String, dynamic> data;
      final client = MockClient((request) async {
        requests.add(request.method);
        if (request.method == 'POST') {
          data = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response('Server Error', 500);
        }
        expect(request.url.queryParameters['user_id'], 'test-user');
        if (fault == 'offline') throw http.ClientException('offline');
        final row = {
          ...data,
          if (fault == 'owner') 'user_id': 'someone-else',
          if (fault == 'time') 'test_at': '2010-01-01T12:00:00Z',
          if (fault == 'score') 'kss_level': 5,
          if (fault == 'rt') 'mean_rt': 0,
        };
        return http.Response(jsonEncode(fault == 'absent' ? [] : [row]), 200);
      });
      await openTest(tester, pvtb: true, client: client);
      await waitForStimulus(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.tap(find.byKey(target));
      await tester.pump(const Duration(minutes: 3));
      await tester.pumpAndSettle();
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .onChanged!(4);
      await tester.pump();
      final save = find.byKey(const ValueKey('alertness-save-result'));
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(requests, ['POST', 'GET']);
      expect(find.textContaining(RegExp(r'\b500\b(?! ms)')), findsNothing);
      if (fault == 'matched') {
        expect(save, findsNothing);
        expect(find.textContaining('Test saved.'), findsOneWidget);
      } else {
        expect(save, findsOneWidget);
        expect(find.textContaining('Saving is not confirmed'), findsOneWidget);
      }
    });
  }

  testWidgets('no valid response is not uploaded as a zero measurement', (
    tester,
  ) async {
    var submitted = false;
    await openTest(
      tester,
      pvtb: true,
      client: MockClient((request) async {
        submitted = true;
        return http.Response('{"status":"success"}', 200);
      }),
    );
    await tester.pump(const Duration(minutes: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('alertness-save-result')));
    await tester.pumpAndSettle();
    expect(submitted, isFalse);
    expect(find.text('Open test'), findsOneWidget);
  });
}
