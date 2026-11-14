import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../data/dates.dart';
import '../data/engine.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/characters.dart';
import '../widgets/ui.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  bool _editing = false;
  IsoDate? _eventDate;
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  final _child = TextEditingController();

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    _child.dispose();
    super.dispose();
  }

  void _startEditing(FamilyProfile p) {
    _p1.text = p.parentNames.isNotEmpty ? p.parentNames[0] : '';
    _p2.text = p.parentNames.length > 1 ? p.parentNames[1] : '';
    _child.text = p.childName;
    setState(() => _editing = true);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final profile = store.profile!;
    final today = store.today;
    final stage = currentStage(profile, today);
    final status = switch (stage) {
      StageId.planning => 'Planning',
      StageId.pregnancy => 'Week ${pregnancyWeek(profile, today)?.weeks} of pregnancy',
      _ => '${formatAge(profile.birthDate!, today)} old · ${stageById(stage).label}',
    };

    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 40), children: [
        const Text('Family', style: CooText.display),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(color: CooColors.cream, borderRadius: BorderRadius.circular(CooRadius.lg)),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
              const CooBird(size: 92),
              StagePip(stage: stage, size: 64),
              const BoBird(size: 92, wave: true),
            ]),
            const SizedBox(height: 8),
            Text(profile.childName, style: CooText.title),
            Text(status, style: CooText.small.copyWith(color: CooColors.muted)),
            Text(profile.parentNames.isEmpty ? 'Your family' : profile.parentNames.join(' & '),
                style: CooText.small.copyWith(color: CooColors.muted)),
          ]),
        ),

        // The big life events that move the journey on.
        if (stage == StageId.pregnancy)
          _EventCard(
            title: 'Has ${profile.childName} arrived? 🎉',
            body: 'Add the birth date and Coo will switch to newborn steps: registration, screening and first check-ups.',
            field: DateField(
              label: 'Date of birth',
              value: _eventDate,
              first: addDays(today, -120),
              last: today,
              initial: today,
              onChanged: (d) => setState(() => _eventDate = d),
            ),
            action: 'Welcome our baby',
            onAction: _eventDate == null
                ? null
                : () {
                    store.updateProfile((p) => p.copyWith(birthDate: _eventDate));
                    setState(() => _eventDate = null);
                  },
          ),
        if (stage == StageId.planning)
          _EventCard(
            title: 'Expecting? Congratulations!',
            body: 'Add your due date and Coo will start your week-by-week pregnancy steps.',
            field: DateField(
              label: 'Due date',
              value: _eventDate,
              first: today,
              last: addDays(today, pregnancyDays),
              initial: addDays(today, 240),
              onChanged: (d) => setState(() => _eventDate = d),
            ),
            action: 'Start pregnancy steps',
            onAction: _eventDate == null
                ? null
                : () {
                    store.updateProfile((p) => p.copyWith(dueDate: _eventDate));
                    setState(() => _eventDate = null);
                  },
          ),

        const Divider(height: 48),
        const SectionTitle('Details'),
        if (_editing) ...[
          const SizedBox(height: 12),
          LabeledField(label: 'Your name', controller: _p1),
          const SizedBox(height: 14),
          LabeledField(label: 'Partner’s name', controller: _p2),
          const SizedBox(height: 14),
          LabeledField(label: 'Child’s name', controller: _child),
          const SizedBox(height: 14),
          CooButton(
            label: 'Save',
            onPressed: () {
              store.updateProfile((p) => p.copyWith(
                    parentNames: [_p1.text.trim(), _p2.text.trim()].where((n) => n.isNotEmpty).toList(),
                    childName: _child.text.trim().isEmpty ? p.childName : _child.text.trim(),
                  ));
              setState(() => _editing = false);
            },
          ),
        ] else ...[
          const SizedBox(height: 8),
          _Detail('Parents', profile.parentNames.isEmpty ? '—' : profile.parentNames.join(' & ')),
          _Detail('Child', profile.childName),
          if (profile.dueDate != null) _Detail('Due date', formatLong(profile.dueDate!)),
          if (profile.birthDate != null) _Detail('Date of birth', formatLong(profile.birthDate!)),
          _Detail('Using Coo since', formatLong(profile.createdAt)),
          const SizedBox(height: 14),
          CooButton(label: 'Edit details', kind: ButtonKind.secondary, onPressed: () => _startEditing(profile)),
        ],
        const Divider(height: 48),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: CooColors.soft, borderRadius: BorderRadius.circular(CooRadius.md)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('About Coo’s guidance', style: CooText.smallBold),
            const SizedBox(height: 4),
            Text(
              'Coo gives general information to help you stay organised. It is not medical advice. '
              'Schedules for vaccines, check-ups and paperwork vary by country, so always follow your doctor, '
              'midwife and local authorities. In an emergency, call your local emergency number.',
              style: CooText.small.copyWith(color: CooColors.muted),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        CooButton(
          label: 'Delete all data on this device',
          kind: ButtonKind.ghost,
          onPressed: () async {
            final yes = await confirmDialog(
              context,
              title: 'Delete everything?',
              body: 'This removes your family profile, progress and all Vault records from this device. '
                  'It can’t be undone.',
              yes: 'Delete everything',
            );
            if (yes) store.resetAll();
          },
        ),
      ]),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.title,
    required this.body,
    required this.field,
    required this.action,
    required this.onAction,
  });
  final String title;
  final String body;
  final Widget field;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: CooCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: CooText.heading),
            const SizedBox(height: 4),
            Text(body, style: CooText.small.copyWith(color: CooColors.muted)),
            const SizedBox(height: 12),
            field,
            const SizedBox(height: 12),
            CooButton(label: action, onPressed: onAction),
          ]),
        ),
      );
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: CooColors.line))),
        child: Row(children: [
          Text(label, style: CooText.small.copyWith(color: CooColors.muted)),
          const SizedBox(width: 16),
          Expanded(child: Text(value, style: CooText.bodyBold, textAlign: TextAlign.end)),
        ]),
      );
}
