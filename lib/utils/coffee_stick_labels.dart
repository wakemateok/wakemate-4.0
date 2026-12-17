import 'package:intl/intl.dart';
import 'package:my_app/data/coffee_sticks.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';

String stickNumber(num value, String locale) =>
    NumberFormat('0.##', locale).format(value);

String _packageLabel(CoffeeStick item, String locale) =>
    '${item.name(locale)} (${stickNumber(item.grams, locale)} g × ${item.packSize})';

String stickLogLabel(CoffeeStick item, double quantity, AppLocalizations l10n) {
  final count = l10n.stickCount(stickNumber(quantity, l10n.localeName));
  return '${_packageLabel(item, l10n.localeName)} · $count';
}

final _languages =
    AppLocalizations.supportedLocales.map(lookupAppLocalizations).toList();
final _loggedPackages = {
  for (final item in coffeeSticks)
    for (final language in _languages)
      _packageLabel(item, language.localeName): item,
};

// Legacy rows store a rendered label, not a product ID. Only translate a
// complete, reproducible catalog label, never a free-form name or note.
String? localizedStickHistory(
  String raw,
  AppLocalizations l10n, {
  num? amount,
}) {
  final bare = _loggedPackages[raw];
  if (bare != null) return _packageLabel(bare, l10n.localeName);
  final split = raw.lastIndexOf(' · ');
  if (split < 0) return null;
  final item = _loggedPackages[raw.substring(0, split)];
  if (item == null) return null;
  final count = CoffeeStick.parseActual(
    raw.substring(split + 3).split(' ').first,
  );
  if (count == null ||
      !_languages.any((lang) => stickLogLabel(item, count, lang) == raw)) {
    return null;
  }
  if (amount != null && (item.mg * count).round() != amount) {
    return _packageLabel(item, l10n.localeName);
  }
  return stickLogLabel(item, count, l10n);
}

// A manual mg override does not tell us how many sachets were consumed.
String stickNameForAmount(String original, num amount, AppLocalizations l10n) {
  final label = localizedStickHistory(original, l10n, amount: amount);
  final split = original.lastIndexOf(' · ');
  if (split >= 0 && label != null && _loggedPackages.containsKey(label)) {
    return original.substring(0, split);
  }
  return original;
}

String stickEquivalent(CoffeeStick item, double amount, AppLocalizations l10n) {
  final count = stickNumber(amount, l10n.localeName);
  return item.studyYear == null
      ? l10n.stickEquivalent(count)
      : l10n.studyStickEquivalent(count);
}

String stickSpecs(CoffeeStick item, AppLocalizations l10n) {
  final locale = l10n.localeName;
  final grams = stickNumber(item.grams, locale);
  final mg = stickNumber(item.mg, locale);
  if (item.studyYear case final int year) {
    return l10n.studyStickSpecs(grams, mg, year.toString());
  }
  final label = l10n.stickSpecs(grams, item.packSize.toString(), mg);
  return item.tolerancePercent == null
      ? label
      : '$label (±${item.tolerancePercent}%)';
}
