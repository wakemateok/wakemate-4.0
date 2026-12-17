import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:my_app/api/home_data.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/config/app_release.dart';
import 'package:my_app/data/drink_matches.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/screens/CaffeineLogPage.dart';
import 'package:my_app/screens/SleepTimeLogPage.dart';
import 'package:my_app/screens/UserInputHistoryPage.dart';
import 'package:my_app/screens/WakeTimeLogPage.dart';
import 'package:my_app/screens/drink_match_page.dart';
import 'package:my_app/screens/home_page.dart';
import 'package:my_app/utils/review_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'hospital_review_widget_test.dart' as qa;

void main() {
  if (AppRelease.protocol != 'pvtb') return;
  setUpAll(() async {
    await initializeDateFormatting();
  });
  setUp(
    () =>
        SharedPreferences.setMockInitialValues({'home_guide_seen_owner': true}),
  );
  final today = taipeiDateOnly(taipeiNow());
  final yesterday = dayKey(today.subtract(const Duration(days: 1)));
  final next = dayKey(today.add(const Duration(days: 1)));
  final sleep = {
    'user_id': 'owner',
    'id': 51,
    'sleep_start_time': taipeiInputToUtcIso('$yesterday 00:00'),
    'sleep_end_time': taipeiInputToUtcIso('$yesterday 07:00'),
  };
  final wake = {
    'user_id': 'owner',
    'id': 52,
    'target_start_time': taipeiInputToUtcIso('$yesterday 13:30'),
    'target_end_time': taipeiInputToUtcIso('$yesterday 16:30'),
  };
  const zh = Locale('zh', 'TW');
  Future<void> open(WidgetTester t, Widget w) async {
    await t.pumpWidget(qa.app(w, zh, scale: 1));
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets(
    'yesterday alone cannot enable generation or imply no dose today',
    (t) async {
      final snap = HomeSnapshot(
        sleeps: [sleep],
        wakes: [wake],
        intakes: [],
        recommendations: [],
        hasProfile: true,
      );
      final repo = qa.FixtureHomeRepository(snap);
      await open(
        t,
        HomePage(
          userId: 'owner',
          repository: repo,
          showQuestionnaireReminder: false,
        ),
      );
      final button = find.byKey(const ValueKey('home-generate-recommendation'));
      final enabled = t.widget<FilledButton>(button).onPressed != null;
      expect(enabled, isFalse);
      for (final key in ['missingSleep', 'missingWake']) {
        expect(find.text(reviewText(key, 'zh')), findsOneWidget);
      }
      expect(find.text(reviewText('noDose', 'zh')), findsNothing);
      await press(t, find.byKey(const ValueKey('home-refresh')));
      expect(repo.lastRecalculate, isFalse);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('edit sleep via history to future', (t) async {
    final puts = <String>[];
    final c = MockClient((r) async {
      if (r.method == 'PUT') {
        puts.add(r.body);
        return http.Response('{}', 200);
      }
      return http.Response(
        jsonEncode(r.url.path.contains('users_sleep') ? [sleep] : []),
        200,
      );
    });
    await open(
      t,
      UserInputHistoryPage(userId: 'owner', selectedDate: today, client: c),
    );
    final l =
        AppLocalizations.of(t.element(find.byType(UserInputHistoryPage)))!;
    await press(t, find.byIcon(Icons.edit_outlined).first);
    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await t.enterText(fields.first, '$next 00:00');
    await t.enterText(fields.last, '$next 07:00');
    await press(t, find.widgetWithText(FilledButton, l.save));
    expect(puts, isEmpty);
    expect(find.text(l.studyFutureSleep), findsOneWidget);
    await t.enterText(fields.first, '$yesterday 00:00');
    await t.enterText(fields.last, '$yesterday 08:00');
    await press(t, find.widgetWithText(FilledButton, l.save));
    expect(
      jsonDecode(puts.single)['sleep_end_time'],
      taipeiInputToUtcIso('$yesterday 08:00'),
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('wake saved then deleted via history then reopened', (t) async {
    bool deleted = false;
    final c = MockClient((r) async {
      if (r.method == 'POST') {
        return http.Response('{"status":"success","changed":false}', 200);
      }
      if (r.method == 'DELETE') {
        deleted = true;
        return http.Response('{}', 200);
      }
      return http.Response(
        jsonEncode(!deleted && r.url.path.contains('users_wake') ? [wake] : []),
        200,
      );
    });
    final day = DateTime.parse(yesterday);
    final page = TargetWakeTimePage(
      userId: 'owner',
      selectedDate: day,
      client: c,
    );
    await open(t, page);
    final f = find.byType(TextField);
    await t.enterText(f.first, '$yesterday 13:30');
    await t.enterText(f.last, '$yesterday 16:30');
    await press(t, find.byType(ElevatedButton).last);
    await t.pumpWidget(const SizedBox.shrink());
    await open(
      t,
      UserInputHistoryPage(userId: 'owner', selectedDate: day, client: c),
    );
    final l =
        AppLocalizations.of(t.element(find.byType(UserInputHistoryPage)))!;
    await press(t, find.byIcon(Icons.delete_outline).first);
    await press(t, find.widgetWithText(FilledButton, l.delete));
    await t.pumpWidget(const SizedBox.shrink());
    await open(t, page);
    final values = t.widgetList<TextField>(f).map((e) => e.controller!.text);
    expect(values, isNot(contains('$yesterday 13:30')));
    expect(values, isNot(contains('$yesterday 16:30')));
    expect(deleted, isTrue);
    expect(t.takeException(), isNull);
  });
  testWidgets('cup recommendation in future and save', (t) async {
    final when = DateTime.parse('$next 15:00');
    await open(
      t,
      DrinkMatchPage(userId: 'owner', targetMg: 75, recommendedAt: when),
    );
    await press(t, find.byKey(const ValueKey('cup-catalog')));
    final match = matchDrinks(75).first;
    await press(t, find.byKey(ValueKey('drink-log-${match.item.id}')));
    final page = t.widget<CaffeineLogPage>(find.byType(CaffeineLogPage));
    final calls = <String>[];
    await t.pumpWidget(const SizedBox.shrink());
    await open(
      t,
      CaffeineLogPage(
        userId: 'owner',
        selectedDate: page.selectedDate,
        initialTimestamp: page.initialTimestamp,
        initialCatalogId: page.initialCatalogId,
        initialPortion: page.initialPortion,
        client: MockClient((r) async {
          calls.add(r.body);
          return http.Response('{}', 200);
        }),
      ),
    );
    await press(t, find.byKey(const ValueKey('caffeine-save')));
    expect(dayKey(page.selectedDate), dayKey(today));
    expect(isFutureTaipeiMinute(page.initialTimestamp!), isFalse);
    final at = DateTime.parse(jsonDecode(calls.single)['taking_timestamp']);
    expect(at.isAfter(DateTime.now().toUtc()), isFalse);
    expect(t.takeException(), isNull);
  });
  testWidgets('future sleep through add should be blocked', (t) async {
    int calls = 0;
    await open(
      t,
      ActualSleepTimePage(
        userId: 'owner',
        selectedDate: DateTime.parse(next),
        client: MockClient((r) async {
          calls++;
          return http.Response('{}', 200);
        }),
      ),
    );
    await press(t, find.byType(ElevatedButton).last);
    expect(calls, 0);
    expect(t.takeException(), isNull);
  });
  testWidgets('caffeine save on error message', (t) async {
    await open(
      t,
      CaffeineLogPage(
        userId: 'owner',
        selectedDate: today,
        client: MockClient(
          (r) async => http.Response('{"detail":"test_internal_marker"}', 503),
        ),
      ),
    );
    await press(t, find.byKey(const ValueKey('caffeine-save')));
    final l = AppLocalizations.of(t.element(find.byType(CaffeineLogPage)))!;
    expect(find.textContaining('test_internal_marker'), findsNothing);
    expect(find.textContaining('503'), findsNothing);
    expect(find.text(l.caffeineSaveFailed), findsOneWidget);
    expect(
      t
          .widget<ElevatedButton>(find.byKey(const ValueKey('caffeine-save')))
          .onPressed,
      isNotNull,
    );
    expect(t.takeException(), isNull);
  });
  test(
    'midnight is exclusive and a cross-day target is edited only on its first day',
    () {
      HomeSnapshot snapshot(String end) => HomeSnapshot(
        sleeps: [sleep],
        wakes: [
          {
            ...wake,
            'target_end_time': taipeiInputToUtcIso('${dayKey(today)} $end'),
          },
          {
            ...wake,
            'is_active': false,
            'target_start_time': taipeiInputToUtcIso('${dayKey(today)} 10:00'),
            'target_end_time': taipeiInputToUtcIso('${dayKey(today)} 11:00'),
          },
          {'is_active': true},
        ],
        intakes: [],
        recommendations: [],
        hasProfile: true,
      );
      expect(snapshot('00:00').hasWakeOn(today), isFalse);
      expect(snapshot('00:01').hasWakeOn(today), isTrue);
      expect(snapshot('00:01').wakePeriodsStartingOn(today), isEmpty);
      expect(
        snapshot('00:01').wakePeriodsStartingOn(DateTime.parse(yesterday)),
        hasLength(1),
      );
    },
  );
  testWidgets(
    'editing a wake goal allows future dates; cancelling does not save',
    (t) async {
      final puts = <String>[];
      final c = MockClient((r) async {
        if (r.method == 'PUT') {
          puts.add(r.body);
          return http.Response('{}', 200);
        }
        return http.Response(
          jsonEncode(r.url.path.contains('users_wake') ? [wake] : []),
          200,
        );
      });
      await open(
        t,
        UserInputHistoryPage(userId: 'owner', selectedDate: today, client: c),
      );
      final l =
          AppLocalizations.of(t.element(find.byType(UserInputHistoryPage)))!;
      await press(t, find.byIcon(Icons.edit_outlined).first);
      await press(t, find.widgetWithText(TextButton, l.cancel));
      expect(puts, isEmpty);
      expect(t.takeException(), isNull);
      await press(t, find.byIcon(Icons.edit_outlined).first);
      final fields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await t.enterText(fields.first, '$next 10:00');
      await t.enterText(fields.last, '$next 11:00');
      await press(t, find.widgetWithText(FilledButton, l.save));
      expect(
        jsonDecode(puts.single)['target_start_time'],
        taipeiInputToUtcIso('$next 10:00'),
      );
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('new actual intake cannot be saved for tomorrow', (t) async {
    int posts = 0;
    await open(
      t,
      CaffeineLogPage(
        userId: 'owner',
        selectedDate: DateTime.parse(next),
        client: MockClient((r) async {
          posts++;
          return http.Response('{}', 200);
        }),
      ),
    );
    await press(t, find.byKey(const ValueKey('caffeine-save')));
    final l = AppLocalizations.of(t.element(find.byType(CaffeineLogPage)))!;
    expect(find.text(l.studyFutureIntake), findsOneWidget);
    expect(posts, 0);
    expect(t.takeException(), isNull);
  });
  testWidgets('intake history rejects future times but accepts a correction', (
    t,
  ) async {
    final puts = <String>[];
    final intake = {
      'id': 53,
      'user_id': 'owner',
      'drink_name': 'Coffee',
      'caffeine_amount': 80,
      'taking_timestamp': taipeiInputToUtcIso('$yesterday 12:00'),
    };
    final c = MockClient((r) async {
      if (r.method == 'PUT') {
        puts.add(r.body);
        return http.Response('{}', 200);
      }
      return http.Response(
        jsonEncode(r.url.path.contains('users_intake') ? [intake] : []),
        200,
      );
    });
    await open(
      t,
      UserInputHistoryPage(userId: 'owner', selectedDate: today, client: c),
    );
    final l =
        AppLocalizations.of(t.element(find.byType(UserInputHistoryPage)))!;
    await press(t, find.byIcon(Icons.edit_outlined).first);
    final time =
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(TextField),
            )
            .last;
    await t.enterText(time, '$next 00:00');
    await press(t, find.widgetWithText(FilledButton, l.save));
    expect(puts, isEmpty);
    expect(find.text(l.studyFutureIntake), findsOneWidget);
    await t.enterText(time, '$yesterday 00:00');
    await press(t, find.widgetWithText(FilledButton, l.save));
    expect(
      jsonDecode(puts.single)['taking_timestamp'],
      taipeiInputToUtcIso('$yesterday 00:00'),
    );
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'wake editor uses active server times, not obsolete local times',
    (t) async {
      final key = dayKey(today);
      SharedPreferences.setMockInitialValues({
        'home_guide_seen_owner': true,
        'target_wake_periods_owner_$key': jsonEncode([
          {'start': '$key 11:10', 'end': '$key 12:10'},
        ]),
      });
      final snap = HomeSnapshot(
        sleeps: [],
        wakes: [
          for (final hour in [16, 11, 13])
            {
              'target_start_time': taipeiInputToUtcIso('$key $hour:10'),
              'target_end_time': taipeiInputToUtcIso('$key ${hour + 1}:10'),
              'is_active': hour != 11,
            },
          wake,
        ],
        intakes: [],
        recommendations: [],
        hasProfile: true,
      );
      await open(
        t,
        HomePage(
          userId: 'owner',
          repository: qa.FixtureHomeRepository(snap),
          showQuestionnaireReminder: false,
        ),
      );
      final l = AppLocalizations.of(t.element(find.byType(HomePage)))!;
      await press(t, find.text(l.addRecord).first);
      await press(t, find.text(l.targetWakePeriod).last);
      expect(
        t
            .widgetList<TextField>(find.byType(TextField))
            .map((e) => e.controller!.text),
        ['$key 13:10', '$key 14:10', '$key 16:10', '$key 17:10'],
      );
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'tomorrow uses sleep from today and only the selected wake goal',
    (t) async {
      final tomorrow = DateTime.parse(next);
      final repo = qa.FixtureHomeRepository(
        HomeSnapshot(
          sleeps: [
            {
              ...sleep,
              'sleep_start_time': taipeiInputToUtcIso('$yesterday 16:00'),
              'sleep_end_time': taipeiInputToUtcIso('${dayKey(today)} 00:00'),
            },
          ],
          wakes: [
            {
              ...wake,
              'target_start_time': taipeiInputToUtcIso('$next 11:00'),
              'target_end_time': taipeiInputToUtcIso('$next 12:00'),
            },
          ],
          intakes: [],
          recommendations: [],
          hasProfile: true,
        ),
      );
      await open(
        t,
        HomePage(
          userId: 'owner',
          repository: repo,
          showQuestionnaireReminder: false,
        ),
      );
      final generate = find.byKey(
        const ValueKey('home-generate-recommendation'),
      );
      expect(t.widget<FilledButton>(generate).onPressed, isNull);
      expect(find.text(reviewText('missingSleep', 'zh')), findsNothing);
      expect(find.text(reviewText('missingWake', 'zh')), findsOneWidget);
      final calendar = t.widget<TableCalendar<dynamic>>(
        find.byType(TableCalendar<dynamic>),
      );
      calendar.onDaySelected!(tomorrow, tomorrow);
      await t.pumpAndSettle();
      expect(repo.lastRecalculate, isFalse);
      expect(t.widget<FilledButton>(generate).onPressed, isNotNull);
      expect(find.text(reviewText('missingSleep', 'zh')), findsNothing);
      await press(t, generate);
      expect(repo.lastRecalculate, isTrue);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('intake network errors hide details and allow retry', (t) async {
    int posts = 0;
    await open(
      t,
      CaffeineLogPage(
        userId: 'owner',
        selectedDate: today,
        client: MockClient((r) async {
          if (++posts == 1) throw http.ClientException('test_internal_marker');
          return http.Response('{}', 200);
        }),
      ),
    );
    final save = find.byKey(const ValueKey('caffeine-save'));
    final l = AppLocalizations.of(t.element(find.byType(CaffeineLogPage)))!;
    await press(t, save);
    expect(find.textContaining('test_internal_marker'), findsNothing);
    expect(find.text(l.networkError), findsOneWidget);
    await press(t, save);
    expect(posts, 2);
    expect(t.takeException(), isNull);
  });

  final intake = {
    'id': 53,
    'user_id': 'owner',
    'drink_name': 'Coffee',
    'caffeine_amount': 80,
    'taking_timestamp': taipeiInputToUtcIso('$yesterday 12:00'),
  };
  for (final entry in [
    ('users_intake', intake),
    ('users_sleep', sleep),
    ('users_wake', wake),
  ]) {
    for (final deleting in [false, true]) {
      final endpoint = entry.$1;
      final row = entry.$2;
      final method = deleting ? 'DELETE' : 'PUT';
      testWidgets(
        '$endpoint $method preserves the record and allows retry after 503',
        (t) async {
          final attempts = <String>[];
          var reads = 0;
          final client = MockClient((r) async {
            if (r.method == 'GET') {
              if (!r.url.path.contains(endpoint)) {
                return http.Response('[]', 200);
              }
              reads++;
              return http.Response(
                jsonEncode(attempts.length == 2 && deleting ? [] : [row]),
                200,
              );
            }
            expect(r.method, method);
            expect(r.url.path, '/$endpoint/${row["id"]}');
            attempts.add(r.body);
            if (attempts.length == 1) {
              return http.Response('{"detail":"hidden_marker"}', 503);
            }
            return http.Response('{}', 200);
          });
          await open(
            t,
            UserInputHistoryPage(
              userId: 'owner',
              selectedDate: today,
              client: client,
            ),
          );
          final l =
              AppLocalizations.of(
                t.element(find.byType(UserInputHistoryPage)),
              )!;
          await press(
            t,
            find
                .byIcon(deleting ? Icons.delete_outline : Icons.edit_outlined)
                .first,
          );
          final dialog = find.byType(AlertDialog);
          final fields = find.descendant(
            of: dialog,
            matching: find.byType(TextField),
          );
          final draft =
              endpoint == 'users_intake'
                  ? ['New Coffee', '95', '$yesterday 01:30']
                  : ['$yesterday 01:30', '$yesterday 06:00'];
          if (!deleting) {
            for (var i = 0; i < draft.length; i++) {
              await t.enterText(fields.at(i), draft[i]);
            }
          }
          final action = find.widgetWithText(
            FilledButton,
            deleting ? l.delete : l.save,
          );
          await press(t, action);
          expect(attempts, hasLength(1));
          // Initial list plus a read-back to check whether the write committed.
          expect(reads, 2);
          expect(dialog, findsOneWidget);
          expect(find.textContaining('503'), findsNothing);
          expect(find.textContaining('hidden_marker'), findsNothing);
          expect(
            find.text(deleting ? l.deleteFailed : l.updateFailed),
            findsOneWidget,
          );
          if (!deleting) {
            expect(
              t
                  .widgetList<TextField>(fields)
                  .map((field) => field.controller!.text),
              draft,
            );
            if (endpoint == 'users_intake') {
              expect(jsonDecode(attempts.single), {
                'drink_name': 'New Coffee',
                'caffeine_amount': 95,
                'taking_timestamp': taipeiInputToUtcIso(draft.last),
              });
            }
          }
          await press(t, action);
          expect(attempts, hasLength(2));
          expect(attempts.last, attempts.first);
          expect(reads, 3);
          expect(dialog, findsNothing);
          expect(find.text(deleting ? l.deleted : l.updated), findsOneWidget);
          expect(t.takeException(), isNull);
        },
      );
    }
  }

  for (final (locale, overlapText) in [
    (zh, '睡眠和清醒時段重疊'),
    (const Locale('en'), 'Sleep and the target wake period overlap'),
    (const Locale('id'), 'Waktu tidur dan target terjaga bertumpang tindih'),
  ]) {
    testWidgets(
      '320px $locale: correct an overlap and retry a non-JSON failure',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(320, 640);
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final updates = <String>[];
        final client = MockClient((r) async {
          if (r.method == 'PUT') {
            updates.add(r.body);
            return switch (updates.length) {
              1 => http.Response(
                '{"detail":{"type":"sleep_wake_overlap"}}',
                400,
              ),
              2 => http.Response('<html>hidden_marker</html>', 503),
              _ => http.Response('{}', 200),
            };
          }
          return http.Response(
            jsonEncode(r.url.path.contains('users_wake') ? [wake] : []),
            200,
          );
        });
        await t.pumpWidget(
          qa.app(
            UserInputHistoryPage(
              userId: 'owner',
              selectedDate: today,
              client: client,
            ),
            locale,
            scale: 1.3,
          ),
        );
        await t.pumpAndSettle();
        final l =
            AppLocalizations.of(t.element(find.byType(UserInputHistoryPage)))!;
        await press(t, find.byIcon(Icons.edit_outlined).first);
        final action = find.widgetWithText(FilledButton, l.save);
        await press(t, action);
        expect(find.textContaining(overlapText), findsOneWidget);
        final end =
            find
                .descendant(
                  of: find.byType(AlertDialog),
                  matching: find.byType(TextField),
                )
                .last;
        await t.enterText(end, '$yesterday 15:45');
        await t.pumpAndSettle();
        expect(find.textContaining(overlapText), findsNothing);
        await press(t, action);
        expect(find.text(l.updateFailed), findsOneWidget);
        expect(find.textContaining('hidden_marker'), findsNothing);
        expect(find.textContaining('503'), findsNothing);
        expect(t.widget<TextField>(end).controller!.text, '$yesterday 15:45');
        expect(action.hitTestable(), findsOneWidget);
        await press(t, action);
        expect(updates, hasLength(3));
        expect(updates.last, updates[1]);
        expect(
          jsonDecode(updates.last)['target_end_time'],
          taipeiInputToUtcIso('$yesterday 15:45'),
        );
        expect(find.byType(AlertDialog), findsNothing);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'only one pending update and cancellation after network failure',
    (t) async {
      final response = Completer<http.Response>();
      int puts = 0;
      final c = MockClient((r) async {
        if (r.method == 'PUT') {
          puts++;
          return response.future;
        }
        return http.Response(
          jsonEncode(r.url.path.contains('users_intake') ? [intake] : []),
          200,
        );
      });
      await open(
        t,
        UserInputHistoryPage(userId: 'owner', selectedDate: today, client: c),
      );
      final l =
          AppLocalizations.of(t.element(find.byType(UserInputHistoryPage)))!;
      await press(t, find.byIcon(Icons.edit_outlined).first);
      final dialog = find.byType(AlertDialog);
      final name =
          find.descendant(of: dialog, matching: find.byType(TextField)).first;
      await t.enterText(name, 'Draft Coffee');
      final save = find.widgetWithText(FilledButton, l.save);
      final submit = t.widget<FilledButton>(save).onPressed!;
      submit();
      submit();
      await t.pump();
      expect(puts, 1);
      final cancel = find.widgetWithText(TextButton, l.cancel);
      expect(t.widget<TextButton>(cancel).onPressed, isNull);
      await t.binding.handlePopRoute();
      await t.pump();
      expect(dialog, findsOneWidget);
      response.completeError(http.ClientException('hidden_marker'));
      await t.pumpAndSettle();
      expect(find.text(l.updateFailed), findsOneWidget);
      expect(find.textContaining('hidden_marker'), findsNothing);
      expect(t.widget<TextField>(name).controller!.text, 'Draft Coffee');
      await press(t, cancel);
      expect(dialog, findsNothing);
      expect(puts, 1);
      expect(find.textContaining('Coffee (80 mg)'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
