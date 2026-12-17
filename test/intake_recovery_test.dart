import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:my_app/api/intake_draft.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/config/app_release.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hospital_review_widget_test.dart' as qa;
import 'package:my_app/data/coffee_sticks.dart';
import 'package:my_app/screens/CaffeineLogPage.dart';
import 'package:my_app/screens/UserInputHistoryPage.dart';

void main() {
  const zh = Locale('zh', 'TW');
  if (AppRelease.protocol != 'pvtb') return;
  setUpAll(() async {
    await initializeDateFormatting();
  });
  setUp(
    () =>
        SharedPreferences.setMockInitialValues({'home_guide_seen_owner': true}),
  );
  Future<void> press(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  final date = DateTime(2026, 12, 14, 12);
  final g7 = coffeeSticks.singleWhere((s) => s.id == 'g7-3in1-16');
  for (final committed in [false, true]) {
    testWidgets('manual intake retry: first write committed=$committed', (
      t,
    ) async {
      final attempts = <http.Request>[];
      final saved = <Map<String, dynamic>>[];
      final operations = <String>{};
      final client = MockClient((r) async {
        if (r.method == 'GET') return http.Response(jsonEncode(saved), 200);
        attempts.add(r);
        if (attempts.length > 1 || committed) {
          final key = r.headers['idempotency-key'];
          if (key == null || operations.add(key)) {
            saved.add(jsonDecode(r.body) as Map<String, dynamic>);
          }
        }
        if (attempts.length == 1) {
          throw http.ClientException('synthetic network loss');
        }
        return http.Response('{"status":"success"}', 200);
      });
      await t.pumpWidget(
        qa.app(
          CaffeineLogPage(
            userId: 'owner',
            selectedDate: date,
            initialTimestamp: date,
            initialStick: g7,
            client: client,
          ),
          zh,
          scale: 1,
        ),
      );
      await t.pumpAndSettle();
      final qty = find.byKey(const ValueKey('stick-quantity'));
      final save = find.byKey(const ValueKey('caffeine-save'));
      await t.enterText(qty, '2');
      await t.pumpAndSettle();
      await press(t, save);
      expect(attempts.length, 1);
      expect(t.widget<TextField>(qty).controller!.text, '2');
      final l = AppLocalizations.of(t.element(find.byType(CaffeineLogPage)))!;
      expect(find.text(l.networkError), findsOneWidget);
      await press(t, save);
      expect(t.takeException(), isNull);
      final total = saved.fold<num>(
        0,
        (sum, item) => sum + (item['caffeine_amount'] as num),
      );
      final same =
          attempts.length == 2 && attempts.first.body == attempts.last.body;
      final hasKey = attempts.first.headers.containsKey('idempotency-key');
      debugPrint(
        'QA INTAKE committed=$committed requests=${attempts.length} identical=$same requestKey=$hasKey rows=${saved.length} totalMg=$total',
      );
      expect(same, isTrue);
      expect(hasKey, isTrue);
      expect(
        attempts.first.headers['idempotency-key'],
        matches(RegExp(r'^[a-f0-9]{32}$')),
      );
      expect(
        attempts.last.headers['idempotency-key'],
        attempts.first.headers['idempotency-key'],
      );
      expect(total, 80, reason: 'A single drink must count only once');
    });
  }

  for (final choice in ['retry', 'new', 'correct']) {
    testWidgets('reopen a drink after a lost reply: $choice', (t) async {
      final attempts = <http.Request>[];
      final client = MockClient((r) async {
        attempts.add(r);
        if (attempts.length == 1) throw http.ClientException('lost reply');
        if (choice == 'correct' && attempts.length == 2) {
          return http.Response('{"detail":"intake_submission_conflict"}', 409);
        }
        return http.Response(
          '{"id":12,"calculation":{"status":"already_saved"}}',
          200,
        );
      });
      Future<void> open() async {
        await t.pumpWidget(
          qa.app(
            CaffeineLogPage(
              userId: 'owner',
              selectedDate: date,
              initialTimestamp: date,
              initialStick: g7,
              client: client,
            ),
            zh,
            scale: 1,
          ),
        );
        await t.pumpAndSettle();
      }

      final qty = find.byKey(const ValueKey('stick-quantity'));
      final save = find.byKey(const ValueKey('caffeine-save'));
      await open();
      await t.enterText(qty, '2');
      await press(t, save);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
      await open();
      expect(attempts, hasLength(1));
      expect(
        find.byKey(const ValueKey('intake-retry-previous')),
        findsOneWidget,
      );
      if (choice == 'retry') {
        await press(t, find.byKey(const ValueKey('intake-retry-previous')));
      } else {
        if (choice == 'new') {
          await press(t, find.byKey(const ValueKey('intake-new-drink')));
        }
        await t.enterText(qty, choice == 'correct' ? '1' : '2');
        await press(t, save);
        if (choice == 'correct') {
          expect(attempts, hasLength(1));
          await press(t, find.byKey(const ValueKey('intake-correct-previous')));
        }
      }
      expect(attempts.length, choice == 'correct' ? 4 : 2);
      expect(
        attempts.first.headers['idempotency-key'] ==
            attempts[1].headers['idempotency-key'],
        choice != 'new',
      );
      if (choice == 'correct') {
        expect(attempts.last.method, 'PUT');
        expect(jsonDecode(attempts.last.body)['caffeine_amount'], 40);
      } else {
        expect(attempts.first.body, attempts.last.body);
      }
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
    'two lost acknowledgements: retry reconciles and removes the banner after restart',
    (t) async {
      final ops = <String>[];
      final client = MockClient((r) async {
        if (r.method == 'GET')
          throw http.ClientException('verification offline');
        final qty = jsonDecode(r.body)['caffeine_amount'];
        ops.add('${r.method}:${r.url.path}:$qty');
        // Replay the responses observed in the isolated FastAPI test.
        switch (ops.length) {
          case 1:
            throw http.ClientException('insert response lost');
          case 2:
            return http.Response(
              '{"detail":"intake_submission_conflict"}',
              409,
            );
          case 3:
            return http.Response(
              '{"id":23,"calculation":{"status":"already_saved"}}',
              200,
            );
          case 4:
            throw http.ClientException('edit response lost');
          default:
            return http.Response(
              '{"status":"success","id":24,"calculation":{"status":"already_saved"}}',
              200,
            );
        }
      });
      Future<void> open() async {
        await t.pumpWidget(const SizedBox.shrink());
        await t.pumpAndSettle();
        await t.pumpWidget(
          qa.app(
            CaffeineLogPage(
              userId: 'owner',
              selectedDate: date,
              initialTimestamp: date,
              initialStick: g7,
              client: client,
            ),
            zh,
            scale: 1,
          ),
        );
        await t.pumpAndSettle();
      }

      final retry = find.byKey(const ValueKey('intake-retry-previous'));
      Future<void> fill(String count) async {
        await t.enterText(find.byKey(const ValueKey('stick-quantity')), count);
        await press(t, find.byKey(const ValueKey('caffeine-save')));
      }

      await open();
      await fill('2');
      await open();
      await fill('1');
      await press(t, find.byKey(const ValueKey('intake-correct-previous')));
      await open();
      expect(retry, findsOneWidget);
      await press(t, retry);
      await open();
      expect(retry, findsNothing);
      expect(find.textContaining('還沒確認是否存好'), findsNothing);
      expect((await IntakeDraft.open('owner')).latest, isNull);
      expect(ops, [
        'POST:/users_intake/:80',
        'POST:/users_intake/:40',
        'POST:/users_intake/:80',
        'PUT:/users_intake/23:40',
        'PUT:/users_intake/23:40',
      ]);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'retry the older of two pending drinks without posting the other',
    (t) async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        return http.Response('{}', requests.length <= 2 ? 503 : 200);
      });
      final first = await IntakeDraft.open('owner');
      final drink = {
        'user_id': 'owner',
        'drink_name': 'First drink',
        'caffeine_amount': 80,
        'taking_timestamp': taipeiInputToUtcIso('2026-12-14 12:00'),
      };
      await first.save(client, drink);
      await first.startAnother().save(client, {
        ...drink,
        'drink_name': 'Second drink',
        'caffeine_amount': 40,
      });
      await t.pumpWidget(
        qa.app(
          CaffeineLogPage(
            userId: 'owner',
            selectedDate: date,
            initialTimestamp: date,
            initialStick: g7,
            client: client,
          ),
          zh,
          scale: 1,
        ),
      );
      await t.pumpAndSettle();
      await press(t, find.byKey(const ValueKey('intake-pending-drinks')));
      await press(t, find.textContaining('First drink').last);
      expect(requests, hasLength(2));
      await press(t, find.byKey(const ValueKey('intake-retry-previous')));
      expect(requests, hasLength(3));
      expect(
        requests.last.headers['idempotency-key'],
        requests.first.headers['idempotency-key'],
      );
      expect(jsonDecode(requests.last.body), drink);
      final remaining = await IntakeDraft.open('owner');
      expect(remaining.latest!['drink_name'], 'Second drink');
      expect(remaining.otherPending, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  for (final choice in ['phone', 'server', 'later']) {
    testWidgets('resolve old pending drink without duplicating it: $choice', (
      t,
    ) async {
      final drink = {
        'user_id': 'owner',
        'drink_name': 'Test',
        'taking_timestamp': '2026-12-14T06:00:00Z',
        'caffeine_amount': 52,
      };
      SharedPreferences.setMockInitialValues({
        'pending_intake_v1_owner': jsonEncode([
          {
            'key': 'a' * 32,
            'editKey': 'b' * 32,
            'id': 1,
            'attempts': [jsonEncode(drink)],
          },
        ]),
      });
      var amount = 49;
      final saved = <String>[];
      final client = MockClient((r) async {
        if (r.method == 'GET') {
          final current = {
            ...drink,
            'id': 2,
            'edited_from_id': 1,
            'is_active': true,
            'caffeine_amount': amount,
          };
          return http.Response(
            jsonEncode(r.url.path.endsWith('/') ? [current] : current),
            200,
          );
        }
        expect(r.method, 'PUT');
        if (r.url.path.endsWith('/1')) {
          return http.Response('{"detail":"record_version_conflict"}', 409);
        }
        expect(r.url.path, endsWith('/2'));
        amount = jsonDecode(r.body)['caffeine_amount'] as int;
        saved.add(r.url.path);
        return http.Response('{"id":3,"status":"success"}', 200);
      });
      await t.pumpWidget(
        qa.app(
          CaffeineLogPage(
            userId: 'owner',
            selectedDate: date,
            initialTimestamp: date,
            initialStick: g7,
            client: client,
          ),
          zh,
          scale: 1,
        ),
      );
      await t.pumpAndSettle();
      await press(t, find.byKey(const ValueKey('intake-retry-previous')));
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      for (final dose in [49, 52]) {
        expect(
          find.descendant(
            of: dialog,
            matching: find.textContaining('$dose mg'),
          ),
          findsOneWidget,
        );
      }
      expect(saved, isEmpty);
      await press(t, switch (choice) {
        'phone' => find.byKey(const ValueKey('intake-apply-phone')),
        'server' => find.byKey(const ValueKey('intake-keep-server')),
        _ => find.text('稍後處理'),
      });
      expect(t.takeException(), isNull);
      expect(amount, choice == 'phone' ? 52 : 49);
      expect(saved.length, choice == 'phone' ? 1 : 0);
      expect(
        (await IntakeDraft.open('owner')).latest,
        choice == 'later' ? drink : isNull,
      );
    });
  }

  for (final method in ['PUT', 'DELETE']) {
    for (final offline in [false, true]) {
      testWidgets('lost response on $method: first read offline=$offline', (
        t,
      ) async {
        var state = <Map<String, dynamic>>[
          {
            'id': 1,
            'user_id': 'owner',
            'drink_name': 'QA Cup',
            'caffeine_amount': 80,
            'taking_timestamp': taipeiInputToUtcIso('2026-12-14 12:00'),
          },
        ];
        var writes = 0;
        var reads = 0;
        final client = MockClient((r) async {
          if (r.method == 'GET') {
            if (!r.url.path.contains('users_intake')) {
              return http.Response('[]', 200);
            }
            reads++;
            if (offline && reads == 2)
              throw http.ClientException('still offline');
            return http.Response(jsonEncode(state), 200);
          }
          writes++;
          if (writes == 1) {
            state =
                method == 'DELETE'
                    ? []
                    : [
                      {
                        'id': 2,
                        'user_id': 'owner',
                        'edited_from_id': 1,
                        ...jsonDecode(r.body) as Map<String, dynamic>,
                      },
                    ];
            throw http.ClientException('connection lost after commit');
          }
          if (r.url.path.endsWith('/1')) {
            return http.Response('{"detail":"already inactive"}', 404);
          }
          return http.Response('{"status":"success"}', 200);
        });
        await t.pumpWidget(
          qa.app(
            UserInputHistoryPage(
              userId: 'owner',
              selectedDate: date,
              client: client,
            ),
            zh,
            scale: 1,
          ),
        );
        await t.pumpAndSettle();
        final l =
            AppLocalizations.of(t.element(find.byType(UserInputHistoryPage)))!;
        final dialog = find.byType(AlertDialog);
        await press(
          t,
          find
              .byIcon(
                method == 'PUT' ? Icons.edit_outlined : Icons.delete_outline,
              )
              .first,
        );
        if (method == 'PUT') {
          await t.enterText(
            find.descendant(of: dialog, matching: find.byType(TextField)).at(1),
            '95',
          );
        }
        final action = find.widgetWithText(
          FilledButton,
          method == 'PUT' ? l.save : l.delete,
        );
        await press(t, action);
        if (offline) {
          expect(dialog, findsOneWidget);
          if (method == 'PUT') {
            final field = find
                .descendant(of: dialog, matching: find.byType(TextField))
                .at(1);
            expect(t.widget<TextField>(field).controller!.text, '95');
          }
          await press(t, action);
        }
        expect(dialog, findsNothing);
        final uncertain =
            find
                .text(method == 'PUT' ? l.updateFailed : l.deleteFailed)
                .evaluate()
                .isNotEmpty;
        expect(uncertain, isFalse);
        expect(writes, offline ? 2 : 1);
        expect(reads, greaterThan(1));
        if (method == 'PUT') {
          expect(find.textContaining('QA Cup (95 mg)'), findsOneWidget);
        }
        final stale =
            find.textContaining('QA Cup (80 mg)').evaluate().isNotEmpty;
        debugPrint(
          'QA $method writes=$writes reads=$reads uncertain=$uncertain staleAfterCancel=$stale storedRows=${state.length} storedMg=${state.isEmpty ? 0 : state.first['caffeine_amount']}',
        );
        expect(t.takeException(), isNull);
        expect(
          stale,
          isFalse,
          reason:
              'After a 404 retry the list should reconcile the already committed edit or deletion',
        );
      });
    }
  }
}
