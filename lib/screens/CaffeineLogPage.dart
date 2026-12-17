import 'package:my_app/api/intake_draft.dart';
import 'package:my_app/widgets/record_styles.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;

import 'package:flutter/material.dart';
import 'package:my_app/config/app_release.dart';
import 'package:my_app/utils/catalog_labels.dart';
import 'package:my_app/utils/review_text.dart';
import 'package:my_app/widgets/taipei_datetime_picker.dart';
import 'package:my_app/api/authenticated_http.dart' as http;
import 'package:intl/intl.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/services/recommendation_invalidation.dart';

import '../data/ntu_hospital_caffeine_catalog.dart';
import '../data/coffee_sticks.dart';
import '../utils/coffee_stick_labels.dart';

enum _CaffeineEntryMode { catalog, estimator }

enum _MeasureType { volume, serving, manual }

class _DrinkType {
  const _DrinkType({
    required this.id,
    required this.icon,
    required this.measureType,
    this.mgPerMl,
    this.mgPerServing,
    this.supportsStrength = false,
  });

  final String id;
  final IconData icon;
  final _MeasureType measureType;
  final double? mgPerMl;
  final int? mgPerServing;
  final bool supportsStrength;
}

class _VolumeOption {
  const _VolumeOption(this.id, this.label, this.ml);

  final String id;
  final String label;
  final int ml;
}

class _ServingOption {
  const _ServingOption(this.count, this.label);

  final int count;
  final String label;
}

class _StrengthOption {
  const _StrengthOption(this.id, this.multiplier);

  final String id;
  final double multiplier;
}

class CaffeineLogPage extends StatefulWidget {
  final String userId;
  final DateTime selectedDate;
  final http.Client? client;
  final String? initialCatalogId;
  final double initialPortion;
  final DateTime? initialTimestamp;
  final CoffeeStick? initialStick;

  const CaffeineLogPage({
    super.key,
    required this.userId,
    required this.selectedDate,
    this.client,
    this.initialCatalogId,
    this.initialPortion = 1,
    this.initialTimestamp,
    this.initialStick,
  });

  @override
  State<CaffeineLogPage> createState() => _CaffeineLogPageState();
}

class _CaffeineLogPageState extends State<CaffeineLogPage> {
  bool _isSaving = false;
  String? _saveError;
  IntakeDraft _draft = IntakeDraft();
  bool _restoring = false;
  bool _resumedDraft = false;
  bool _restoreFailed = false;
  bool _showingValidation = false;

  final TextEditingController caffeineController = TextEditingController();
  final TextEditingController drinkNameController = TextEditingController();
  final TextEditingController takingTimeController = TextEditingController();

  static const int _maxSingleCaffeineMg = 500;

  static const List<_DrinkType> _drinkTypes = [
    _DrinkType(
      id: 'brewed_coffee',
      icon: Icons.local_cafe_outlined,
      measureType: _MeasureType.volume,
      mgPerMl: 0.50,
      supportsStrength: true,
    ),
    _DrinkType(
      id: 'instant_coffee',
      icon: Icons.coffee_maker_outlined,
      measureType: _MeasureType.volume,
      mgPerMl: 0.30,
      supportsStrength: true,
    ),
    _DrinkType(
      id: 'capsule_espresso',
      icon: Icons.coffee_outlined,
      measureType: _MeasureType.serving,
      mgPerServing: 70,
    ),
    _DrinkType(
      id: 'capsule_lungo',
      icon: Icons.coffee_outlined,
      measureType: _MeasureType.serving,
      mgPerServing: 95,
    ),
    _DrinkType(
      id: 'espresso',
      icon: Icons.local_cafe,
      measureType: _MeasureType.serving,
      mgPerServing: 70,
    ),
    _DrinkType(
      id: 'black_tea',
      icon: Icons.emoji_food_beverage_outlined,
      measureType: _MeasureType.volume,
      mgPerMl: 0.20,
    ),
    _DrinkType(
      id: 'green_tea',
      icon: Icons.emoji_food_beverage,
      measureType: _MeasureType.volume,
      mgPerMl: 0.15,
    ),
    _DrinkType(
      id: 'energy_drink',
      icon: Icons.bolt_outlined,
      measureType: _MeasureType.volume,
      mgPerMl: 0.32,
    ),
    _DrinkType(
      id: 'caffeinated_soda',
      icon: Icons.local_drink_outlined,
      measureType: _MeasureType.volume,
      mgPerMl: 0.10,
    ),
    _DrinkType(
      id: 'other',
      icon: Icons.edit_note_outlined,
      measureType: _MeasureType.manual,
    ),
  ];

