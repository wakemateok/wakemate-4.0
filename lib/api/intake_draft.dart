import 'dart:convert';

import 'package:my_app/api/api_config.dart';
import 'package:my_app/api/record_sync.dart';
import 'package:my_app/api/authenticated_http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// One submission key per drink, including retries across route/app restarts.
class IntakeDraft {
  static final _url = Uri.parse('${ApiConfig.baseUrl}/users_intake/');
  static const _timeout = Duration(seconds: 20);
  final String _key;
  final _attempts = <String>{};
  int? _confirmedId;
  String? _editKey;
  // The last PUT may have committed. Its receipt must outlive further edits
  // to the desired value (latest), including edits made entirely offline.
  String? _sentEdit;
  Map<String, dynamic>? _conflictRow;
  Map<String, dynamic>? get conflictRow => _conflictRow;
  final SharedPreferences? _prefs;
  final String? _owner;
  String? _previous;
  String get _slot => 'pending_intake_v1_$_owner';

  IntakeDraft() : this._(null, null);
  IntakeDraft._(this._prefs, this._owner, [String? key])
    : _key = key ?? newOperationKey();

  // Newest first. Older releases stored one map instead of a list.
  List<Map<String, dynamic>> get _saved {
    if (_previous == null) return [];
    final decoded = jsonDecode(_previous!);
    return decoded is List
        ? decoded.cast<Map<String, dynamic>>()
        : [decoded as Map<String, dynamic>];
  }

  static Future<IntakeDraft> open(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final fresh = IntakeDraft._(prefs, userId);
    fresh._previous = prefs.getString(fresh._slot);
    // Validate all entries before the form offers them for selection.
    final saved = fresh.otherPending.toList();
    return saved.isEmpty ? fresh : saved.first;
  }

  Iterable<IntakeDraft> get otherPending =>
      _saved.where((entry) => entry['key'] != _key).map(_restore);

  IntakeDraft _restore(Map<String, dynamic> state) {
    final draft = IntakeDraft._(_prefs, _owner, state['key'] as String);
    draft._previous = _previous;
    draft._confirmedId = state['id'] as int?;
    draft._editKey = state['editKey'] as String?;
    for (final body in (state['attempts'] as List).cast<String>()) {
      final attempt = jsonDecode(body) as Map;
      if (attempt['user_id'] != _owner ||
          attempt['drink_name'] is! String ||
          attempt['caffeine_amount'] is! int ||
          attempt['taking_timestamp'] is! String ||
          DateTime.tryParse(attempt['taking_timestamp']) == null) {
        throw const FormatException('Invalid saved intake');
      }
      draft._attempts.add(body);
    }
    if (draft._editKey != null && draft._confirmedId != null) {
      // v1.2.28 kept the attempted edit in the last slot only.
      draft._sentEdit = state['sentEdit'] as String? ?? draft._attempts.last;
      if (jsonDecode(draft._sentEdit!)['user_id'] != _owner) {
        throw const FormatException('Invalid edit owner');
      }
    }
    if (draft._attempts.isEmpty) {
      throw const FormatException('Missing saved intake');
    }
    return draft;
  }

  Map<String, dynamic>? get latest =>
      _attempts.isEmpty
          ? null
          : jsonDecode(_attempts.last) as Map<String, dynamic>;

  bool matches(Map<String, dynamic> values) {
    final previous = latest;
    return previous != null &&
        previous.length == values.length &&
        values.entries.every((e) => previous[e.key] == e.value);
  }

  // Leave the previous receipt intact if the new form is abandoned.
  IntakeDraft startAnother() =>
      IntakeDraft._(_prefs, _owner).._previous = _previous;

