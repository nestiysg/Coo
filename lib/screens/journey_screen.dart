import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../data/dates.dart';
import '../data/engine.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/nestiy.dart';
import '../widgets/feed_strip.dart';
import '../widgets/own_step_sheet.dart';
import '../widgets/step_widgets.dart';
import '../widgets/ui.dart';

String journeySubtitle(FamilyProfile profile, IsoDate today) {
  final stage = currentStage(profile, today);
  return switch (stage) {
    StageId.planning => 'Planning · getting ready',
    StageId.pregnancy =>
      'Pregnancy · Week ${pregnancyWeek(profile, today)?.weeks ?? '?'} · Due ${formatShort(profile.dueDate!, today)}',
    _ =>
      '${stageById(stage).label} · ${formatAge(profile.birthDate!, today)} old',
  };
}

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({
    super.key,
    required this.onOpenFamily,
    required this.onOpenBaby,
  });
  final VoidCallback onOpenFamily;
  final VoidCallback onOpenBaby;

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> {
  /// The stage tab the parent picked, and the stage the family was in at that moment.
  /// When life moves on (e.g. the baby is born) the view snaps back to the current stage.
  ({StageId stage, StageId when})? _picked;
  bool _showCatchUp = false;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final profile = store.profile!;
    final progress = store.progress;
    final today = store.today;
    final nowStage = currentStage(profile, today);
    final selected = _picked != null && _picked!.when == nowStage
        ? _picked!.stage
        : nowStage;

    final custom = store.customSteps;
    final week = thisWeek(profile, progress, today, custom: custom);
    final weekIds = week.map((r) => r.step.id).toSet();
    final soon = upcoming(profile, progress, today, days: 120, custom: custom)
        .where(
          (r) =>
              r.status == StepStatus.upcoming && !weekIds.contains(r.step.id),
        )
        .take(3)
        .toList();
    final earlier = catchUp(profile, progress, today);
    final babyOverdue =
        nowStage == StageId.pregnancy &&
        profile.dueDate != null &&
        profile.dueDate!.compareTo(today) < 0;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _SearchPill(
              name: profile.childName,
              subtitle: journeySubtitle(profile, today),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _StageBarDelegate(
              selected: selected,
              now: nowStage,
              onSelect: (s) =>
                  setState(() => _picked = (stage: s, when: nowStage)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
            sliver: SliverList.list(
              children: [
                if (babyOverdue)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Material(
                      color: CooColors.sunSoft,
                      borderRadius: BorderRadius.circular(CooRadius.md),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(CooRadius.md),
                        onTap: widget.onOpenFamily,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Has ${profile.childName} arrived? 🎉',
                                style: CooText.smallBold,
                              ),
                              Text(
                                'Add the birth date in Family to unlock the newborn steps.',
                                style: CooText.small.copyWith(
                                  color: CooColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                if (profile.birthDate != null && selected == nowStage) ...[
                  NextFeedStrip(onTap: widget.onOpenBaby),
                  const SizedBox(height: 22),
                ],
                if (selected == nowStage) ...[
                  const SectionTitle('This week’s steps'),
                  if (week.isEmpty)
                    const EmptyState(
                      art: NestiyImage(NestiyPose.celebrate, size: 120),
                      title: 'You’re all caught up',
                      body: 'Nothing needs doing this week. I’ll let you know when the next step opens.',
                    )
                  else ...[
                    const SizedBox(height: 12),
                    HeroStepCard(resolved: week.first, today: today),
                    if (week.length > 1) ...[
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, c) {
                          final w = (c.maxWidth - 14) / 2;
                          return Wrap(
                            spacing: 14,
                            runSpacing: 18,
                            children: [
                              for (final r in week.skip(1))
                                SizedBox(
                                  width: w,
                                  child: MiniStepCard(
                                    resolved: r,
                                    today: today,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ],
                  if (earlier.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _CatchUpCard(
                      items: earlier,
                      today: today,
                      open: _showCatchUp,
                      onToggle: () =>
                          setState(() => _showCatchUp = !_showCatchUp),
                    ),
                  ],
                  if (soon.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    const SectionTitle('Coming up'),
                    for (final r in soon) StepRow(resolved: r, today: today),
                  ],
                  const SizedBox(height: 18),
                  _AddOwnStep(stage: nowStage),
                ] else ...[
                  _StageOverview(
                    stage: selected,
                    list: stageSteps(
                      selected,
                      profile,
                      progress,
                      today,
                      custom: custom,
                    ),
                    today: today,
                  ),
                  const SizedBox(height: 12),
                  _AddOwnStep(stage: selected),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.name, required this.subtitle});
  final String name;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(24, 8, 24, 0),
    height: 60,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    decoration: BoxDecoration(
      color: CooColors.white,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: CooColors.line),
      boxShadow: [
        BoxShadow(
          color: CooColors.shadow,
          blurRadius: 12,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        Icon(Icons.route_rounded, color: CooColors.brand),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$name’s journey',
                style: CooText.smallBold.copyWith(fontSize: 14),
              ),
              Text(
                subtitle,
                style: CooText.caption.copyWith(
                  color: CooColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StageBarDelegate extends SliverPersistentHeaderDelegate {
  _StageBarDelegate({
    required this.selected,
    required this.now,
    required this.onSelect,
  });
  final StageId selected;
  final StageId now;
  final ValueChanged<StageId> onSelect;

  /// The theme it was built for. A pinned header is only rebuilt when [shouldRebuild] says so.
  final CooPalette palette = CooTheme.palette;

  @override
  double get minExtent => 84;
  @override
  double get maxExtent => 84;

  @override
  bool shouldRebuild(_StageBarDelegate old) =>
      old.selected != selected ||
      old.now != now ||
      !identical(old.palette, palette);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: CooColors.page,
        border: Border(bottom: BorderSide(color: CooColors.line)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        children: [
          for (final s in stages)
            Semantics(
              selected: s.id == selected,
              button: true,
              child: InkWell(
                onTap: () => onSelect(s.id),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 9),
                  padding: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: s.id == selected
                            ? CooColors.brand
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Column(
                        children: [
                          Opacity(
                            // Each stage in its own colour; the others fade a little.
                            opacity: s.id == selected ? 1 : 0.55,
                            child: StageIcon(
                              stage: s.id,
                              size: 26,
                              color: stageColor(s.id),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.label,
                            style: CooText.caption.copyWith(
                              fontSize: 12,
                              color: s.id == selected
                                  ? CooColors.ink
                                  : CooColors.muted,
                            ),
                          ),
                        ],
                      ),
                      if (s.id == now)
                        Positioned(
                          top: 0,
                          right: -4,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: CooColors.brand,
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox(width: 8, height: 8),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CatchUpCard extends StatelessWidget {
  const _CatchUpCard({
    required this.items,
    required this.today,
    required this.open,
    required this.onToggle,
  });
  final List<ResolvedStep> items;
  final IsoDate today;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => CooCard(
    child: Column(
      children: [
        InkWell(
          onTap: onToggle,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catch up: ${items.length} earlier steps',
                      style: CooText.bodyBold,
                    ),
                    Text(
                      'These were before you joined Coo. Tick off what you’ve already done.',
                      style: CooText.small.copyWith(color: CooColors.muted),
                    ),
                  ],
                ),
              ),
              AnimatedRotation(
                turns: open ? 0.25 : 0,
                duration: const Duration(milliseconds: 180),
                child: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        if (open) ...[
          const SizedBox(height: 6),
          for (final r in items) StepRow(resolved: r, today: today),
        ],
      ],
    ),
  );
}

class _StageOverview extends StatelessWidget {
  const _StageOverview({
    required this.stage,
    required this.list,
    required this.today,
  });
  final StageId stage;
  final List<ResolvedStep> list;
  final IsoDate today;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final c = stageCompletion(
      stage,
      store.progress,
      profile: store.profile,
      custom: store.customSteps,
    );
    final info = stageById(stage);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 170,
          width: double.infinity,
          alignment: Alignment.bottomCenter,
          padding: const EdgeInsets.only(bottom: 12),
          decoration: Puffy.tile(tint: stageTint[stage]),
          child: StageScene(stage: stage, size: 130),
        ),
        const SizedBox(height: 14),
        Text(info.label, style: CooText.title),
        Text(
          info.tagline,
          style: CooText.small.copyWith(color: CooColors.muted),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: c.total == 0 ? 0 : c.done / c.total,
                  minHeight: 8,
                  color: CooColors.teal,
                  backgroundColor: CooColors.soft,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${c.done}/${c.total}', style: CooText.smallBold),
          ],
        ),
        const SizedBox(height: 8),
        for (final r in list) StepRow(resolved: r, today: today),
      ],
    );
  }
}

/// "Add your own step": anything the family wants to remember, with a date.
class _AddOwnStep extends StatelessWidget {
  const _AddOwnStep({required this.stage});
  final StageId stage;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () => showOwnStepSheet(context, stage: stage),
    icon: const Icon(Icons.add_rounded),
    label: const Text('Add your own step'),
    style: OutlinedButton.styleFrom(
      foregroundColor: CooColors.ink,
      minimumSize: const Size(double.infinity, 50),
      side: BorderSide(color: CooColors.line, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CooRadius.md),
      ),
    ),
  );
}
