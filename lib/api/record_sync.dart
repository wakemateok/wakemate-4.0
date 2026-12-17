import 'dart:async';
import 'dart:convert';
import 'dart:math' show Random;

import 'package:my_app/api/authenticated_http.dart' as http;

String newOperationKey() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// One logical write can span multiple retries, but not a change of intent.
class RecordOperation {
  String? _signature;
  String? _key;

  String keyFor(Uri uri, String? body) {
    final signature = jsonEncode([uri.toString(), body]);
    if (signature != _signature) {
      _signature = signature;
      _key = newOperationKey();
    }
    return _key!;
  }
}

Future<List<Map<String, dynamic>>> activeRecords(
  http.Client client,
  Uri collection,
  String userId, {
  Duration timeout = const Duration(seconds: 60),
}) async {
  final uri = collection.replace(queryParameters: {'user_id': userId});
  final response = await client.get(uri).timeout(timeout);
  if (response.statusCode != 200) throw StateError('history_load_failed');
  final decoded = jsonDecode(utf8.decode(response.bodyBytes));
  if (decoded is! List) throw const FormatException('Invalid history response');
  final rows = decoded.cast<Map<String, dynamic>>();
  if (rows.any((row) => row['user_id'] != userId)) {
    throw StateError('unexpected_record_owner');
  }
  return rows
      .where(
        (row) =>
            row['is_active'] != false &&
            row['deleted_at'] == null &&
            row['invalidated_at'] == null,
      )
      .toList();
}

bool matchesRecordEdit(
  Map<String, dynamic> row,
  Map<String, dynamic> payload,
) => payload.entries.every((field) {
  final actual = row[field.key];
  if (field.key.endsWith('_time') || field.key == 'taking_timestamp') {
    final wanted = DateTime.tryParse(field.value.toString());
    final found = DateTime.tryParse(actual.toString());
    return wanted != null && found != null && wanted.isAtSameMomentAs(found);
  }
  return actual == field.value;
});

/// The URL identifies the immutable revision being edited. If the reply was
/// lost, verify only a direct, unambiguous successor, never a similar drink.
Future<http.Response> writeRecord({
  required http.Client client,
  required Uri collection,
  required String userId,
  required int id,
  required String operationKey,
  required Map<String, dynamic>? payload,
  Duration timeout = const Duration(seconds: 60),
  Future<void> Function()? onStale,
}) async {
  final uri = collection.resolve('$id');
  final headers = {'Idempotency-Key': operationKey};
  http.Response? response;
  try {
    final write =
        payload == null
            ? client.delete(uri, headers: headers)
            : client.put(
              uri,
              headers: {...headers, 'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            );
    response = await write.timeout(timeout);
    final status = response.statusCode;
    if (status != 404 && status != 408 && status != 409 && status < 500) {
      return response;
    }
  } on http.ClientException {
    // A connection failure does not establish whether the write committed.
  } on TimeoutException {
    // Reconcile below.
  }

  final rows = await activeRecords(
    client,
    collection,
    userId,
    timeout: const Duration(seconds: 20),
  );
  if (!rows.any((row) => row['id'] == id)) {
    final successors =
        rows.where((row) => row['edited_from_id'] == id).toList();
    final confirmed =
        payload == null
            ? successors.isEmpty
            : successors.length == 1 &&
                successors.single['id'] is int &&
                matchesRecordEdit(successors.single, payload);
    if (confirmed) {
      return http.Response(
        jsonEncode({
          'id': payload == null ? id : successors.single['id'],
          'status': 'success',
          'calculation': {'status': 'already_saved'},
        }),
        200,
      );
    }
    await onStale?.call();
  }
  if (response != null) return response;
  throw StateError('history_write_unconfirmed');
}
