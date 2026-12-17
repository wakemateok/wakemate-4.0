import 'dart:async';
import 'dart:convert';

import 'package:my_app/api/authenticated_http.dart' as http;
import 'package:my_app/api/record_sync.dart';
import 'package:intl/intl.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/services/recommendation_invalidation.dart';
import 'package:my_app/api/recommendation_failure.dart';

class RecordSaveException implements Exception {
  const RecordSaveException(this.code, [this.detail]);
  final String code;
  final Map<String, dynamic>? detail;
}

Future<void> replaceDayRecords({
  required String baseUrl,
  required String endpoint,
  required String userId,
  required DateTime selectedDate,
  required List<Map<String, String>> periods,
  http.Client? client,
  RecordOperation? operation,
  List<int>? expectedIds,
  Duration timeout = const Duration(seconds: 90),
}) async {
  final transport = client ?? http.authenticatedClient();
  final body = jsonEncode({
    'user_id': userId,
    'day': DateFormat('yyyy-MM-dd').format(selectedDate),
    'periods': periods,
    if (expectedIds != null) 'expected_ids': expectedIds,
  });
  final uri = Uri.parse('$baseUrl/$endpoint/replace_day');
  final key = (operation ?? RecordOperation()).keyFor(uri, body);
  try {
    // This endpoint is idempotent. Never fall back to deleting records locally.
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await transport
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Idempotency-Key': key,
              },
              body: body,
            )
            .timeout(timeout);
        if ([502, 503, 504].contains(response.statusCode) && attempt == 0) {
          continue;
        }
        if (response.statusCode == 404 || response.statusCode == 405) {
          throw const RecordSaveException('server_update_required');
        }
        Map<String, dynamic> decoded;
        try {
          decoded =
              jsonDecode(utf8.decode(response.bodyBytes))
                  as Map<String, dynamic>;
        } catch (_) {
          throw const RecordSaveException('server_unavailable');
        }
        if (response.statusCode != 200 || decoded['status'] != 'success') {
          final detail = decoded['detail'];
          throw RecordSaveException(
            detail is Map
                ? detail['type']?.toString() ?? 'save_failed'
                : detail?.toString() ?? 'save_failed',
            detail is Map ? Map<String, dynamic>.from(detail) : null,
          );
        }
        if (decoded['changed'] != false) {
          await invalidateFutureRecommendations(userId: userId);
        }
        return;
      } on TimeoutException {
        if (attempt == 1) throw const RecordSaveException('unconfirmed');
      } on http.ClientException {
        if (attempt == 1) throw const RecordSaveException('unconfirmed');
      }
    }
  } finally {
    if (client == null) transport.close();
  }
}

String recordSaveErrorText(Object error, AppLocalizations l10n) {
  final language = l10n.localeName.split('_').first;
  String text(String zh, String en, String id) =>
      language == 'id'
          ? id
          : language == 'en'
          ? en
          : zh;
  final code = error is RecordSaveException ? error.code : 'unconfirmed';
  switch (code) {
    case 'record_version_conflict':
    case 'operation_conflict':
      return text(
        '紀錄已變更。請回首頁重新整理，確認後再修改。',
        'Records changed. Refresh Home and check before editing again.',
        'Catatan berubah. Segarkan beranda dan periksa sebelum mengedit lagi.',
      );
    case 'sleep_wake_overlap':
      final failure = RecommendationFailure(
        code,
        error is RecordSaveException ? error.detail : null,
      );
      return '${failure.message(language)}\n${text('這次沒存好，原本的紀錄沒變。', 'This input was not saved. Existing records were not changed.', 'Isian ini belum disimpan. Catatan lama tidak diubah.')}';
    case 'periods_overlap':
      return text(
        '這個時段和其他紀錄重疊了。改好再存，原本的紀錄沒變。',
        'Periods overlap with another record. Adjust the times and save again. Existing records were not changed.',
        'Waktu bertumpang tindih dengan catatan lain. Sesuaikan lalu simpan lagi. Catatan lama tidak diubah.',
      );
    case 'record_date_mismatch':
      return text(
        '清醒時段要從你選的那天開始，可以到隔天結束。',
        'The wake period must start on the selected date. It can end on the next day.',
        'Waktu terjaga harus dimulai pada tanggal yang dipilih. Waktu selesai boleh pada hari berikutnya.',
      );
    case 'server_update_required':
      return text(
        '伺服器還在更新，晚點再試。原本的紀錄沒變。',
        'The server update is not ready. Please try later. Existing records were not changed.',
        'Pembaruan server belum siap. Coba lagi nanti. Catatan lama tidak diubah.',
      );
    case 'invalid_time_range':
      return l10n.endAfterStart;
    default:
      return text(
        '還不確定有沒有存好，你填的內容還在。檢查網路再存一次，不會多出相同紀錄。',
        'Saving could not be confirmed. Your input is preserved. Check the connection and save again; the same data will not be duplicated.',
        'Penyimpanan belum dapat dikonfirmasi. Isian tetap tersimpan di layar. Periksa koneksi lalu simpan lagi; data yang sama tidak akan digandakan.',
      );
  }
}
