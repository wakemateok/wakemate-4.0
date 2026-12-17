import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/data/drink_matches.dart';
import 'package:my_app/data/coffee_sticks.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/utils/coffee_stick_labels.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/data/ntu_hospital_caffeine_catalog.dart';
import 'package:my_app/utils/catalog_labels.dart';
import 'package:my_app/utils/review_text.dart';
import 'package:my_app/screens/CaffeineLogPage.dart';
import 'package:my_app/widgets/record_styles.dart';
import 'package:my_app/widgets/app_page_route.dart';

class DrinkMatchPage extends StatefulWidget {
  const DrinkMatchPage({
    super.key,
    required this.userId,
    required this.targetMg,
    required this.recommendedAt,
  });
  final String userId;
  final double targetMg;
  final DateTime recommendedAt;
  @override
  State<DrinkMatchPage> createState() => _DrinkMatchPageState();
}

class _DrinkMatchPageState extends State<DrinkMatchPage> {
  String? _brand;
  bool _sticks = true;
  String _query = '';

  Future<void> _log(CaffeineLogPage page) async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(appPageRoute<bool>(context, page));
    if (saved == true && mounted) Navigator.pop(context, true);
  }

  Widget _drinkOption({
    required String id,
    required String title,
    required String equivalent,
    required String unit,
    required String source,
    String? specs,
    String? size,
    required String logKey,
    VoidCallback? onLog,
  }) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpansionTile(
          key: ValueKey('details-$id'),
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          expandedAlignment: AlignmentDirectional.centerStart,
          shape: const Border(),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (size != null) Text(size),
              const SizedBox(height: 4),
              Wrap(
                spacing: 12,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    equivalent,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: RecordStyles.primary,
                    ),
                  ),
                  Text(unit, style: const TextStyle(color: Color(0xFF425B60))),
                ],
              ),
            ],
          ),
          children: [
            if (specs != null) Text(specs),
            Text('${l.source}: $source'),
          ],
        ),
        if (onLog != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: ValueKey(logKey),
              style: RecordStyles.outlined,
              icon: const Icon(Icons.edit_note),
              label: Text(
                reviewText('recordActual', l.localeName),
                textAlign: TextAlign.center,
              ),
              onPressed: onLog,
            ),
          ),
        const Divider(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context)!;
    String text(String key) => reviewText(key, language);
    final matches =
        _sticks
            ? const <DrinkMatch>[]
            : matchDrinks(widget.targetMg, brand: _brand);
    final brands =
        ntuHospitalCaffeineCatalog.map((item) => item.brand).toSet().toList();
    return Scaffold(
      appBar: AppBar(title: Text(text('drinkOptions'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${DateFormat('yyyy/MM/dd HH:mm').format(widget.recommendedAt)} · ${l10n.recommendedAmount}: ${stickNumber(widget.targetMg, l10n.localeName)} mg',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final sticks in [true, false])
                  ChoiceChip(
                    key: ValueKey(sticks ? 'stick-catalog' : 'cup-catalog'),
                    label: Text(sticks ? l10n.stickCatalog : l10n.cupCatalog),
                    labelStyle: TextStyle(
                      color:
                          _sticks == sticks
                              ? Colors.white
                              : RecordStyles.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    selectedColor: RecordStyles.primary,
                    backgroundColor: const Color(0xFFE9F3F0),
                    checkmarkColor: Colors.white,
                    selected: _sticks == sticks,
                    onSelected: (_) => setState(() => _sticks = sticks),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_sticks) ...[
              Text(l10n.stickBasis),
              const SizedBox(height: 12),
              TextFormField(
                key: const ValueKey('stick-search'),
                initialValue: _query,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: l10n.stickSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              if (!recommendationSticks.any((item) => item.matches(_query)))
                Text(l10n.stickNoMatch),
              for (final item in recommendationSticks.where(
                (item) => item.matches(_query),
              ))
                if (item.sticksFor(widget.targetMg) case final double amount)
                  _drinkOption(
                    id: item.id,
                    title: item.name(l10n.localeName),
                    equivalent: stickEquivalent(item, amount, l10n),
                    unit:
                        item.studyYear == null
                            ? l10n.stickSingleMg(
                              stickNumber(item.mg, l10n.localeName),
                            )
                            : l10n.stickUnitMg(
                              stickNumber(item.mg, l10n.localeName),
                            ),
                    specs: stickSpecs(item, l10n),
                    source: item.source,
                    logKey: 'stick-log-${item.id}',
                    onLog:
                        item.studyYear != null
                            ? null
                            : () => _log(
                              CaffeineLogPage(
                                userId: widget.userId,
                                selectedDate: taipeiNow(),
                                initialStick: item,
                              ),
                            ),
                  ),
            ] else ...[
              Text(text('doseReference')),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(border: OutlineInputBorder()),
                initialValue: _brand ?? '',
                isExpanded: true,
                items: [
                  DropdownMenuItem(value: '', child: Text(text('allBrands'))),
                  ...brands.map(
                    (brand) =>
                        DropdownMenuItem(value: brand, child: Text(brand)),
                  ),
                ],
                onChanged:
                    (value) =>
                        setState(() => _brand = value == '' ? null : value),
              ),
              const SizedBox(height: 16),
              if (matches.isEmpty) Text(text('noDrinkMatch')),
              for (final match in matches)
                _drinkOption(
                  id: match.item.id,
                  title:
                      '${match.item.brand} · ${catalogProductName(match.item, language)}',
                  size: catalogSizeLabel(match.item, language),
                  equivalent:
                      '${portionText(match.fraction, language)} · ${match.caffeineMg} mg',
                  unit: "${text('perCup')}: ${match.item.caffeineLabel}",
                  source: catalogSourceName(match.item, language),
                  logKey: 'drink-log-${match.item.id}',
                  onLog: () {
                    final now = taipeiNow();
                    final drinkTime =
                        isFutureTaipeiMinute(widget.recommendedAt, now: now)
                            ? now
                            : widget.recommendedAt;
                    _log(
                      CaffeineLogPage(
                        userId: widget.userId,
                        selectedDate: drinkTime,
                        initialCatalogId: match.item.id,
                        initialPortion: match.fraction,
                        initialTimestamp: drinkTime,
                      ),
                    );
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }
}
