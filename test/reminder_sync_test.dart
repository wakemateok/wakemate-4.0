import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:my_app/config/app_release.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hospital_review_widget_test.dart' as qa;

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_app/api/home_data.dart';
import 'package:my_app/screens/home_page.dart';
import 'package:my_app/screens/UserInputHistoryPage.dart';
import 'package:my_app/services/auth_service.dart';
import 'auth_security_test.dart' as fixtures;

// All sessions, HTTP and Android calls in this file are test doubles.
void main() {
  const zh = Locale('zh', 'TW');
  if (AppRelease.protocol != 'pvtb') return;
  setUpAll(() async {
    await initializeDateFormatting();
  });
  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Home preserves alarms on read errors and recovers partial schedule failures',
    (t) async {
      // The notification singleton serializes operations via futures. Keep the
      // fake clock alive for the whole session, with fresh data per scenario.
      Future<void> checkSync({String? failureCase}) async {
        SharedPreferences.setMockInitialValues({'home_guide_seen_owner': true});
        const channel = MethodChannel(
          'dexterous.com/flutter/local_notifications',
        );
        final binary =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

        AndroidFlutterLocalNotificationsPlugin.registerWith();

        FlutterSecureStorage.setMockInitialValues({});
        final pending = <int, Map<String, dynamic>>{};
        final cancelled = <int>[];
        int nativeShows = 0;
        var rejectAlarm = failureCase != null;
        var failedCalls = 0;
        var healthyCalls = 0;
        binary.setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'initialize':
            case 'areNotificationsEnabled':
            case 'requestNotificationsPermission':
              return true;
            case 'pendingNotificationRequests':
              return pending.values.toList();
            case 'zonedSchedule':
              final args = Map<String, dynamic>.from(call.arguments as Map);
              if (args['body'].toString().contains('75 mg')) {
                if (rejectAlarm) {
                  failedCalls++;
                  throw PlatformException(code: 'schedule_failed');
                }
              } else {
                healthyCalls++;
              }
              pending[args['id'] as int] = {
                'id': args['id'],
                'body': args['body'],
                'title': args['title'],
                'payload': args['payload'],
              };
              return null;
            case 'cancel':
              final id = call.arguments['id'] as int;
              if (pending.remove(id) != null) cancelled.add(id);
              return null;
            case 'show':
              nativeShows++;
              return null;
            default:
              return null;
          }
        });
        addTearDown(() {
          binary.setMockMethodCallHandler(channel, null);
        });
        final base = qa.fixture();
        final owner = fixtures.pair()['user']['user_id'] as String;
        var mode = 'live';
        var loads = 0;
        var calcs = 0;
        var historyGets = 0;
        final entry = {
          'recommended_caffeine_intake_timing':
              DateTime.now()
                  .toUtc()
                  .add(const Duration(hours: 3))
                  .toIso8601String(),
          'recommended_caffeine_amount': 75,
        };
        final other = {
          'recommended_caffeine_intake_timing':
              DateTime.now()
                  .toUtc()
                  .add(const Duration(hours: 5))
                  .toIso8601String(),
          'recommended_caffeine_amount': 50,
        };
        Future<http.Response> handle(
          http.Request r, {
          bool home = false,
        }) async {
          if (r.url.path == '/login/') {
            return fixtures.jsonResponse(fixtures.pair());
          }
          if (mode == 'offline')
            throw http.ClientException('simulated offline');
          if (r.method == 'POST' && r.url.path.contains('calculate')) {
            calcs++;
            return fixtures.jsonResponse({'status': 'ok'});
          }
          if (r.method != 'GET') throw StateError('unexpected mutation');
          if (!home) historyGets++;
          if (home && r.url.path.contains('users_sleep')) loads++;
          if (r.url.path == '/recommendations/') {
            if (mode == 'unavailable') {
              return http.Response('temporarily unavailable', 503);
            }
            if (mode == 'empty') return fixtures.jsonResponse([]);
          }
          final rows = switch (r.url.path) {
            '/users_sleep/' => base.sleeps,
            '/users_wake/' => base.wakes,
            '/users_intake/' => base.intakes,
            '/recommendations/' => [entry, if (failureCase != null) other],
            _ => <Map<String, dynamic>>[],
          };
          return fixtures.jsonResponse([
            for (final m in rows) {...m, 'user_id': owner},
          ]);
        }

        final repo = HomeRepository(
          client: MockClient((r) => handle(r, home: true)),
        );
        await http.runWithClient(() async {
          await AuthService.instance.login(
            'test@example.com',
            'test-only-fixture',
          );
          expect(AuthService.instance.userId, owner);
          await t.pumpWidget(
            qa.app(
              HomePage(
                userId: owner,
                repository: repo,
                showQuestionnaireReminder: false,
              ),
              zh,
              scale: 1,
            ),
          );
          await t.pumpAndSettle();
          await t.pump(const Duration(seconds: 1));
          expect(pending.length, 1);
          final initial = pending.keys.single;

          if (failureCase != null) {
            expect(failedCalls, 2);
            expect(healthyCalls, 1);
            final refresh = t.widget<RefreshIndicator>(
              find.byType(RefreshIndicator),
            );
            if (failureCase == 'persistent') {
              for (final seconds in [31, 61, 121, 240]) {
                await t.pump(Duration(seconds: seconds));
                await t.pumpAndSettle();
              }
              expect(failedCalls, 8);
              expect(healthyCalls, 1);
            }
            rejectAlarm = false;
            if (failureCase == 'withdrawn') mode = 'empty';
            if (failureCase == 'manual' || failureCase == 'persistent') {
              await refresh.onRefresh();
            } else {
              await t.pump(const Duration(seconds: 31));
            }
            await t.pumpAndSettle();
            if (failureCase == 'withdrawn') {
              expect(pending, isEmpty);
            } else {
              expect(pending, hasLength(2));
              expect(pending.containsKey(initial), isTrue);
              if (failureCase == 'automatic') expect(healthyCalls, 1);
            }
            final afterRecovery = loads;
            await t.pump(const Duration(minutes: 5));
            expect(loads, afterRecovery);
            expect(calcs, 0);
            expect(nativeShows, 0);
            await t.pumpWidget(const SizedBox.shrink());
            return;
          }

          {
            final l = AppLocalizations.of(t.element(find.byType(HomePage)))!;
            await press(t, find.text(l.inputHistory).first);
            expect(find.byType(UserInputHistoryPage), findsOneWidget);
            mode = 'offline';
            await press(t, find.byIcon(Icons.arrow_back).first);
            await t.pump(const Duration(seconds: 1));
            await t.pumpAndSettle();
            final kept = pending.containsKey(initial);
            debugPrint(
              'QA OFFLINE historyGets=$historyGets original=1 cancelled=${cancelled.length} afterBack=${pending.length} sameId=$kept',
            );
            mode = 'live';
            final observer =
                t.state(find.byType(HomePage)) as WidgetsBindingObserver;
            observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
            await t.pumpAndSettle();
            await t.pump(const Duration(seconds: 1));
            debugPrint(
              'QA ONLINE afterResume=${pending.length} sameId=${pending.containsKey(initial)} homeLoads=$loads calcs=$calcs',
            );
            expect(pending.length, 1);
            await press(t, find.text(l.inputHistory).first);
            await press(t, find.byIcon(Icons.arrow_back).first);
            await t.pump(const Duration(seconds: 1));
            debugPrint(
              'QA NORMAL historyGets=$historyGets calcs=$calcs shows=$nativeShows pending=${pending.length}',
            );
            expect(t.takeException(), isNull);
            expect(
              kept,
              isTrue,
              reason:
                  'No changes made. A read-only visit should preserve the previous alarm.',
            );

            expect(cancelled, isEmpty);
            expect(historyGets, greaterThan(0));
          }
          {
            final observer =
                t.state(find.byType(HomePage)) as WidgetsBindingObserver;
            final states = <String, int>{};
            for (final next in [
              'offline',
              'live',
              'unavailable',
              'live',
              'empty',
            ]) {
              mode = next;
              observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
              await t.pumpAndSettle();
              await t.pump(const Duration(seconds: 1));
              await t.pumpAndSettle();
              final prefs = await SharedPreferences.getInstance();
              final cached =
                  jsonDecode(
                        prefs.getString('caffeine_recommendations_$owner') ??
                            '[]',
                      )
                      as List;
              debugPrint(
                'QA resumed: $mode active=${pending.length} sameId=${pending.containsKey(initial)} cached=${cached.length} cancels=${cancelled.length} calls=$loads calcs=$calcs shows=$nativeShows extra=$historyGets',
              );
              states[mode] = pending.length;
              expect(cached.length, pending.length);
              if (mode == 'unavailable') {
                final before = loads;
                mode = 'live';
                await t.pump(const Duration(seconds: 31));
                await t.pumpAndSettle();
                expect(loads, before + 1);
                expect(pending.containsKey(initial), isTrue);
              }
            }
            expect(t.takeException(), isNull);
            expect(states['offline'], 1);
            expect(states['live'], 1);
            expect(states['empty'], 0);
            expect(
              states['unavailable'],
              1,
              reason:
                  'A failed fetch of unchanged data is not proof the plan was cancelled',
            );
          }
          // The previous response was a confirmed empty plan. Stay offline
          // through two retries, then report network recovery without a resume.
          final observer =
              t.state(find.byType(HomePage)) as WidgetsBindingObserver;
          mode = 'offline';
          observer.didChangeAppLifecycleState(AppLifecycleState.resumed);
          await t.pumpAndSettle();
          for (final seconds in [31, 61]) {
            await t.pump(Duration(seconds: seconds));
            await t.pumpAndSettle();
            expect(pending, isEmpty);
          }
          final beforeOnline = loads;
          mode = 'live';
          for (int i = 0; i < 2; i++) {
            await binary.handlePlatformMessage(
              'wakemate/network',
              const StandardMethodCodec().encodeMethodCall(
                const MethodCall('online'),
              ),
              (_) {},
            );
            await t.pumpAndSettle();
            await t.pump(const Duration(seconds: 1));
          }
          expect(loads, beforeOnline + 1);
          expect(pending.keys, [initial]);
          await t.pump(const Duration(minutes: 3));
          expect(loads, beforeOnline + 1);
          expect(calcs, 0);
          expect(nativeShows, 0);
          await t.pumpWidget(const SizedBox.shrink());
        }, () => MockClient((r) => handle(r)));
      }

      await checkSync();
      for (final scenario in [
        'automatic',
        'manual',
        'withdrawn',
        'persistent',
      ]) {
        await checkSync(failureCase: scenario);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
