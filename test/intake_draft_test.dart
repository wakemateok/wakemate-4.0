import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/api/intake_draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const drink = {
    'user_id': 'owner',
    'drink_name': 'coffee',
    'caffeine_amount': 80,
    'taking_timestamp': '2026-12-15T06:00:00Z',
  };
  final half = {...drink, 'caffeine_amount': 40};
  http.Response conflict() =>
      http.Response('{"detail":"intake_submission_conflict"}', 409);

  test(
    'lost insert and edit responses: restart, replay original edit and clear one draft',
    () async {
      SharedPreferences.setMockInitialValues({});
      final draft = await IntakeDraft.open('owner');
      final calls = <http.Request>[];
      final client = MockClient((r) async {
        calls.add(r);
        switch (calls.length) {
          case 1:
            throw http.ClientException('lost response');
          case 2:
            return conflict();
          case 3:
            return http.Response(
              '{"id":19,"calculation":{"status":"already_saved"}}',
              200,
            );
          case 4:
            throw http.ClientException('lost edit response');
          case 5:
            throw http.ClientException('still offline');
          default:
            return http.Response(
              '{"id":24,"calculation":{"status":"already_saved"}}',
              200,
            );
        }
      });
      await expectLater(
        draft.save(client, drink),
        throwsA(isA<http.ClientException>()),
      );
      await expectLater(
        draft.save(client, half),
        throwsA(isA<http.ClientException>()),
      );
      final restored = await IntakeDraft.open('owner');
      expect(restored.latest, half);
      expect((await restored.save(client, half)).statusCode, 200);
      expect((await IntakeDraft.open('owner')).latest, isNull);
      final editKey = calls[3].headers['idempotency-key'];
      expect(editKey, isNotNull);
      expect(editKey, isNot(calls.first.headers['idempotency-key']));
      expect(calls.last.headers['idempotency-key'], editKey);
      expect(calls.map((r) => r.method), [
        'POST',
        'POST',
        'POST',
        'PUT',
        'GET',
        'PUT',
      ]);
      expect(
        calls.take(3).map((r) => r.headers['idempotency-key']!).toSet(),
        hasLength(1),
      );
      expect(calls.first.body, calls[2].body);
      for (final edit in calls.where((r) => r.method == 'PUT')) {
        expect(edit.url.path, endsWith('/users_intake/19'));
        final body = jsonDecode(edit.body) as Map;
        expect(body['caffeine_amount'], 40);
        expect(body.containsKey('user_id'), isFalse);
      }
    },
  );

  for (final mode in [
    'match',
    'deleted',
    'other owner',
    'another drink',
    'ambiguous',
    'different edit',
  ]) {
    test(
      'legacy correction reconciles only a unique active successor: $mode',
      () async {
        SharedPreferences.setMockInitialValues({
          'pending_intake_v1_owner': jsonEncode({
            'key': 'd' * 32,
            'attempts': [jsonEncode(half)],
            'id': 19,
          }),
        });
        final next = {
          ...half,
          'id': 20,
          'edited_from_id': 19,
          'taking_timestamp': '2026-12-15T14:00:00+08:00',
        };
        final client = MockClient((r) async {
          if (r.method == 'PUT') return http.Response('{}', 404);
          expect(r.method, 'GET');
          expect(r.url.queryParameters['user_id'], 'owner');
          return http.Response(
            jsonEncode([
              {
                ...next,
                if (mode == 'deleted') 'is_active': false,
                if (mode == 'other owner') 'user_id': 'other',
                if (mode == 'another drink') 'edited_from_id': 17,
                if (mode == 'different edit') 'caffeine_amount': 65,
              },
              if (mode == 'ambiguous') {...next, 'id': 21},
            ]),
            200,
          );
        });
        final draft = await IntakeDraft.open('owner');
        if (mode == 'other owner') {
          await expectLater(draft.save(client, half), throwsStateError);
        } else {
          expect(
            (await draft.save(client, half)).statusCode,
            mode == 'match' ? 200 : 404,
          );
        }
        expect(
          (await IntakeDraft.open('owner')).latest,
          mode == 'match' ? isNull : half,
        );
      },
    );
  }

  for (final reply in [
    'different conflict',
    'retired',
    'unverified',
    'no id',
    'offline',
  ]) {
    test('do not guess the original drink: $reply', () async {
      final draft = IntakeDraft();
      int attempts = 0;
      final client = MockClient((r) async {
        expect(r.method, 'POST');
        attempts++;
        if (attempts == 1) return http.Response('{}', 503);
        if (reply == 'different conflict')
          return http.Response('{"detail":"other"}', 409);
        if (attempts == 2 || reply == 'retired') return conflict();
        if (reply == 'offline') return http.Response('{}', 503);
        if (reply == 'no id')
          return http.Response(
            '{"calculation":{"status":"already_saved"}}',
            200,
          );
        return http.Response('{"id":91,"status":"success"}', 200);
      });
      await draft.save(client, drink);
      expect((await draft.save(client, half)).statusCode, 409);
      expect(attempts, reply == 'different conflict' ? 2 : 3);
    });
  }

  test(
    'restore an interrupted write on restart for the same owner only',
    () async {
      SharedPreferences.setMockInitialValues({});
      final first = await IntakeDraft.open('owner');
      final calls = <http.Request>[];
      final client = MockClient((r) async {
        calls.add(r);
        return http.Response('{}', calls.length == 1 ? 503 : 200);
      });
      await first.save(client, drink);
      final prefs = await SharedPreferences.getInstance();
      SharedPreferences.setMockInitialValues({
        for (final key in prefs.getKeys()) key: prefs.get(key)!,
      });
      expect((await IntakeDraft.open('other')).latest, isNull);
      final restored = await IntakeDraft.open('owner');
      expect(restored.latest, drink);
      expect(restored.matches(drink), true);
      expect(calls, hasLength(1));
      await expectLater(
        restored.save(client, {...drink, 'user_id': 'other'}),
        throwsStateError,
      );
      await restored.save(client, restored.latest!);
      expect(calls, hasLength(2));
      expect(
        calls.first.headers['idempotency-key'],
        calls.last.headers['idempotency-key'],
      );
      expect((await IntakeDraft.open('owner')).latest, isNull);
    },
  );

  test(
    'restore a correction without forgetting the old receipt or inserting again',
    () async {
      SharedPreferences.setMockInitialValues({});
      final calls = <http.Request>[];
      final client = MockClient((r) async {
        calls.add(r);
        return switch (calls.length) {
          1 => http.Response('{}', 503),
          2 => conflict(),
          3 => http.Response(
            '{"id":32,"calculation":{"status":"already_saved"}}',
            200,
          ),
          4 => http.Response('{}', 503),
          5 => http.Response(
            jsonEncode([
              {...drink, 'id': 32},
            ]),
            200,
          ),
          _ => http.Response('{}', 200),
        };
      });
      await (await IntakeDraft.open('owner')).save(client, drink);
      await (await IntakeDraft.open('owner')).save(client, half);
      final last = await IntakeDraft.open('owner');
      expect(last.latest, half);
      await last.save(client, half);
      expect(calls.map((r) => r.method), [
        'POST',
        'POST',
        'POST',
        'PUT',
        'GET',
        'PUT',
      ]);
      expect(calls.first.body, calls[2].body);
      expect(calls.last.url.path, endsWith('/users_intake/32'));
      expect((await IntakeDraft.open('owner')).latest, isNull);
    },
  );

  test(
    'abandoning another drink preserves the unresolved entry until logout',
    () async {
      SharedPreferences.setMockInitialValues({});
      final draft = await IntakeDraft.open('owner');
      final client = MockClient((r) async => http.Response('{}', 503));
      await draft.save(client, drink);
      expect(draft.startAnother().latest, isNull);
      expect((await IntakeDraft.open('owner')).latest, drink);
      await (await SharedPreferences.getInstance()).clear();
      expect((await IntakeDraft.open('owner')).latest, isNull);
      await expectLater(draft.save(client, drink), throwsStateError);
    },
  );

  for (final status in [200, 422, 503]) {
    test(
      'old single-drink receipt survives another submission ($status)',
      () async {
        final old = 'a' * 32;
        SharedPreferences.setMockInitialValues({
          'pending_intake_v1_owner': jsonEncode({
            'key': old,
            'attempts': [jsonEncode(drink)],
            'id': null,
          }),
        });
        final keys = <String>[];
        final client = MockClient((r) async {
          keys.add(r.headers['idempotency-key']!);
          return http.Response('{}', keys.length == 1 ? status : 200);
        });
        final first = await IntakeDraft.open('owner');
        await first.startAnother().save(client, half);
        final reopened = await IntakeDraft.open('owner');
        final original =
            status == 503 ? reopened.otherPending.single : reopened;
        expect(original.latest, drink);
        await original.save(client, drink);
        expect(keys.first, isNot(old));
        expect(keys.last, old);
        expect(
          (await IntakeDraft.open('owner')).latest,
          status == 503 ? half : isNull,
        );
        expect((await IntakeDraft.open('other')).latest, isNull);
      },
    );
  }

  for (final savedAmount in [80, 81, 84]) {
    test(
      'find confirmed drink after repeated offline edits: $savedAmount',
      () async {
        SharedPreferences.setMockInitialValues({});
        final draft = await IntakeDraft.open('owner');
        final keys = <String>{};
        var offline = true;
        final puts = <int>[];
        final client = MockClient((r) async {
          final amount = jsonDecode(r.body)['caffeine_amount'] as int;
          if (r.method == 'PUT') {
            expect(r.url.path, endsWith('/users_intake/23'));
            puts.add(amount);
            return http.Response('{}', 200);
          }
          keys.add(r.headers['idempotency-key']!);
          if (offline) throw http.ClientException('no acknowledgement');
          if (amount != savedAmount) return conflict();
          return http.Response(
            '{"id":23,"calculation":{"status":"already_saved"}}',
            200,
          );
        });
        for (int i = 0; i < 7; i++) {
          await expectLater(
            draft.save(client, {...drink, 'caffeine_amount': 80 + i}),
            throwsA(isA<http.ClientException>()),
          );
        }
        offline = false;
        var response = await (await IntakeDraft.open(
          'owner',
        )).save(client, half);
        if (savedAmount == 84) {
          // The fourth candidate is checked on the next bounded manual retry.
          expect(response.statusCode, 409);
          expect(puts, isEmpty);
          response = await (await IntakeDraft.open('owner')).save(client, half);
        }
        expect(response.statusCode, 200);
        expect(puts, [40]);
        expect(keys, hasLength(1));
        expect((await IntakeDraft.open('owner')).latest, isNull);
      },
    );
  }

  test('separate forms allow two identical drinks', () async {
    final keys = <String>{};
    final client = MockClient((r) async {
      keys.add(r.headers['idempotency-key']!);
      return http.Response('{}', 200);
    });
    await IntakeDraft().save(client, drink);
    await IntakeDraft().save(client, drink);
    expect(keys, hasLength(2));
  });
}
