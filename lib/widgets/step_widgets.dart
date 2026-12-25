import 'package:material_ui/material_ui.dart';

import '../data/dates.dart';
import '../data/models.dart';
import '../screens/step_screen.dart';
import '../theme.dart';
import 'art.dart';
import 'ui.dart';

void openStep(BuildContext context, String stepId) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => StepScreen(stepId: stepId)));
}

/// The big Airbnb-style card for the most important step this week.
class HeroStepCard extends StatelessWidget {
  const HeroStepCard({super.key, required this.resolved, required this.today});
  final ResolvedStep resolved;
  final IsoDate today;

  @override
  Widget build(BuildContext context) {
    final step = resolved.step;
    return InkWell(
      onTap: () => openStep(context, step.id),
      borderRadius: BorderRadius.circular(CooRadius.md),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
        decoration: Puffy.tile(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 210,
              decoration: Puffy.inset(color: stageTint[step.stage]),
              child: Stack(
                children: [
                  Positioned(
                    top: 12,
                    left: 12,
                    child: StatusBadge(resolved: resolved, today: today),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: StageScene(stage: step.stage, size: 150),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    step.title,
                    style: CooText.bodyBold.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (step.priority == Priority.must) ...[
                  const SizedBox(width: 12),
                  Text('★ Must-do', style: CooText.smallBold),
                ],
              ],
            ),
            Text(
              step.summary,
              style: CooText.small.copyWith(color: CooColors.muted),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${resolved.tasksDone} of ${resolved.taskTotal}',
                    style: CooText.smallBold,
                  ),
                  TextSpan(
                    text: ' tasks done',
                    style: CooText.small.copyWith(color: CooColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A smaller card, two per row.
class MiniStepCard extends StatelessWidget {
  const MiniStepCard({super.key, required this.resolved, required this.today});
  final ResolvedStep resolved;
  final IsoDate today;

  @override
  Widget build(BuildContext context) {
    final step = resolved.step;
    return InkWell(
      onTap: () => openStep(context, step.id),
      borderRadius: BorderRadius.circular(CooRadius.md),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        decoration: Puffy.tile(radius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 116,
              decoration: Puffy.inset(radius: 14, color: stageTint[step.stage]),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: StageScene(stage: step.stage, size: 78),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    right: 8,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: StatusBadge(
                        resolved: resolved,
                        today: today,
                        compact: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              step.title,
              style: CooText.smallBold,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              resolved.taskTotal == 0
                  ? 'Your own step'
                  : '${resolved.tasksDone} of ${resolved.taskTotal} tasks done',
              style: CooText.caption.copyWith(
                color: CooColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line in a step list.
class StepRow extends StatelessWidget {
  const StepRow({super.key, required this.resolved, required this.today});
  final ResolvedStep resolved;
  final IsoDate today;

  @override
  Widget build(BuildContext context) {
    final r = resolved;
    final range = r.start != null && r.end != null
        ? '${formatShort(r.start!, today)} – ${formatShort(r.end!, today)}${r.estimated ? ' (est.)' : ''}'
        : '';
    final when = switch (r.status) {
      StepStatus.done =>
        'Done${r.progress.doneAt != null ? ' · ${formatShort(r.progress.doneAt!, today)}' : ''}',
      StepStatus.past || StepStatus.unavailable => 'Not needed now',
      StepStatus.catchup => 'Before you joined · tap to tick off',
      StepStatus.overdue => 'Overdue · $range',
      _ => range,
    };
    final ring = switch (r.status) {
      StepStatus.overdue => CooColors.brand,
      StepStatus.due => CooColors.sun,
      _ => CooColors.checkRing,
    };
    return InkWell(
      onTap: () => openStep(context, r.step.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CheckCircle(checked: r.status == StepStatus.done, ring: ring),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.step.title,
                    style: CooText.bodyBold.copyWith(
                      color: r.status == StepStatus.done
                          ? CooColors.muted
                          : CooColors.ink,
                    ),
                  ),
                  Text(
                    when,
                    style: CooText.small.copyWith(
                      color: r.status == StepStatus.overdue
                          ? CooColors.brandDark
                          : CooColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: CooColors.muted),
          ],
        ),
      ),
    );
  }
}
