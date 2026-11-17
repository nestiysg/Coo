import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import '../data/country_names.dart';
import '../data/country_rules.dart';
import '../theme.dart';

String countryName(String? code) =>
    code == null ? '' : (countryNames[code.toUpperCase()] ?? code);

/// The phone's region (e.g. "SG" from en_SG), if it's a country Nestiy knows.
String? deviceCountry() {
  final c = PlatformDispatcher.instance.locale.countryCode?.toUpperCase();
  return c != null && countryNames.containsKey(c) ? c : null;
}

/// What Coo will use for this country: its own rules, or general guidance.
String countryRulesNote(String? code) {
  if (code == null || code.isEmpty) {
    return 'General guidance. Choose your country for local rules.';
  }
  final pack = packFor(code);
  return pack != null
      ? '${pack.name} vaccine schedule, birth registration and school dates'
      : 'General guidance. Coo doesn’t have ${countryName(code)}’s rules yet, so check local schedules with your doctor.';
}

/// A field that opens a searchable list of countries.
class CountryField extends StatelessWidget {
  const CountryField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Country',
  });
  final String? value;
  final ValueChanged<String> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: CooText.smallBold),
      const SizedBox(height: 6),
      Semantics(
        button: true,
        label: '$label, ${value == null ? 'not chosen' : countryName(value)}',
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(CooRadius.sm),
          onTap: () async {
            final c = await pickCountry(context, current: value);
            if (c != null) onChanged(c);
          },
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(CooRadius.sm),
              border: Border.all(color: const Color(0xFFB0B0B0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null ? 'Choose your country' : countryName(value),
                    style: CooText.body.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: value == null
                          ? const Color(0xFFA0A0A0)
                          : CooColors.ink,
                    ),
                  ),
                ),
                const Icon(Icons.expand_more_rounded, color: CooColors.muted),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text(
        countryRulesNote(value),
        style: CooText.small.copyWith(color: CooColors.muted),
      ),
    ],
  );
}

Future<String?> pickCountry(BuildContext context, {String? current}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CooColors.white,
      builder: (_) => _CountrySheet(current: current),
    );

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({this.current});
  final String? current;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final entries = countryNames.entries
        .where(
          (e) => _q.isEmpty || e.value.toLowerCase().contains(_q.toLowerCase()),
        )
        .toList();
    // Countries with their own rules first.
    final featured = _q.isEmpty
        ? countryPacks.keys.map((c) => MapEntry(c, countryNames[c]!)).toList()
        : <MapEntry<String, String>>[];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: TextField(
                autofocus: false,
                decoration: const InputDecoration(
                  hintText: 'Search countries',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _q = v.trim()),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (featured.isNotEmpty) ...[
                    const _Header('With local rules in Coo'),
                    for (final e in featured) _tile(e),
                    const _Header('All countries'),
                  ],
                  for (final e in entries) _tile(e),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(MapEntry<String, String> e) => ListTile(
    title: Text(e.value, style: CooText.body),
    trailing: e.key == widget.current
        ? const Icon(Icons.check_rounded, color: CooColors.teal)
        : null,
    onTap: () => Navigator.of(context).pop(e.key),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
    child: Text(text, style: CooText.caption.copyWith(color: CooColors.muted)),
  );
}
