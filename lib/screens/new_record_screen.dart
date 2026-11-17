import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dates.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/ui.dart';

void openNewRecord(
  BuildContext context, {
  RecordCategory? category,
  String? stepId,
  String? title,
}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => NewRecordScreen(
        category: category ?? RecordCategory.health,
        stepId: stepId,
        title: title,
      ),
    ),
  );
}

/// Parses "8.6" or "8,6". Returns null when empty, NaN when invalid.
double? parseMeasure(String v) {
  final t = v.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final n = double.tryParse(t);
  if (n == null || n <= 0 || !n.isFinite) return double.nan;
  return (n * 100).round() / 100;
}

class NewRecordScreen extends StatefulWidget {
  const NewRecordScreen({
    super.key,
    required this.category,
    this.stepId,
    this.title,
  });
  final RecordCategory category;
  final String? stepId;
  final String? title;

  @override
  State<NewRecordScreen> createState() => _NewRecordScreenState();
}

class _NewRecordScreenState extends State<NewRecordScreen> {
  late RecordCategory _category = widget.category;
  late final _title = TextEditingController(text: widget.title ?? '');
  final _notes = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _head = TextEditingController();
  IsoDate? _date;
  bool _tried = false;

  @override
  void dispose() {
    for (final c in [_title, _notes, _weight, _height, _head]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isGrowth => _category == RecordCategory.growth;

  String? get _titleError => !_isGrowth && _title.text.trim().isEmpty
      ? 'Give this record a title'
      : null;

  String? get _measureError {
    if (!_isGrowth) return null;
    final values = [_weight, _height, _head].map((c) => parseMeasure(c.text));
    if (values.any((v) => v != null && v.isNaN)) {
      return 'Use numbers only, for example 8.6';
    }
    if (values.every((v) => v == null)) return 'Add at least one measurement';
    return null;
  }

  void _save() {
    setState(() => _tried = true);
    if (_titleError != null || _measureError != null) return;
    final store = context.read<CooStore>();
    store.addRecord(
      category: _category,
      title: _title.text.trim().isEmpty ? 'Growth check' : _title.text.trim(),
      date: _date ?? store.today,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      weightKg: _isGrowth ? parseMeasure(_weight.text) : null,
      heightCm: _isGrowth ? parseMeasure(_height.text) : null,
      headCm: _isGrowth ? parseMeasure(_head.text) : null,
      stepId: widget.stepId,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = context.read<CooStore>().today;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CooColors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('New record', style: CooText.heading),
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        shape: const Border(bottom: BorderSide(color: CooColors.line)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Type', style: CooText.smallBold),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in categories)
                CooChip(
                  label: c.label,
                  selected: c.id == _category,
                  onTap: () => setState(() => _category = c.id),
                ),
            ],
          ),
          const SizedBox(height: 18),
          LabeledField(
            label: _isGrowth ? 'Title (optional)' : 'Title',
            controller: _title,
            hint: _isGrowth ? 'e.g. 6-month check' : 'e.g. Anatomy scan report',
            error: _tried ? _titleError : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 18),
          DateField(
            label: 'Date',
            value: _date ?? today,
            first: addDays(today, -365 * 8),
            last: addDays(today, 366),
            onChanged: (d) => setState(() => _date = d),
          ),
          if (_isGrowth) ...[
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Weight (kg)',
                    controller: _weight,
                    hint: '8.6',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LabeledField(
                    label: 'Height (cm)',
                    controller: _height,
                    hint: '70',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'Head (cm, optional)',
              controller: _head,
              hint: '44',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (_tried && _measureError != null) ...[
              const SizedBox(height: 8),
              Text(
                _measureError!,
                style: CooText.small.copyWith(color: CooColors.danger),
              ),
            ],
          ],
          const SizedBox(height: 18),
          LabeledField(
            label: 'Notes (optional)',
            controller: _notes,
            hint: 'Results, doctor’s advice, how it went…',
            maxLines: 4,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: CooColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: CooButton(label: 'Save to Vault', onPressed: _save),
          ),
        ),
      ),
    );
  }
}