  static const List<_VolumeOption> _volumeOptions = [
    _VolumeOption('small', '<150 ml', 120),
    _VolumeOption('medium', '240 ml', 240),
    _VolumeOption('large', '360 ml', 360),
    _VolumeOption('xlarge', '480+ ml', 540),
  ];

  static const List<_ServingOption> _servingOptions = [
    _ServingOption(1, '1'),
    _ServingOption(2, '2'),
    _ServingOption(3, '3+'),
  ];

  static const List<_StrengthOption> _strengthOptions = [
    _StrengthOption('light', 0.8),
    _StrengthOption('normal', 1.0),
    _StrengthOption('strong', 1.2),
  ];

  String _selectedDrinkId = 'brewed_coffee';
  String _selectedVolumeId = 'medium';
  int _selectedServingCount = 1;
  String _selectedStrengthId = 'normal';
  bool _isUncertain = false;
  _CaffeineEntryMode _entryMode = _CaffeineEntryMode.catalog;
  String _selectedCatalogBrand = ntuHospitalCaffeineCatalog.first.brand;
  String _selectedCatalogId = ntuHospitalCaffeineCatalog.first.id;
  double _catalogPortion = 1;
  static const _stickGroup = '__coffee_sticks__';
  CoffeeStick _stick = coffeeSticks.first;
  final _quantity = TextEditingController();
  bool get _loggingStick =>
      _entryMode == _CaffeineEntryMode.catalog &&
      _selectedCatalogBrand == _stickGroup;
  double? get _actualSticks => CoffeeStick.parseActual(_quantity.text);