  Future<void> _remember() async {
    final prefs = _prefs;
    if (prefs == null) return;
    // A late response must not restore a signed-out user's draft.
    if (prefs.getString(_slot) != _previous) throw StateError('Draft changed');
    final state = jsonEncode([
      {
        'key': _key,
        'attempts': _attempts.toList(),
        'id': _confirmedId,
        'editKey': _editKey,
        if (_sentEdit != null && _sentEdit != _attempts.last)
          'sentEdit': _sentEdit,
      },
      ..._saved.where((entry) => entry['key'] != _key),
    ]);
    try {
      await prefs.setString(_slot, state);
    } catch (_) {
      // Keep same-screen retries usable even if device storage is unavailable.
    }
    if (prefs.getString(_slot) == state) _previous = state;
  }

  Future<void> _clear() async {
    final prefs = _prefs;
    if (prefs != null &&
        _previous != null &&
        prefs.getString(_slot) == _previous) {
      try {
        final remaining =
            _saved.where((entry) => entry['key'] != _key).toList();
        if (remaining.isEmpty) {
          await prefs.remove(_slot);
        } else {
          await prefs.setString(_slot, jsonEncode(remaining));
        }
      } catch (_) {
        // A cache failure cannot turn a confirmed write into a failed save.
      }
    }
    _previous = prefs?.getString(_slot);
    _attempts.clear();
  }

  Future<http.Response> _post(http.Client client, String body) => client
      .post(
        _url,
        headers: {'Content-Type': 'application/json', 'Idempotency-Key': _key},
        body: body,
      )
      .timeout(_timeout);

  bool _conflict(http.Response response) {
    if (response.statusCode != 409) return false;
    final body = jsonDecode(response.body);
    return body is Map && body['detail'] == 'intake_submission_conflict';
  }

  /// Only an explicit choice can adopt a revision made by another device.
  /// The subsequent PUT still targets the exact version shown in the dialog.
  Future<http.Response> resolveConflict(
    http.Client client, {
    required bool usePhone,
  }) async {
    final row = _conflictRow;
    final desired = latest;
    if (row == null || desired == null) throw StateError('No conflict');
    _conflictRow = null;
    if (!usePhone) {
      await _clear();
      return _confirmed(row);
    }
    _confirmedId = row['id'] as int;
    _sentEdit = null;
    _editKey = null;
    return save(client, desired);
  }

  Future<http.Response> save(
    http.Client client,
    Map<String, dynamic> values,
  ) async {
    if (_owner != null && values['user_id'] != _owner) {
      throw StateError('Draft owner changed');
    }
    _conflictRow = null;
    final body = jsonEncode(values);
    final first = _attempts.isEmpty;
    if (_confirmedId != null) _attempts.clear();
    _attempts.remove(body);
    _attempts.add(body);
    // An offline edit cannot tell us which earlier POST actually committed.
    await _remember();
    final response = await _send(client, values, body);
    if (response.statusCode == 200 ||
        (first && [400, 422].contains(response.statusCode))) {
      await _clear();
    }
    return response;
  }

