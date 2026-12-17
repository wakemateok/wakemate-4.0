import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/api/intake_draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Map<String, dynamic> cup(int amount) => {
    'user_id': 'owner',
    'drink_name': 'coffee',
    'taking_timestamp': '2026-12-15T06:00:00Z',
    'caffeine_amount': amount,
  };
  final sentKey = 'b' * 32;
  void seed(int dose) {
    // Exact pre-1.2.29 persisted shape, before sentEdit existed.
    SharedPreferences.setMockInitialValues({
      'pending_intake_v1_owner': jsonEncode([
        {
          'id': 1,
          'key': 'a' * 32,
          'editKey': sentKey,
          'attempts': [jsonEncode(cup(dose))],
        },
      ]),
    });
  }

  Future<IntakeDraft> restart() async {
    final prefs = await SharedPreferences.getInstance();
    SharedPreferences.setMockInitialValues({
      for (final key in prefs.getKeys()) key: prefs.get(key)!,
    });
    return IntakeDraft.open('owner');
  }

  Map<String, dynamic> row(int id, int mg) => {
    ...cup(mg),
    'id': id,
    'is_active': true,
    'edited_from_id': id - 1,
    'taking_timestamp': '2026-12-15T14:00:00+08:00',
  };
  http.Response ok(Object data) => http.Response(jsonEncode(data), 200);
  http.Response conflict() =>
      http.Response('{"detail":"record_version_conflict"}', 409);

  test(
    'lost edit then 30 offline corrections, restarts, lost receipt, latest value only',
    () async {
      seed(49);
      final offline = MockClient((r) async {
        expect(r.method, 'GET');
        throw http.ClientException('offline');
      });
      for (int mg = 51; mg <= 80; mg++) {
        await expectLater(
          (await restart()).save(offline, cup(mg)),
          throwsA(isA<http.ClientException>()),
        );
        expect((await restart()).latest, cup(mg));
      }
      var replay = 0;
      final edits = <int>[];
      final client = MockClient((r) async {
        if (r.method == 'GET') {
          expect(r.url.queryParameters['user_id'], 'owner');
          expect(r.url.path.endsWith('/1'), isTrue);
          return ok(row(2, 49));
        }
        expect(r.method, 'PUT');
        final dose = jsonDecode(r.body)['caffeine_amount'];
        if (r.url.path.endsWith('/1')) {
          expect(dose, 49);
          expect(r.headers['idempotency-key'], sentKey);
          if (++replay == 1) throw http.ClientException('receipt also lost');
          return ok({
            'id': 2,
            'calculation': {'status': 'already_saved'},
          });
        }
        expect(r.url.path, endsWith('/2'));
        expect(r.headers['idempotency-key'], isNot(sentKey));
        edits.add(dose as int);
        return ok({'id': 3});
      });
      await expectLater(
        (await restart()).save(client, cup(80)),
        throwsA(isA<http.ClientException>()),
      );
      expect((await restart()).latest, cup(80));
      expect((await (await restart()).save(client, cup(80))).statusCode, 200);
      expect(edits, [80]);
      expect((await restart()).latest, isNull);
    },
  );

  test(
    'a superseded edit that never reached the service must not be applied',
    () async {
      seed(49);
      final writes = <int>[];
      final client = MockClient((r) async {
        if (r.method == 'GET') return ok(row(1, 95));
        expect(r.method, 'PUT');
        expect(r.url.path, endsWith('/1'));
        writes.add(jsonDecode(r.body)['caffeine_amount'] as int);
        return ok({'id': 2});
      });
      expect((await (await restart()).save(client, cup(52))).statusCode, 200);
      expect(writes, [52]);
      expect((await restart()).latest, isNull);
    },
  );

  test(
    'legacy 409 clears only when the linked descendant already matches',
    () async {
      seed(52);
      var queries = 0;
      final client = MockClient((r) async {
        if (r.method == 'PUT') return conflict();
        expect(r.method, 'GET');
        if (r.url.path.endsWith('/')) return ok([row(3, 52), row(15, 52)]);
        expect(r.url.path, endsWith('/1'));
        queries++;
        return ok(row(3, 52));
      });
      expect((await (await restart()).save(client, cup(52))).statusCode, 200);
      expect(queries, 1);
      expect((await restart()).latest, isNull);
    },
  );

  for (final scenario in [
    'other owner',
    'deleted',
    'another phone',
    'same value but different writer',
    'unverified receipt',
    'stale receipt',
  ]) {
    test('do not overwrite a competing revision: $scenario', () async {
      seed(49);
      final draft = await restart();
      final client = MockClient((r) async {
        expect(r.url.path, endsWith('/1'));
        if (r.method == 'GET') {
          if (scenario == 'deleted') return http.Response('{}', 404);
          return ok({
            ...row(2, scenario == 'another phone' ? 63 : 49),
            if (scenario == 'other owner') 'user_id': 'other',
          });
        }
        expect(r.method, 'PUT');
        expect(r.headers['idempotency-key'], sentKey);
        expect(jsonDecode(r.body)['caffeine_amount'], 49);
        if (scenario == 'unverified receipt') return ok({'id': 2});
        if (scenario == 'stale receipt') {
          return ok({
            'id': 20,
            'calculation': {'status': 'already_saved'},
          });
        }
        return conflict();
      });
      if (scenario == 'other owner') {
        await expectLater(draft.save(client, cup(52)), throwsStateError);
      } else {
        expect((await draft.save(client, cup(52))).statusCode, 409);
      }
      expect((await restart()).latest, cup(52));
    });
  }
  test(
    'concurrent change while user is reading conflict dialog is not overwritten',
    () async {
      seed(49);
      final draft = await restart();
      var writes = 0;
      final client = MockClient((r) async {
        if (r.method == 'GET') {
          final active = writes == 0 ? row(2, 63) : row(3, 71);
          return ok(r.url.path.endsWith('/') ? [active] : active);
        }
        expect(r.method, 'PUT');
        expect(r.url.path, endsWith('/2'));
        writes++;
        return conflict();
      });
      expect((await draft.save(client, cup(52))).statusCode, 409);
      expect(draft.conflictRow!['caffeine_amount'], 63);
      expect(
        (await draft.resolveConflict(client, usePhone: true)).statusCode,
        409,
      );
      expect(draft.conflictRow!['caffeine_amount'], 71);
      expect((await IntakeDraft.open('owner')).latest, cup(52));
      expect(
        (await draft.resolveConflict(client, usePhone: false)).statusCode,
        200,
      );
      expect(writes, 1);
      expect((await restart()).latest, isNull);
    },
  );

  test(
    'reopening a conflict fetches the latest version before user choice',
    () async {
      seed(49);
      var revision = 2;
      final client = MockClient((r) async {
        expect(r.method, 'GET');
        return ok(row(revision, 60 + revision));
      });
      for (revision = 2; revision <= 3; revision++) {
        final draft = await restart();
        expect((await draft.save(client, cup(52))).statusCode, 409);
        expect(draft.conflictRow!['id'], revision);
        if (revision == 3) {
          await draft.resolveConflict(client, usePhone: false);
        }
      }
      expect((await restart()).latest, isNull);
    },
  );
}