  @override
  void initState() {
    super.initState();
    if (widget.initialStick != null) {
      _stick = widget.initialStick!;
      _selectedCatalogBrand = _stickGroup;
    }
    final now = widget.initialTimestamp ?? taipeiNow();
    if (widget.initialCatalogId != null) {
      for (final item in ntuHospitalCaffeineCatalog) {
        if (item.id == widget.initialCatalogId) {
          _selectedCatalogId = item.id;
          _selectedCatalogBrand = item.brand;
          if ([1.0, .75, .5, .25].contains(widget.initialPortion))
            _catalogPortion = widget.initialPortion;
        }
      }
    }
    final initialTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      now.hour,
      now.minute,
    );
    takingTimeController.text = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(initialTime);
    _syncEstimatedAmountToController();
    for (final controller in [
      _quantity,
      takingTimeController,
      caffeineController,
      drinkNameController,
    ]) {
      controller.addListener(_dismissValidation);
    }
    if (AppRelease.protocol == 'pvtb') _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    _restoring = true;
    try {
      final draft = await IntakeDraft.open(widget.userId);
      if (!mounted) return;
      _draft = draft;
      _resumedDraft = draft.latest != null;
      _restoreFailed = false;
    } catch (_) {
      _restoreFailed = true;
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  void dispose() {
    caffeineController.dispose();
    _quantity.dispose();
    drinkNameController.dispose();
    takingTimeController.dispose();
    super.dispose();
  }

  _DrinkType get _selectedDrink =>
      _drinkTypes.firstWhere((drink) => drink.id == _selectedDrinkId);

  _VolumeOption get _selectedVolume =>
      _volumeOptions.firstWhere((option) => option.id == _selectedVolumeId);

  _ServingOption get _selectedServing => _servingOptions.firstWhere(
    (option) => option.count == _selectedServingCount,
  );

  _StrengthOption get _selectedStrength =>
      _strengthOptions.firstWhere((option) => option.id == _selectedStrengthId);

  CaffeineCatalogItem get _selectedCatalogItem => ntuHospitalCaffeineCatalog
      .firstWhere((item) => item.id == _selectedCatalogId);

  List<String> get _catalogBrands =>
      ntuHospitalCaffeineCatalog.map((item) => item.brand).toSet().toList();

  List<CaffeineCatalogItem> get _filteredCatalogItems =>
      ntuHospitalCaffeineCatalog
          .where((item) => item.brand == _selectedCatalogBrand)
          .toList();

  bool get _isZh => AppLocalizations.of(context)!.localeName.startsWith('zh');
  String get _languageCode => AppLocalizations.of(context)!.localeName;
  bool get _isId => AppLocalizations.of(context)!.localeName.startsWith('id');

  String get _caffeineOutOfRangeMessage {
    if (_isId) {
      return 'Jumlah kafein per catatan harus 1-$_maxSingleCaffeineMg mg. Jika memang lebih tinggi, pisahkan menjadi beberapa catatan atau periksa kembali input.';
    }
    if (_isZh) {
      return '每筆限 1 到 $_maxSingleCaffeineMg mg。請看看份量或數字有沒有填錯。';
    }
    return 'Caffeine amount must be 1-$_maxSingleCaffeineMg mg per entry. If it is higher, split it into multiple records or check the input.';
  }

  String _localizedCatalogProductName(CaffeineCatalogItem item) =>
      catalogProductName(item, _languageCode);
  String _localizedCatalogSizeLabel(CaffeineCatalogItem item) =>
      catalogSizeLabel(item, _languageCode);

  String _localizedCatalogDisplayName(CaffeineCatalogItem item) {
    return '${_localizedCatalogProductName(item)} ${_localizedCatalogSizeLabel(item)}';
  }

  String _localizedCatalogSourceName(CaffeineCatalogItem item) =>
      catalogSourceName(item, _languageCode);

  String _localizedCatalogLocationHint(CaffeineCatalogItem item) {
    if (_isZh) return item.locationHint;
    if (_isId) {
      if (item.brand == 'CITY CAFE') {
        return '7-ELEVEN di Lantai 1 Gedung Timur RS NTU dan Stasiun MRT NTU Hospital';
      }
      if (item.brand == "Let’s Café") {
        return 'FamilyMart RS NTU B1 dan gerai FamilyMart sekitar RS NTU';
      }
      if (item.brand == 'Starbucks') {
        return 'Starbucks RS NTU B1 dan gerai sekitar RS NTU';
      }
    } else {
      if (item.brand == 'CITY CAFE') {
        return '7-ELEVEN at NTU Hospital East Site 1F and NTU Hospital MRT Station';
      }
      if (item.brand == "Let’s Café") {
        return 'FamilyMart NTU Hospital B1 and nearby FamilyMart stores';
      }
      if (item.brand == 'Starbucks') {
        return 'Starbucks NTU Hospital B1 and nearby stores';
      }
    }
    return item.locationHint;
  }

  String _localizedCatalogNote(CaffeineCatalogItem item) {
    if (item.note.isEmpty || _isZh) return item.note;
    if (_isId) return item.note;
    return item.note;
  }

  String _drinkLabel(_DrinkType drink) {
    if (_isId) {
      return switch (drink.id) {
        'brewed_coffee' => 'Kopi seduh',
        'instant_coffee' => 'Kopi instan',
        'capsule_espresso' => 'Kapsul espresso',
        'capsule_lungo' => 'Kapsul lungo',
        'espresso' => 'Espresso',
        'black_tea' => 'Teh hitam',
        'green_tea' => 'Teh hijau',
        'energy_drink' => 'Minuman energi',
        'caffeinated_soda' => 'Soda berkafein',
        _ => AppLocalizations.of(context)!.otherDrink,
      };
    }

    if (_isZh) {
      return switch (drink.id) {
        'brewed_coffee' => '現煮咖啡',
        'instant_coffee' => '即溶咖啡',
        'capsule_espresso' => '膠囊咖啡 Espresso',
        'capsule_lungo' => '膠囊咖啡 Lungo',
        'espresso' => 'Espresso',
        'black_tea' => '紅茶',
        'green_tea' => '綠茶',
        'energy_drink' => '能量飲料',
        'caffeinated_soda' => '含咖啡因氣泡飲',
        _ => AppLocalizations.of(context)!.otherDrink,
      };
    }

    return switch (drink.id) {
      'brewed_coffee' => 'Brewed coffee',
      'instant_coffee' => 'Instant coffee',
      'capsule_espresso' => 'Capsule espresso',
      'capsule_lungo' => 'Capsule lungo',
      'espresso' => 'Espresso',
      'black_tea' => 'Black tea',
      'green_tea' => 'Green tea',
      'energy_drink' => 'Energy drink',
      'caffeinated_soda' => 'Caffeinated soda',
      _ => AppLocalizations.of(context)!.otherDrink,
    };
  }

  String _servingUnit(_DrinkType drink) {
    if (drink.id.startsWith('capsule')) {
      if (_isId) return 'kapsul';
      if (_isZh) return '顆';
      return 'capsule';
    }
    return 'shot';
  }

  String _strengthLabel(_StrengthOption option) {
    final l10n = AppLocalizations.of(context)!;
    return switch (option.id) {
      'light' => l10n.light,
      'strong' => l10n.strong,
      _ => l10n.normal,
    };
  }

  int get _estimatedCaffeineAmount {
    if (_loggingStick) {
      final raw = (_actualSticks ?? 0) * _stick.mg;
      if (raw > _maxSingleCaffeineMg) return _maxSingleCaffeineMg + 1;
      return raw.round();
    }
    if (_entryMode == _CaffeineEntryMode.catalog) {
      return (_selectedCatalogItem.caffeineMg * _catalogPortion).round();
    }

    final drink = _selectedDrink;
    switch (drink.measureType) {
      case _MeasureType.volume:
        final baseMg = _selectedVolume.ml * (drink.mgPerMl ?? 0);
        final multiplier =
            drink.supportsStrength ? _selectedStrength.multiplier : 1.0;
        return (baseMg * multiplier).round();
      case _MeasureType.serving:
        return (drink.mgPerServing ?? 0) * _selectedServingCount;
      case _MeasureType.manual:
        return int.tryParse(caffeineController.text.trim()) ?? 0;
    }
  }

  String get _amountDescription {
    final drink = _selectedDrink;
    switch (drink.measureType) {
      case _MeasureType.volume:
        final strengthText =
            drink.supportsStrength
                ? ' ${_strengthLabel(_selectedStrength)}'
                : '';
        return '${_selectedVolume.label}$strengthText';
      case _MeasureType.serving:
        return '${_selectedServing.label} ${_servingUnit(drink)}';
      case _MeasureType.manual:
        return AppLocalizations.of(context)!.manualInput;
    }
  }

  String get _drinkNameForSubmit {
    final l10n = AppLocalizations.of(context)!;
    if (_loggingStick) {
      return stickLogLabel(_stick, _actualSticks ?? 0, l10n);
    }
    if (_entryMode == _CaffeineEntryMode.catalog) {
      final item = _selectedCatalogItem;
      final estimateTag = item.isEstimate ? ' (${l10n.manualEstimate})' : '';
      final portion =
          _catalogPortion == 1
              ? ''
              : _catalogPortion == .5
              ? ' (1/2)'
              : _catalogPortion == .25
              ? ' (1/4)'
              : ' (3/4)';
      return '${item.brand} ${_localizedCatalogDisplayName(item)}$portion$estimateTag';
    }

    final drink = _selectedDrink;
    if (drink.measureType == _MeasureType.manual) {
      final name = drinkNameController.text.trim();
      return name.isEmpty ? l10n.otherDrink : name;
    }

    final uncertainty = _isUncertain ? ' (${l10n.uncertainAmount})' : '';
    return '${_drinkLabel(drink)} $_amountDescription$uncertainty';
  }

  void _syncEstimatedAmountToController() {
    if (_entryMode == _CaffeineEntryMode.catalog ||
        _selectedDrink.measureType != _MeasureType.manual) {
      caffeineController.text = _estimatedCaffeineAmount.toString();
    }
  }

  void _dismissValidation() {
    if (!_showingValidation || !mounted) return;
    _showingValidation = false;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
  }

  void _showSnackBar(String message, {Color color = Colors.red}) {
    if (!mounted) return;
    _dismissValidation();
    _showingValidation = color == Colors.red;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              color == Colors.green || color == const Color(0xFF8BB9A1)
                  ? Icons.check_circle_outline
                  : Icons.error_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _pickDateTime(TextEditingController controller) async {
    DateTime initial;
    try {
      initial = parseTaipeiInput(controller.text);
    } catch (_) {
      initial = widget.selectedDate;
    }
    final selected = await showTaipeiDateTimePicker(context, initial: initial);
    if (selected == null || !mounted) return;
    controller.text = DateFormat('yyyy-MM-dd HH:mm').format(selected);
  }

  String formatToISO8601(String time) => taipeiInputToUtcIso(time);

  String _pendingText(String zh, String en, String id) =>
      _isZh
          ? zh
          : _isId
          ? id
          : en;

  String _pendingDescription(Map<String, dynamic> drink) {
    final time = DateTime.parse(
      drink['taking_timestamp'],
    ).toUtc().add(taipeiUtcOffset);
    final name = drink['drink_name'] as String;
    final label =
        localizedStickHistory(name, AppLocalizations.of(context)!) ?? name;
    return "${DateFormat('yyyy-MM-dd HH:mm').format(time)}\n$label · ${drink['caffeine_amount']} mg";
  }

  String get _newDrinkLabel =>
      _pendingText('另記一杯', 'New drink', 'Minuman baru');

  Widget _pendingNotice(AppLocalizations l10n) {
    final previous = _draft.latest!;
    final choices = [_draft, ..._draft.otherPending];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _pendingText(
              '還沒確認是否存好',
              'Save not confirmed',
              'Penyimpanan belum dikonfirmasi',
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (choices.length == 1)
            Text(_pendingDescription(previous))
          else
            DropdownButton<IntakeDraft>(
              key: const ValueKey('intake-pending-drinks'),
              value: _draft,
              isExpanded: true,
              itemHeight: null,
              items: [
                for (final draft in choices)
                  DropdownMenuItem(
                    value: draft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(_pendingDescription(draft.latest!)),
                    ),
                  ),
              ],
              onChanged:
                  _isSaving
                      ? null
                      : (draft) {
                        if (draft == null) return;
                        setState(() {
                          _draft = draft;
                          _saveError = null;
                        });
                      },
            ),
          Wrap(
            spacing: 12,
            children: [
              FilledButton(
                key: const ValueKey('intake-retry-previous'),
                onPressed: _isSaving ? null : () => _saveDrink(previous),
                child: Text(l10n.retry),
              ),
              TextButton(
                key: const ValueKey('intake-new-drink'),
                onPressed:
                    _isSaving
                        ? null
                        : () => setState(() {
                          _draft = _draft.startAnother();
                          _resumedDraft = false;
                          _saveError = null;
                        }),
                child: Text(_newDrinkLabel),
              ),
            ],
          ),
          const Divider(),
        ],
      ),
    );
  }

  Future<bool?> _chooseDrink() => showDialog<bool>(
    context: context,
    builder:
        (dialogContext) => AlertDialog(
          scrollable: true,
          title: Text(
            _pendingText(
              '這是同一杯嗎？',
              'Is this the same drink?',
              'Ini minuman yang sama?',
            ),
          ),
          content: Text(_pendingDescription(_draft.latest!)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(_newDrinkLabel),
            ),
            FilledButton(
              key: const ValueKey('intake-correct-previous'),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                _pendingText(
                  '修正上一筆',
                  'Correct previous drink',
                  'Perbaiki catatan sebelumnya',
                ),
              ),
            ),
          ],
        ),
  );

  Future<bool?> _chooseRevision(Map<String, dynamic> saved) => showDialog<bool>(
    context: context,
    builder:
        (dialogContext) => AlertDialog(
          scrollable: true,
          title: Text(
            _pendingText(
              '這杯有兩個版本',
              'Two versions of this drink',
              'Ada dua versi catatan ini',
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _pendingText('雲端紀錄', 'Saved online', 'Tersimpan di server'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(_pendingDescription(saved)),
              const SizedBox(height: 16),
              Text(
                _pendingText('這次輸入', 'Your changes', 'Perubahan kamu'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(_pendingDescription(_draft.latest!)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(_pendingText('稍後處理', 'Decide later', 'Nanti saja')),
            ),
            TextButton(
              key: const ValueKey('intake-keep-server'),
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                _pendingText(
                  '保留雲端紀錄',
                  'Keep saved version',
                  'Pertahankan versi server',
                ),
              ),
            ),
            OutlinedButton(
              key: const ValueKey('intake-apply-phone'),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                _pendingText(
                  '套用這次輸入',
                  'Apply my changes',
                  'Terapkan perubahan saya',
                ),
              ),
            ),
          ],
        ),
  );

  Future<void> _submitData() async {
    if (_isSaving || _restoring || _restoreFailed) return;
    final l10n = AppLocalizations.of(context)!;
    final takingTime = takingTimeController.text.trim();
    final caffeineAmount = _estimatedCaffeineAmount;
    final drinkName = _drinkNameForSubmit;
    if (_loggingStick && _actualSticks == null) {
      _showSnackBar(l10n.stickAmountError);
      return;
    }

    if (takingTime.isEmpty) {
      _showSnackBar(l10n.enterDrinkingTime);
      return;
    }

    try {
      final at = parseTaipeiInput(takingTime);
      if (AppRelease.protocol == 'pvtb' && isFutureTaipeiMinute(at)) {
        _showSnackBar(l10n.studyFutureIntake);
        return;
      }
    } catch (_) {
      _showSnackBar(l10n.invalidDateTimeFormat);
      return;
    }

    if (caffeineAmount <= 0) {
      _showSnackBar(l10n.enterPositiveCaffeine);
      return;
    }

    if (caffeineAmount > _maxSingleCaffeineMg) {
      _showSnackBar(_caffeineOutOfRangeMessage);
      return;
    }

    await _saveDrink({
      'user_id': widget.userId,
      'caffeine_amount': caffeineAmount,
      'drink_name': drinkName,
      'taking_timestamp': formatToISO8601(takingTime),
    });
  }

  Future<void> _saveDrink(Map<String, dynamic> values) async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    final client = widget.client ?? http.authenticatedClient();
    try {
      if (_resumedDraft && !_draft.matches(values)) {
        final sameDrink = await _chooseDrink();
        if (!mounted || sameDrink == null) return;
        if (!sameDrink) {
          _draft = _draft.startAnother();
          _resumedDraft = false;
        }
      }
      if (!mounted) return;
      var response = await _draft.save(client, values);
      final conflict = _draft.conflictRow;
      if (response.statusCode == 409 && conflict != null && mounted) {
        final usePhone = await _chooseRevision(conflict);
        if (usePhone != null && mounted) {
          response = await _draft.resolveConflict(client, usePhone: usePhone);
        }
      }
      final status = response.statusCode;
      if (status == 408 || status == 409 || status == 404 || status >= 500) {
        await invalidateFutureRecommendations(userId: widget.userId);
      }

      if (!mounted) return;
      if (response.statusCode == 200) {
        await invalidateFutureRecommendations(userId: widget.userId);
        _showSnackBar(l10n.caffeineSaveSuccess, color: const Color(0xFF8BB9A1));
        if (mounted) {
          setState(() => _isSaving = false);
          Navigator.of(context).pop(true);
        }
      } else {
        _saveError =
            status == 409 || status == 404
                ? _isZh
                    ? '這筆可能已存過或修改過，請先到「輸入歷史」確認。'
                    : _isId
                    ? 'Catatan ini mungkin sudah disimpan atau diubah. Periksa riwayat dulu.'
                    : 'This drink may already be saved or edited. Check your history first.'
                : l10n.caffeineSaveFailed;
      }
    } catch (_) {
      // A lost response may follow a committed intake and a withdrawn plan.
      await invalidateFutureRecommendations(userId: widget.userId);
      _saveError = l10n.networkError;
    } finally {
      if (widget.client == null) client.close();
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildEntryModeSelector(Color primaryColor) {
    final l10n = AppLocalizations.of(context)!;
    return SegmentedButton<_CaffeineEntryMode>(
      segments: [
        ButtonSegment(
          value: _CaffeineEntryMode.catalog,
          icon: const Icon(Icons.storefront_outlined),
          label: Text(l10n.productCatalog),
        ),
        ButtonSegment(
          value: _CaffeineEntryMode.estimator,
          icon: const Icon(Icons.tune_outlined),
          label: Text(l10n.manualEstimate),
        ),
      ],
      selected: {_entryMode},
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? primaryColor : null;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? Colors.white : null;
        }),
      ),
      onSelectionChanged: (selection) {
        setState(() {
          _entryMode = selection.first;
          _syncEstimatedAmountToController();
        });
      },
    );
  }

  Widget _buildCatalogSelector(Color primaryColor, Color accentColor) {
    final l10n = AppLocalizations.of(context)!;
    final selectedItem = _selectedCatalogItem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('1. ${l10n.productCatalog}'),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _selectedCatalogBrand,
          isExpanded: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: Icon(Icons.store_outlined, color: primaryColor),
          ),
          items: [
            DropdownMenuItem(
              value: _stickGroup,
              child: Text(l10n.stickCatalog),
            ),
            ..._catalogBrands.map(
              (brand) => DropdownMenuItem(value: brand, child: Text(brand)),
            ),
          ],
          onChanged: (brand) {
            if (brand == null) return;
            setState(() {
              _selectedCatalogBrand = brand;
              _quantity.clear();
              if (brand != _stickGroup) {
                _selectedCatalogId =
                    ntuHospitalCaffeineCatalog
                        .firstWhere((item) => item.brand == brand)
                        .id;
              }
              _syncEstimatedAmountToController();
            });
          },
        ),
        const SizedBox(height: 22),
        _buildSectionTitle('2. ${l10n.chooseProduct}'),
        const SizedBox(height: 12),
        if (_loggingStick) ...[
          DropdownButtonFormField<CoffeeStick>(
            key: const ValueKey('stick-product'),
            initialValue: _stick,
            isExpanded: true,
            items: [
              for (final item in coffeeSticks)
                DropdownMenuItem(
                  value: item,
                  child: Text(
                    '${item.name(_languageCode)} · ${stickNumber(item.grams, _languageCode)} g',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (item) {
              if (item == null) return;
              setState(() {
                _stick = item;
                _quantity.clear();
                _syncEstimatedAmountToController();
              });
            },
          ),
          const SizedBox(height: 12),
          Text(stickSpecs(_stick, l10n)),
          ExpansionTile(
            key: ValueKey('stick-source-${_stick.id}'),
            tilePadding: EdgeInsets.zero,
            title: Text('${l10n.source}: ${_stick.source}'),
            children: [SelectableText(_stick.sourceUrl)],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('stick-quantity'),
            controller: _quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.stickActual,
              hintText: l10n.stickActualHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(_syncEstimatedAmountToController),
          ),
        ] else ...[
          DropdownButtonFormField<String>(
            key: ValueKey('product_$_selectedCatalogBrand'),
            initialValue: _selectedCatalogId,
            isExpanded: true,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: Icon(Icons.local_cafe_outlined, color: primaryColor),
            ),
            items:
                _filteredCatalogItems.map((item) {
                  return DropdownMenuItem(
                    value: item.id,
                    child: Text(
                      '${_localizedCatalogDisplayName(item)} - ${item.caffeineLabel}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
            onChanged: (id) {
              if (id == null) return;
              setState(() {
                _selectedCatalogId = id;
                _syncEstimatedAmountToController();
              });
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<double>(
            key: const ValueKey('catalog-portion'),
            initialValue: _catalogPortion,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: reviewText('portion', _languageCode),
            ),
            items:
                [1.0, .75, .5, .25]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(portionText(value, _languageCode)),
                      ),
                    )
                    .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _catalogPortion = value;
                _syncEstimatedAmountToController();
              });
            },
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _localizedCatalogLocationHint(selectedItem),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.source}: ${_localizedCatalogSourceName(selectedItem)}',
                  style: const TextStyle(color: Colors.black54),
                ),
                if (selectedItem.note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    _localizedCatalogNote(selectedItem),
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildManualEstimator(Color primaryColor, Color accentColor) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('1. ${l10n.chooseDrinkType}'),
        const SizedBox(height: 12),
        _buildDrinkSelector(primaryColor),
        const SizedBox(height: 24),
        _buildSectionTitle('2. ${l10n.chooseAmount}'),
        const SizedBox(height: 12),
        _buildAmountSelector(primaryColor),
        _buildStrengthSelector(primaryColor),
        const SizedBox(height: 18),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.uncertainAmount,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(l10n.uncertainAmountHelp),
          value: _isUncertain,
          activeThumbColor: accentColor,
          onChanged: (value) => setState(() => _isUncertain = value),
        ),
      ],
    );
  }

  Widget _buildDrinkSelector(Color primaryColor) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children:
          _drinkTypes.map((drink) {
            final isSelected = drink.id == _selectedDrinkId;
            return ChoiceChip(
              selected: isSelected,
              avatar: Icon(
                drink.icon,
                size: 18,
                color: isSelected ? Colors.white : primaryColor,
              ),
              label: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_drinkLabel(drink)),
                  if (drink.measureType != _MeasureType.manual)
                    Text(
                      drink.measureType == _MeasureType.volume
                          ? '${drink.mgPerMl?.toStringAsFixed(2)} mg/ml'
                          : '${drink.mgPerServing} mg/${_servingUnit(drink)}',
                      style: TextStyle(
                        fontSize: 11,
                        color:
                            isSelected
                                ? Colors.white.withValues(alpha: 0.88)
                                : Colors.black54,
                      ),
                    ),
                ],
              ),
              selectedColor: primaryColor,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isSelected ? primaryColor : Colors.grey.shade300,
                ),
              ),
              onSelected: (_) {
                setState(() {
                  _selectedDrinkId = drink.id;
                  _syncEstimatedAmountToController();
                });
              },
            );
          }).toList(),
    );
  }

  Widget _buildAmountSelector(Color primaryColor) {
    final l10n = AppLocalizations.of(context)!;
    final drink = _selectedDrink;

    if (drink.measureType == _MeasureType.manual) {
      return Column(
        children: [
          if (AppRelease.protocol == 'pvtb') Text(l10n.studyManual),
          TextField(
            controller: drinkNameController,
            decoration: InputDecoration(
              labelText: l10n.drinkName,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              hintText: l10n.otherDrink,
              prefixIcon: Icon(Icons.local_drink_outlined, color: primaryColor),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: caffeineController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.caffeineAmountMg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              hintText: '150',
              prefixIcon: Icon(Icons.local_cafe_outlined, color: primaryColor),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      );
    }

    if (drink.measureType == _MeasureType.serving) {
      return Wrap(
        spacing: 10,
        children:
            _servingOptions.map((option) {
              return ChoiceChip(
                selected: option.count == _selectedServingCount,
                label: Text('${option.label} ${_servingUnit(drink)}'),
                selectedColor: primaryColor,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color:
                      option.count == _selectedServingCount
                          ? Colors.white
                          : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedServingCount = option.count;
                    _syncEstimatedAmountToController();
                  });
                },
              );
            }).toList(),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children:
          _volumeOptions.map((option) {
            return ChoiceChip(
              selected: option.id == _selectedVolumeId,
              label: Text(option.label),
              selectedColor: primaryColor,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color:
                    option.id == _selectedVolumeId
                        ? Colors.white
                        : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) {
                setState(() {
                  _selectedVolumeId = option.id;
                  _syncEstimatedAmountToController();
                });
              },
            );
          }).toList(),
    );
  }

  Widget _buildStrengthSelector(Color primaryColor) {
    final l10n = AppLocalizations.of(context)!;
    if (!_selectedDrink.supportsStrength) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        _buildSectionTitle('3. ${l10n.strength}'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children:
              _strengthOptions.map((option) {
                final isSelected = option.id == _selectedStrengthId;
                return ChoiceChip(
                  selected: isSelected,
                  label: Text(
                    '${_strengthLabel(option)} x${option.multiplier}',
                  ),
                  selectedColor: primaryColor,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedStrengthId = option.id;
                      _syncEstimatedAmountToController();
                    });
                  },
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildEstimateBox(Color primaryColor, Color accentColor) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Icon(Icons.science_outlined, color: primaryColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.estimateCaffeine,
                  style: TextStyle(color: primaryColor.withValues(alpha: 0.78)),
                ),
                const SizedBox(height: 3),
                Text(
                  _loggingStick
                      ? (_actualSticks == null
                          ? '—'
                          : '${stickNumber(_stick.mg * _actualSticks!, _languageCode)} mg')
                      : '$_estimatedCaffeineAmount mg',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _loggingStick
                      ? l10n.stickSavedPrecision
                      : _entryMode == _CaffeineEntryMode.catalog
                      ? '${_selectedCatalogItem.caffeineLabel} - ${_localizedCatalogSourceName(_selectedCatalogItem)}'
                      : _drinkNameForSubmit,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const primaryColor = RecordStyles.primary;
    const accentColor = RecordStyles.accent;
    const bgLight = Color(0xFFF9F9F7);

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        backgroundColor: bgLight,
        appBar: AppBar(
          title: Text(
            l10n.addCaffeineRecord,
            style: const TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.white.withValues(alpha: 0.9),
          elevation: 1,
          shadowColor: Colors.black12,
          iconTheme: const IconThemeData(color: primaryColor),
        ),
        body: AbsorbPointer(
          absorbing: _isSaving,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_resumedDraft && _draft.latest != null)
                    _pendingNotice(l10n),
                  if (_restoreFailed) ...[
                    Text(
                      _pendingText(
                        '讀不到上一筆，請先查看輸入歷史再試。',
                        'Cannot load your last entry. Check your history before retrying.',
                        'Catatan terakhir tidak terbaca. Periksa riwayat sebelum mencoba lagi.',
                      ),
                    ),
                    TextButton(
                      onPressed: _restoring ? null : _restoreDraft,
                      child: Text(l10n.retry),
                    ),
                  ],
                  Text(
                    AppRelease.protocol == 'pvtb'
                        ? l10n.studyDrinkHint
                        : l10n.caffeineIntro,
                    style: RecordStyles.hint,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Center(child: _buildEntryModeSelector(primaryColor)),
                  const SizedBox(height: 26),
                  if (_entryMode == _CaffeineEntryMode.catalog)
                    _buildCatalogSelector(primaryColor, accentColor)
                  else
                    _buildManualEstimator(primaryColor, accentColor),
                  const SizedBox(height: 12),
                  _buildEstimateBox(primaryColor, accentColor),
                  const SizedBox(height: 20),
                  TextField(
                    controller: takingTimeController,
                    keyboardType: TextInputType.datetime,
                    textInputAction: TextInputAction.done,
                    maxLines: null,
                    inputFormatters: [
                      FilteringTextInputFormatter.singleLineFormatter,
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.drinkingTime,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(
                        Icons.access_time_rounded,
                        color: primaryColor,
                      ),
                      helperText: l10n.dateTimeHelper,
                      helperMaxLines: 6,
                      suffixIcon: IconButton(
                        tooltip: l10n.chooseDateTime,
                        icon: const Icon(Icons.calendar_month_outlined),
                        onPressed: () => _pickDateTime(takingTimeController),
                      ),
                    ),
                  ),
                  if (_saveError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _saveError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 34),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const ValueKey('caffeine-save'),
                      onPressed:
                          _isSaving || _restoring || _restoreFailed
                              ? null
                              : _submitData,
                      style: RecordStyles.save,
                      icon: const Icon(Icons.save),
                      label: Text(
                        _isSaving ? l10n.saving : l10n.saveCaffeine,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
