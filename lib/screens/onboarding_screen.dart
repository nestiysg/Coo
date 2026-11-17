import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dates.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/characters.dart';
import '../widgets/country_picker.dart';
import '../widgets/ui.dart';

enum _Situation { planning, expecting, born }

enum _DateMode { due, lmp }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _page = 0;
  final _parent1 = TextEditingController();
  final _parent2 = TextEditingController();
  final _child = TextEditingController();
  _Situation? _situation;
  _DateMode _mode = _DateMode.due;
  IsoDate? _date;
  String? _country = deviceCountry();

  @override
  void dispose() {
    _parent1.dispose();
    _parent2.dispose();
    _child.dispose();
    super.dispose();
  }

  void _finish() {
    final store = context.read<CooStore>();
    final today = store.today;
    final date = _date;
    store.completeOnboarding(
      FamilyProfile(
        parentNames: [
          _parent1.text.trim(),
          _parent2.text.trim(),
        ].where((n) => n.isNotEmpty).toList(),
        childName: _child.text.trim().isEmpty ? 'Baby' : _child.text.trim(),
        createdAt: today,
        country: _country,
        planningStart: _situation == _Situation.planning ? today : null,
        dueDate: _situation == _Situation.expecting && date != null
            ? (_mode == _DateMode.due ? date : addDays(date, pregnancyDays))
            : null,
        birthDate: _situation == _Situation.born ? date : null,
      ),
    );
  }

  bool get _canContinue => switch (_page) {
    1 => _parent1.text.trim().isNotEmpty,
    2 => _situation != null,
    3 =>
      (_situation == _Situation.planning || _date != null) && _country != null,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    if (_page == 0) return _welcome(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Back',
                    onPressed: () => setState(() => _page--),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: _page / 3,
                        minHeight: 6,
                        color: CooColors.brand,
                        backgroundColor: CooColors.soft,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '$_page of 3',
                    style: CooText.smallBold.copyWith(color: CooColors.muted),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: switch (_page) {
                  1 => _namesPage(),
                  2 => _situationPage(),
                  _ => _datesPage(context),
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: CooColors.line)),
              ),
              child: CooButton(
                label: _page == 3 ? 'Open our journey' : 'Continue',
                onPressed: _canContinue
                    ? () => _page == 3 ? _finish() : setState(() => _page++)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _chooseSample(BuildContext context) async {
    final store = context.read<CooStore>();
    final born = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: CooColors.white,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Explore a sample family', style: CooText.title),
              const SizedBox(height: 12),
              ListTile(
                leading: const Egg(size: 44, cracked: true),
                title: const Text('Expecting', style: CooText.bodyBold),
                subtitle: const Text('24 weeks pregnant'),
                onTap: () => Navigator.pop(c, false),
              ),
              ListTile(
                leading: const PipBird(size: 44),
                title: const Text('With a newborn', style: CooText.bodyBold),
                subtitle: const Text('6 weeks old, with feeds and growth'),
                onTap: () => Navigator.pop(c, true),
              ),
            ],
          ),
        ),
      ),
    );
    if (born != null) store.loadDemo(born: born);
  }

  Widget _welcome(BuildContext context) {
    return Scaffold(
      backgroundColor: CooColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CooLogo(size: 30),
                const SizedBox(width: 8),
                Text(
                  'coo',
                  style: CooText.title.copyWith(
                    color: CooColors.brand,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 300,
              width: 342,
              child: Stack(
                children: [
                  const Positioned(
                    left: 0,
                    top: 10,
                    child: BoBird(size: 120, wave: true),
                  ),
                  const Positioned(right: 0, top: 0, child: CooBird(size: 130)),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 150,
                    child: Column(
                      children: [
                        const Egg(size: 86, cracked: true, peek: true),
                        Transform.translate(
                          offset: const Offset(0, -38),
                          child: const Nest(width: 230),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Text(
                    'From first dream\nto first day of school.',
                    style: CooText.display,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Coo guides you through every step and keeps every record safe in one place.',
                    style: CooText.body.copyWith(color: CooColors.muted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CooButton(
                    label: 'Start our journey',
                    onPressed: () => setState(() => _page = 1),
                  ),
                  const SizedBox(height: 12),
                  CooButton(
                    label: 'Explore with a sample family',
                    kind: ButtonKind.secondary,
                    onPressed: () => _chooseSample(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _namesPage() => [
    const _Guide(
      'Hello! I’m Coo. I’ll guide you through every step. First, who’s in your nest?',
    ),
    const SizedBox(height: 18),
    LabeledField(
      label: 'Your name',
      controller: _parent1,
      hint: 'e.g. Nesti',
      onChanged: (_) => setState(() {}),
    ),
    const SizedBox(height: 18),
    LabeledField(
      label: 'Partner’s name (optional)',
      controller: _parent2,
      hint: 'e.g. Bo',
      helper: 'You can invite them to share the journey later.',
    ),
  ];

  List<Widget> _situationPage() => [
    const _Guide('Where are you on your journey?'),
    const SizedBox(height: 18),
    for (final (s, art, title, sub) in [
      (
        _Situation.planning,
        const Egg(size: 56),
        'We’re planning a baby',
        'Get ready before pregnancy',
      ),
      (
        _Situation.expecting,
        const Egg(size: 56, cracked: true),
        'We’re expecting',
        'Week-by-week pregnancy steps',
      ),
      (
        _Situation.born,
        const PipBird(size: 56),
        'Our child is here',
        'From newborn to school',
      ),
    ])
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _Option(
          selected: _situation == s,
          art: art,
          title: title,
          sub: sub,
          onTap: () => setState(() {
            if (_situation != s) _date = null;
            _situation = s;
          }),
        ),
      ),
  ];

  List<Widget> _datesPage(BuildContext context) {
    final today = context.read<CooStore>().today;
    switch (_situation!) {
      case _Situation.planning:
        return [
          const _Guide(
            'Exciting! I’ll start you with the steps to take before pregnancy.',
          ),
          const SizedBox(height: 18),
          LabeledField(
            label: 'A name or nickname for your future baby (optional)',
            controller: _child,
            hint: 'e.g. Pip',
          ),
          const SizedBox(height: 18),
          CountryField(
            value: _country,
            onChanged: (c) => setState(() => _country = c),
          ),
        ];
      case _Situation.expecting:
        final computedDue = _mode == _DateMode.lmp && _date != null
            ? formatLong(addDays(_date!, pregnancyDays))
            : null;
        return [
          const _Guide('Congratulations! When is your baby due?'),
          const SizedBox(height: 18),
          SegmentedButton<_DateMode>(
            segments: const [
              ButtonSegment(
                value: _DateMode.due,
                label: Text('I know my due date'),
              ),
              ButtonSegment(
                value: _DateMode.lmp,
                label: Text('I know my last period'),
              ),
            ],
            selected: {_mode},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() {
              _mode = v.first;
              _date = null;
            }),
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: CooColors.ink,
              selectedForegroundColor: CooColors.white,
              textStyle: CooText.smallBold,
            ),
          ),
          const SizedBox(height: 18),
          if (_mode == _DateMode.due)
            DateField(
              label: 'Due date',
              value: _date,
              first: addDays(today, -30),
              last: addDays(today, pregnancyDays),
              initial: addDays(today, 180),
              helper: 'You can change this later.',
              onChanged: (d) => setState(() => _date = d),
            )
          else
            DateField(
              label: 'First day of your last period',
              value: _date,
              first: addDays(today, -pregnancyDays - 30),
              last: today,
              initial: addDays(today, -60),
              helper: computedDue == null
                  ? 'Coo will work out your due date.'
                  : 'Estimated due date: $computedDue',
              onChanged: (d) => setState(() => _date = d),
            ),
          const SizedBox(height: 18),
          LabeledField(
            label: 'Baby’s name or nickname (optional)',
            controller: _child,
            hint: 'e.g. Pip',
          ),
          const SizedBox(height: 18),
          CountryField(
            value: _country,
            onChanged: (c) => setState(() => _country = c),
          ),
        ];
      case _Situation.born:
        return [
          const _Guide('Lovely! Tell me about your little one.'),
          const SizedBox(height: 18),
          LabeledField(
            label: 'Child’s name',
            controller: _child,
            hint: 'e.g. Pip',
          ),
          const SizedBox(height: 18),
          DateField(
            label: 'Date of birth',
            value: _date,
            first: addDays(today, -365 * 7),
            last: today,
            initial: addDays(today, -90),
            helper: 'Coo currently covers children up to school age.',
            onChanged: (d) => setState(() => _date = d),
          ),
          const SizedBox(height: 18),
          CountryField(
            value: _country,
            onChanged: (c) => setState(() => _country = c),
          ),
        ];
    }
  }
}

class _Guide extends StatelessWidget {
  const _Guide(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      const CooBird(size: 64),
      const SizedBox(width: 10),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: CooColors.soft,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
          ),
          child: Text(text, style: CooText.bodyBold),
        ),
      ),
    ],
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.selected,
    required this.art,
    required this.title,
    required this.sub,
    required this.onTap,
  });
  final bool selected;
  final Widget art;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? CooColors.soft : CooColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CooRadius.md),
        side: BorderSide(
          color: selected ? CooColors.ink : const Color(0xFFDDDDDD),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(CooRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              art,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: CooText.bodyBold.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      sub,
                      style: CooText.small.copyWith(color: CooColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
