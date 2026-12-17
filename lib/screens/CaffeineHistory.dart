import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/api/home_data.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/utils/recommendation_deduplication.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'CaffeineRecommendationPage.dart';
import 'package:my_app/widgets/app_page_route.dart';
import 'package:my_app/widgets/record_styles.dart';
import 'drink_match_page.dart';

class CaffeineHistoryPage extends StatefulWidget {
  final String userId;
  final DateTime selectedDate;
  final List<Map<String, dynamic>>? confirmedEntries;
  final HomeRepository? repository;

  const CaffeineHistoryPage({
    super.key,
    required this.userId,
    required this.selectedDate,
    this.confirmedEntries,
    this.repository,
  });

  @override
  State<CaffeineHistoryPage> createState() => _CaffeineHistoryPageState();
}

class _CaffeineHistoryPageState extends State<CaffeineHistoryPage> {
  final Color _primaryColor = const Color(0xFF1F3D5B);
  final Color _accentColor = const Color(0xFF5E91B3);
  final Color _backgroundColor = const Color(0xFFF0F2F5);
  final Color _cardColor = Colors.white;
  final Color _textColor = const Color(0xFF424242);

  List<dynamic> _allData = [];
  bool _loading = true;
  bool _loadFailed = false, _recalculating = false;
  late final HomeRepository _repository;
  List<Map<String, dynamic>>? _confirmedEntries;
  bool _refreshServer = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? HomeRepository();
    _confirmedEntries = widget.confirmedEntries;
    _loadData();
  }

  @override
  void dispose() {
    if (widget.repository == null) _repository.close();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (mounted) setState(() => _loading = true);

    List<Map<String, dynamic>> cached = [];
    var failed = false;
    var serverFailed = false;
    if (_refreshServer) {
      try {
        final snapshot = await _repository.load(widget.userId);
        if (snapshot.calculationFailed)
          throw StateError('recommendation_refresh_failed');
        _confirmedEntries = snapshot.recommendations;
      } catch (_) {
        _confirmedEntries = [];
        serverFailed = true;
      }
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final decoded = jsonDecode(
        prefs.getString('caffeine_recommendations_${widget.userId}') ?? '[]',
      );
      if (decoded is! List) {
        throw const FormatException('Invalid recommendation cache');
      }
      cached = recommendationMapsFrom(decoded);
    } catch (error) {
      failed = true;
      debugPrint('Recommendation history cache could not be loaded: $error');
    }
    final now = taipeiNow();
    final entries = dedupeRecommendations(
      filterActiveRecommendations([
        ...cached.where(
          (row) => recommendationTiming(row)?.isBefore(now) == true,
        ),
        ...?_confirmedEntries,
      ]).where(
        (row) => row['user_id'] == null || row['user_id'] == widget.userId,
      ),
    );
    if (mounted) {
      setState(() {
        _allData = entries;
        _loadFailed = serverFailed || (failed && _confirmedEntries == null);
        _loading = false;
      });
    }
  }

  DateTime? _parseAndLocalize(String? datetimeStr) {
    return apiTimestampToTaipei(datetimeStr);
  }

  List<dynamic> _filterSelectedDateData() {
    if (_allData.isEmpty) return [];

    return dedupeRecommendations(
      filterRecommendationsForDate(
        recommendationMapsFrom(_allData),
        widget.selectedDate,
      ),
    );
  }

  Widget _buildDataRow({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Row(
      children: [
        Icon(icon, color: _accentColor, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            "$title: $content",
            style: TextStyle(fontSize: 16, color: _textColor),
          ),
        ),
      ],
    );
  }

  Future<void> _recalculateSelectedDate() async {
    if (_recalculating) return;
    setState(() {
      _recalculating = true;
      _confirmedEntries = [];
      _refreshServer = true;
    });
    final navigator = Navigator.of(context);
    await navigator.push(
      appPageRoute<void>(
        context,
        CaffeineRecommendationPage(
          userId: widget.userId,
          selectedDate: widget.selectedDate,
          forceRecalculate: true,
          repository: _repository,
        ),
        immediate: true,
      ),
    );
    if (mounted) {
      setState(() => _recalculating = false);
      await _loadData();
    }
  }

  Widget _buildRecalculateButton(AppLocalizations l10n) {
    return ElevatedButton.icon(
      onPressed: _recalculating ? null : _recalculateSelectedDate,
      icon: const Icon(Icons.auto_graph),
      label: Text(l10n.calculateAgain),
      style: RecordStyles.save,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final historyForSelectedDate = _filterSelectedDateData();
    final hasHistory = historyForSelectedDate.isNotEmpty;
    final formattedDate = DateFormat('yyyy/MM/dd').format(widget.selectedDate);

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(
          '${l10n.recommendationHistory} $formattedDate',
          style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                l10n.recommendationHistoryNotice,
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child:
                  _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _loadFailed
                      ? Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.networkError,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                key: const ValueKey(
                                  'recommendation-history-retry',
                                ),
                                onPressed: _loadData,
                                icon: const Icon(Icons.refresh),
                                label: Text(l10n.retry),
                              ),
                            ],
                          ),
                        ),
                      )
                      : hasHistory
                      ? ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: historyForSelectedDate.length + 1,
                        itemBuilder: (context, index) {
                          if (index == historyForSelectedDate.length) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                top: 4,
                                bottom: 20,
                              ),
                              child: Center(
                                child: _buildRecalculateButton(l10n),
                              ),
                            );
                          }

                          final item = historyForSelectedDate[index];
                          final recommendedTimingStr =
                              item['recommended_caffeine_intake_timing']
                                  ?.toString() ??
                              '';
                          final recommendedAmount =
                              item['recommended_caffeine_amount'] ?? 'N/A';

                          final localDateTime = _parseAndLocalize(
                            recommendedTimingStr,
                          );
                          final formattedTime =
                              localDateTime != null
                                  ? DateFormat('HH:mm').format(localDateTime)
                                  : 'N/A';

                          return Card(
                            color: _cardColor,
                            elevation: 4,
                            margin: const EdgeInsets.only(bottom: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${l10n.recommendationItem} #${index + 1}',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: _primaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildDataRow(
                                    icon: Icons.access_time_filled,
                                    title: l10n.recommendedTiming,
                                    content: formattedTime,
                                  ),
                                  const SizedBox(height: 12),
                                  _buildDataRow(
                                    icon: Icons.local_cafe,
                                    title: l10n.recommendedAmount,
                                    content: '$recommendedAmount mg',
                                  ),
                                  if (localDateTime != null &&
                                      recommendedAmount is num &&
                                      recommendedAmount > 0 &&
                                      recommendedAmount <= 500)
                                    TextButton.icon(
                                      icon: const Icon(Icons.coffee_outlined),
                                      label: Text(l10n.stickCatalog),
                                      onPressed: () async {
                                        final saved = await Navigator.of(
                                          context,
                                        ).push<bool>(
                                          MaterialPageRoute(
                                            builder:
                                                (_) => DrinkMatchPage(
                                                  userId: widget.userId,
                                                  targetMg:
                                                      recommendedAmount
                                                          .toDouble(),
                                                  recommendedAt: localDateTime,
                                                ),
                                          ),
                                        );
                                        if (saved == true && mounted) {
                                          setState(() => _refreshServer = true);
                                          await _loadData();
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                      : Center(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.coffee_outlined,
                                  size: 80,
                                  color: _accentColor.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  l10n.noRecommendationsForDate,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: _textColor.withValues(alpha: 0.7),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.noRecommendationBody,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _textColor.withValues(alpha: 0.5),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 30),
                                _buildRecalculateButton(l10n),
                              ],
                            ),
                          ),
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