  Future<http.Response> _send(
    http.Client client,
    Map<String, dynamic> values,
    String body,
  ) async {
    if (_confirmedId == null) {
      final result = await _post(client, body);
      if (!_conflict(result)) return result;

      // A conflict proves this key is bound. Only a server replay receipt
      // can identify the original row; never guess by drink name or time.
      // Start with the original payload. Bound network work per manual retry,
      // retiring only candidates explicitly rejected by the server.
      for (final prior in _attempts.where((s) => s != body).take(3).toList()) {
        final receipt = await _post(client, prior);
        if (_conflict(receipt)) {
          _attempts.remove(prior);
          await _remember();
          continue;
        }
        if (receipt.statusCode != 200) return result;
        final data = jsonDecode(receipt.body);
        if (data is! Map ||
            data['id'] is! int ||
            data['calculation'] is! Map ||
            data['calculation']['status'] != 'already_saved') {
          return result;
        }
        _confirmedId = data['id'] as int;
        _attempts
          ..clear()
          ..add(body);
        break;
      }
      if (_confirmedId == null) return result;
    }
    final owner = values['user_id'] as String;
    final changes = Map.of(values)..remove('user_id');
    final sent = _sentEdit;
    if (sent != null && !matchesRecordEdit(jsonDecode(sent), changes)) {
      final check = await _resolveEdit(client, owner, changes, sent);
      if (check != null) return check;
      _editKey = null;
    }
    if (_editKey == null) {
      _editKey = newOperationKey();
      _sentEdit = body;
      // Persist target, operation and payload together before sending.
      await _remember();
    }
    final result = await writeRecord(
      client: client,
      collection: _url,
      userId: owner,
      id: _confirmedId!,
      operationKey: _editKey!,
      payload: changes,
      timeout: _timeout,
    );
    // A manual history edit can be several revisions past an old draft.
    // Compare the linked active version, never a lookalike from the day list.
    if (result.statusCode == 409 &&
        jsonDecode(result.body)['detail'] == 'record_version_conflict') {
      final row = await _current(client, owner);
      if (row != null && matchesRecordEdit(row, changes)) {
        return _confirmed(row);
      }
      _conflictRow = row;
    }
    return result;
  }

  http.Response _confirmed(Map<String, dynamic> row) => http.Response(
    jsonEncode({
      'status': 'success',
      'id': row['id'],
      'calculation': {'status': 'already_saved'},
    }),
    200,
  );

  Future<Map<String, dynamic>?> _current(
    http.Client client,
    String owner,
  ) async {
    final url = _url
        .resolve('$_confirmedId')
        .replace(queryParameters: {'user_id': owner});
    final response = await client.get(url).timeout(_timeout);
    if (response.statusCode == 404 || response.statusCode == 409) return null;
    if (response.statusCode != 200) throw StateError('history_load_failed');
    final row = jsonDecode(utf8.decode(response.bodyBytes));
    if (row is! Map<String, dynamic> ||
        row['user_id'] != owner ||
        row['id'] is! int ||
        row['drink_name'] is! String ||
        row['caffeine_amount'] is! int ||
        DateTime.tryParse(row['taking_timestamp'].toString()) == null ||
        row['is_active'] != true ||
        row['deleted_at'] != null ||
        row['invalidated_at'] != null) {
      throw StateError('unexpected_intake_version');
    }
    return row;
  }

  // null permits a write only to the original version or to a revision
  // proven by this phone's exact operation receipt.
  Future<http.Response?> _resolveEdit(
    http.Client client,
    String owner,
    Map<String, dynamic> changes,
    String sent,
  ) async {
    final row = await _current(client, owner);
    final conflict = http.Response('{"detail":"record_version_conflict"}', 409);
    if (row == null) return conflict;
    if (matchesRecordEdit(row, changes)) return _confirmed(row);
    if (row['id'] == _confirmedId) return null;
    final prior = jsonDecode(sent) as Map<String, dynamic>..remove('user_id');
    if (row['edited_from_id'] != _confirmedId ||
        !matchesRecordEdit(row, prior)) {
      _conflictRow = row;
      return conflict;
    }

    // The parent is immutable and already inactive. Replaying the original
    // PUT can only retrieve its receipt or conflict, never write a stale dose.
    final receipt = await client
        .put(
          _url.resolve('$_confirmedId'),
          headers: {
            'Idempotency-Key': _editKey!,
            'Content-Type': 'application/json',
          },
          body: jsonEncode(prior),
        )
        .timeout(_timeout);
    if (receipt.statusCode == 409) _conflictRow = row;
    if (receipt.statusCode != 200) return receipt;
    final data = jsonDecode(receipt.body);
    if (data is! Map ||
        data['id'] != row['id'] ||
        data['calculation'] is! Map ||
        data['calculation']['status'] != 'already_saved') {
      return conflict;
    }
    _confirmedId = row['id'] as int;
    return null;
  }
}
