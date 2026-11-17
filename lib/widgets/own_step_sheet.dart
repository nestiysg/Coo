import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dates.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import 'ui.dart';

/// Adds the family's own step, or edits / deletes one ([existing]).
Future<void> showOwnStepSheet(
  BuildContext context, {
  required StageId stage,
  CustomStep? existing,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: CooColors.white,
  builder: (_) => _OwnStepSheet(stage: stage, existing: existing),
);

class _OwnStepSheet extends StatefulWidget {
  const _OwnStepSheet({required this.stage, this.existing});
  final StageId stage;
  final CustomStep? existing;

  @override
  State<_OwnStepSheet> createState() => _OwnStepSheetState();
}

class _OwnStepSheetState extends State<_OwnStepSheet> {
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _notes = TextEditingController(text: widget.existing?.notes ?? '');
  late IsoDate? _date = widget.existing?.date;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<CooStore>();
    final today = store.today;
    final editing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: CooColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                editing ? 'Your step' : 'Add your own step',
                style: CooText.title,
              ),
              const SizedBox(height: 4),
              Text(
                'Anything you want to remember, like a hospital tour or buying a pram. It appears in your Journey and Calendar.',
                style: CooText.small.copyWith(color: CooColors.muted),
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'What to do',
                controller: _title,
                hint: 'e.g. Hospital maternity tour',
              ),
              const SizedBox(height: 14),
              DateField(
                label: 'When',
                value: _date,
                first: addDays(today, -365),
                last: addDays(today, 365 * 6),
                initial: addDays(today, 7),
                onChanged: (d) => setState(() => _date = d),
              ),
              const SizedBox(height: 14),
              LabeledField(
                label: 'Notes (optional)',
                controller: _notes,
                maxLines: 3,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: CooText.small.copyWith(color: CooColors.danger),
                ),
              ],
              const SizedBox(height: 18),
              CooButton(
                label: editing ? 'Save' : 'Add step',
                onPressed: () {
                  if (_title.text.trim().isEmpty) {
                    return setState(() => _error = 'Give your step a name.');
                  }
                  if (_date == null) {
                    return setState(() => _error = 'Choose a date.');
                  }
                  if (editing) {
                    final e = widget.existing!;
                    store.updateCustomStep(
                      CustomStep(
                        id: e.id,
                        title: _title.text.trim(),
                        date: _date!,
                        stage: e.stage,
                        notes: _notes.text.trim().isEmpty
                            ? null
                            : _notes.text.trim(),
                      ),
                    );
                  } else {
                    store.addCustomStep(
                      title: _title.text,
                      date: _date!,
                      stage: widget.stage,
                      notes: _notes.text,
                    );
                  }
                  Navigator.of(context).pop();
                },
              ),
              if (editing)
                CooButton(
                  label: 'Delete this step',
                  kind: ButtonKind.ghost,
                  onPressed: () async {
                    final yes = await confirmDialog(
                      context,
                      title: 'Delete this step?',
                      body: widget.existing!.title,
                      yes: 'Delete',
                    );
                    if (!yes || !context.mounted) return;
                    store.deleteCustomStep(widget.existing!.id);
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
