import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dates.dart';
import '../data/engine.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/characters.dart';
import '../widgets/step_widgets.dart';
import '../widgets/ui.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final today = store.today;
    final items = upcoming(
      store.profile!,
      store.progress,
      today,
      custom: store.customSteps,
    );

    // Overdue and open steps go under "Now" (by deadline); others under the month they open.
    final groups = <String, List<ResolvedStep>>{};
    for (final r in items) {
      final key = r.status == StepStatus.overdue || r.status == StepStatus.due
          ? 'Now'
          : monthLabel(r.progress.scheduledFor ?? r.start!);
      (groups[key] ??= []).add(r);
    }
    groups['Now']?.sort((a, b) => a.end!.compareTo(b.end!));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          const Text('Calendar', style: CooText.display),
          Text(
            'The next 12 months for ${store.profile!.childName}',
            style: CooText.small.copyWith(color: CooColors.muted),
          ),
          if (groups.isEmpty)
            const EmptyState(
              art: CooBird(size: 110),
              title: 'Nothing scheduled',
              body: 'New steps will appear here as they come up.',
            ),
          for (final e in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 6),
              child: SectionTitle(e.key),
            ),
            for (final r in e.value) _CalendarRow(r: r, today: today),
          ],
        ],
      ),
    );
  }
}

class _CalendarRow extends StatelessWidget {
  const _CalendarRow({required this.r, required this.today});
  final ResolvedStep r;
  final IsoDate today;

  @override
  Widget build(BuildContext context) {
    final scheduled = r.progress.scheduledFor;
    final date =
        scheduled ?? (r.status == StepStatus.upcoming ? r.start! : r.end!);
    final (String line, Color tone) = scheduled != null
        ? ('Appointment ${relativeDays(scheduled, today)}', CooColors.brand)
        : switch (r.status) {
            StepStatus.overdue => (
              'Overdue since ${formatShort(r.end!, today)}',
              CooColors.brandDark,
            ),
            StepStatus.due => (
              'Do by ${formatShort(r.end!, today)}',
              CooColors.ink,
            ),
            _ => (
              'Opens ${formatShort(r.start!, today)}${r.estimated ? ' (estimated)' : ''}',
              CooColors.muted,
            ),
          };
    return InkWell(
      onTap: () => openStep(context, r.step.id),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: CooColors.line)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 56,
              decoration: BoxDecoration(
                color: scheduled != null ? CooColors.brand : CooColors.soft,
                borderRadius: BorderRadius.circular(CooRadius.sm),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    shortMonth(date),
                    style: CooText.caption.copyWith(
                      color: scheduled != null
                          ? CooColors.white
                          : CooColors.muted,
                    ),
                  ),
                  Text(
                    '${dayOfMonth(date)}',
                    style: CooText.heading.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheduled != null
                          ? CooColors.white
                          : CooColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.step.title, style: CooText.bodyBold),
                  Text(line, style: CooText.small.copyWith(color: tone)),
                ],
              ),
            ),
            if (r.step.priority == Priority.must)
              Semantics(
                label: 'Must-do',
                child: const Text(
                  '★',
                  style: TextStyle(color: CooColors.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
