import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dates.dart';
import '../data/feeding.dart';
import '../data/models.dart';
import '../data/sources.dart';
import '../data/store.dart';
import '../services/feed_reminders.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/nestiy.dart';
import '../widgets/live_clock.dart';
import '../widgets/ui.dart';

// Breast feeds in coral, bottles in teal (Coo's own colours).
const _breastColor = Color(0xFFFF7A6B);
const _bottleColor = Color(0xFF2A9E8F);

/// Feeding and growth, for after the baby is born: open it and log a feed in one tap.
class BabyScreen extends StatefulWidget {
  const BabyScreen({super.key, required this.onOpenFamily});
  final VoidCallback onOpenFamily;

  @override
  State<BabyScreen> createState() => _BabyScreenState();
}

class _BabyScreenState extends State<BabyScreen> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // Keeps the countdown and the feed timer up to date.
    if (!cooLiveClock) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final p = store.profile!;
    if (p.birthDate == null) {
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Baby', style: CooText.display),
            EmptyState(
              art: const NestiyImage(NestiyPose.cooEgg, size: 130),
              title: 'Feeding and growth start when ${p.childName} arrives',
              body: 'Then you can log feeds in one tap, get a reminder before the next one, and follow weight and height here.',
            ),
            CooButton(
              label: 'Has ${p.childName} arrived?',
              kind: ButtonKind.secondary,
              onPressed: widget.onOpenFamily,
            ),
          ],
        ),
      );
    }

    final now = store.now;
    final ageDays = daysBetween(p.birthDate!, store.today);
    final interval = intervalFor(store.feedSettings, ageDays, store.feeds);
    final suggestion = suggestedInterval(
      ageDays,
      usual: usualType(store.feeds),
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          Text('Baby', style: CooText.display),
          Text(
            '${p.childName} · ${formatAge(p.birthDate!, store.today)} old',
            style: CooText.small.copyWith(color: CooColors.muted),
          ),
          const SizedBox(height: 16),
          if (store.activeFeed != null)
            _ActiveFeedCard(feed: store.activeFeed!, now: now)
          else
            _NextFeedCard(store: store, interval: interval, now: now),
          const SizedBox(height: 16),
          _IntervalCard(
            store: store,
            interval: interval,
            suggestion: suggestion,
            ageDays: ageDays,
          ),
          const SizedBox(height: 22),
          const SectionTitle('Today'),
          const SizedBox(height: 8),
          _TodayCard(store: store, now: now),
          const SizedBox(height: 22),
          const SectionTitle('Last 7 days'),
          const SizedBox(height: 8),
          _WeekChart(days: feedsByDay(store.feeds, now)),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(child: SectionTitle('Growth')),
              TextButton.icon(
                onPressed: () => _showGrowthSheet(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add weight & height'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _GrowthCard(
            records: store.records
                .where((r) => r.category == RecordCategory.growth)
                .toList(),
            birth: p.birthDate!,
          ),
          const SizedBox(height: 18),
          Text(
            'Feed when your baby shows hunger signs, day and night. Coo’s timings are typical, not rules: '
            'follow your doctor, midwife or child health nurse, and get help quickly if your baby is feeding much less than usual, '
            'has fewer wet nappies or seems unwell.',
            style: CooText.small.copyWith(color: CooColors.muted),
          ),
          const SizedBox(height: 6),
          for (final s in feedingSources)
            LinkRow(
              icon: Icons.menu_book_rounded,
              label: 'Source: ${s.name}',
              url: s.url,
            ),
        ],
      ),
    );
  }
}

/* ───────────── Next feed ───────────── */

class _NextFeedCard extends StatelessWidget {
  const _NextFeedCard({
    required this.store,
    required this.interval,
    required this.now,
  });
  final CooStore store;
  final int interval;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final last = lastFeed(store.feeds);
    final due = nextFeedDue(store.feeds, interval);
    final side = nextSide(store.feeds);
    // Which button was used for the last feed, so it can be marked "Last time".
    final lastBottle = last?.type == FeedType.bottle;
    final lastLeft =
        last?.type == FeedType.breast &&
        (last?.side == BreastSide.left || last?.side == BreastSide.both);
    final lastRight =
        last?.type == FeedType.breast &&
        (last?.side == BreastSide.right || last?.side == BreastSide.both);
    final mins = due?.difference(now).inMinutes;
    final (String headline, Color tone) = switch (mins) {
      null => ('Log the first feed', CooColors.ink),
      > 0 => ('in ${formatMinutes(mins)}', CooColors.ink),
      > -5 => ('Due now', CooColors.warning),
      _ => ('${formatMinutes(-mins)} late', CooColors.warning),
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: Puffy.tile(radius: CooRadius.lg, tint: CooColors.peachSoft),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next feed',
                      style: CooText.smallBold.copyWith(color: CooColors.muted),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        headline,
                        style: CooText.display.copyWith(
                          color: tone,
                          fontSize: 32,
                        ),
                      ),
                    ),
                    if (due != null)
                      Text(
                        'Due at ${formatClock(due)}',
                        style: CooText.bodyBold,
                      ),
                  ],
                ),
              ),
              const NestiyImage(NestiyPose.wink, size: 84),
            ],
          ),
          if (last != null) ...[
            const SizedBox(height: 6),
            Text(
              'Last fed ${formatClock(last.startedAt)} · ${describeFeed(last)}',
              style: CooText.small,
            ),
          ],
          if (side != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: Puffy.pill(),
              child: Text(
                'Offer the ${sideLabel(side).toLowerCase()} side first',
                style: CooText.caption.copyWith(color: CooColors.brandDark),
              ),
            ),
          ],
          SizedBox(height: lastLeft || lastRight || lastBottle ? 22 : 14),
          Row(
            children: [
              Expanded(
                child: _BigButton(
                  label: 'Left',
                  usedLast: lastLeft,
                  icon: Icons.chevron_left_rounded,
                  color: _breastColor,
                  highlighted: side == BreastSide.left,
                  onTap: () => store.startFeed(BreastSide.left),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BigButton(
                  label: 'Right',
                  usedLast: lastRight,
                  icon: Icons.chevron_right_rounded,
                  color: _breastColor,
                  highlighted: side == BreastSide.right,
                  onTap: () => store.startFeed(BreastSide.right),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BigButton(
                  label: 'Bottle',
                  icon: Icons.local_drink_outlined,
                  color: _bottleColor,
                  usedLast: lastBottle,
                  onTap: () => _showBottleSheet(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: () => _showPastFeedSheet(context),
              child: const Text('Log an earlier feed'),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.highlighted = false,
    this.usedLast = false,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool highlighted;

  /// Marks the button used for the last feed with a "Last time" tag.
  final bool usedLast;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label:
        (label == 'Bottle'
            ? 'Log a bottle feed'
            : 'Start feeding on the ${label.toLowerCase()} side') +
        (usedLast ? ', used last time' : ''),
    excludeSemantics: true,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        _button(),
        if (usedLast)
          Positioned(
            top: -10,
            left: 0,
            right: 0,
            child: Center(
              key: ValueKey('last-time-$label'),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: CooColors.ink,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.history_rounded,
                        size: 12,
                        color: CooColors.white,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Last time',
                        style: CooText.caption.copyWith(
                          color: CooColors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _button() => Material(
    color: highlighted ? color : CooColors.white,
    borderRadius: BorderRadius.circular(CooRadius.md),
    child: InkWell(
      borderRadius: BorderRadius.circular(CooRadius.md),
      onTap: onTap,
      child: Container(
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(CooRadius.md),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: highlighted ? CooColors.onBrand : color),
            Text(
              label,
              style: CooText.bodyBold.copyWith(
                color: highlighted ? CooColors.onBrand : color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ActiveFeedCard extends StatelessWidget {
  const _ActiveFeedCard({required this.feed, required this.now});
  final ActiveFeed feed;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final store = context.read<CooStore>();
    final secs = math.max(0, now.difference(feed.startedAt).inSeconds);
    final clock =
        '${(secs ~/ 60).toString().padLeft(2, '0')}:${(secs % 60).toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _breastColor,
        borderRadius: BorderRadius.circular(CooRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Feeding now · ${sideLabel(feed.side)}',
            style: CooText.bodyBold.copyWith(color: CooColors.onBrand),
          ),
          Text(
            clock,
            style: CooText.display.copyWith(
              color: CooColors.onBrand,
              fontSize: 52,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            'Started ${formatClock(feed.startedAt)}',
            style: CooText.small.copyWith(color: CooColors.onBrand),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (feed.side != BreastSide.both) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: store.switchActiveSide,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CooColors.onBrand,
                      side: const BorderSide(color: CooColors.onBrand),
                      minimumSize: const Size(0, 50),
                    ),
                    child: const Text('Switch side'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final f = store.stopFeed();
                    if (f != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Saved: ${describeFeed(f)}')),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: CooColors.onBrand,
                    foregroundColor: CooColors.brandDark,
                    minimumSize: const Size(0, 50),
                  ),
                  child: const Text(
                    'Stop & save',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          Center(
            child: TextButton(
              onPressed: store.cancelActiveFeed,
              style: TextButton.styleFrom(foregroundColor: CooColors.onBrand),
              child: const Text('Cancel this feed'),
            ),
          ),
        ],
      ),
    );
  }
}

/* ───────────── Interval and reminders ───────────── */

class _IntervalCard extends StatelessWidget {
  const _IntervalCard({
    required this.store,
    required this.interval,
    required this.suggestion,
    required this.ageDays,
  });
  final CooStore store;
  final int interval;
  final SuggestedInterval suggestion;
  final int ageDays;

  @override
  Widget build(BuildContext context) {
    final s = store.feedSettings;
    final custom = s.intervalMinutes != null;
    return CooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Feeding every ${formatMinutes(interval)}',
                  style: CooText.heading,
                ),
              ),
              if (custom)
                TextButton(
                  onPressed: () => store.updateFeedSettings(
                    s.copyWith(intervalMinutes: () => null),
                  ),
                  child: const Text('Use suggestion'),
                ),
            ],
          ),
          Text(
            'Coo suggests ${suggestion.range} at ${formatAge(store.profile!.birthDate!, store.today)}'
            '${custom ? '. You chose your own gap.' : '. Adjust it to suit your baby.'}',
            style: CooText.small.copyWith(color: CooColors.muted),
          ),
          Slider(
            value: interval.clamp(60, 360).toDouble(),
            min: 60,
            max: 360,
            divisions: 20,
            label: formatMinutes(interval),
            activeColor: CooColors.brand,
            semanticFormatterCallback: (v) =>
                'Every ${formatMinutes(v.round())}',
            onChanged: (v) => store.updateFeedSettings(
              s.copyWith(intervalMinutes: () => v.round()),
            ),
          ),
          const Divider(height: 8),
          // Its own Material, so the tap ripple shows on the card.
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: s.reminders,
              activeThumbColor: CooColors.brand,
              title: Text('Feeding reminders', style: CooText.bodyBold),
              subtitle: Text(
                '${s.remindBeforeMinutes} min before, when it’s due, and if it’s 30 min late',
                style: CooText.small.copyWith(color: CooColors.muted),
              ),
              onChanged: (on) async {
                if (on) {
                  final ok = await context
                      .read<FeedReminders>()
                      .requestPermission();
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Notifications are off for Coo. Turn them on in your phone’s Settings to get reminders.',
                        ),
                      ),
                    );
                  }
                }
                store.updateFeedSettings(s.copyWith(reminders: on));
              },
            ),
          ),
        ],
      ),
    );
  }
}

/* ───────────── Today ───────────── */

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.store, required this.now});
  final CooStore store;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final today = feedsToday(store.feeds, now);
    final ml = today.fold(0, (a, f) => a + (f.amountMl ?? 0));
    final mins = today.fold(0, (a, f) => a + (f.minutes ?? 0));
    return CooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            today.isEmpty
                ? 'No feeds yet today'
                : '${today.length} feeds · ${mins > 0 ? '$mins min on the breast' : ''}${mins > 0 && ml > 0 ? ' · ' : ''}${ml > 0 ? '$ml ml by bottle' : ''}',
            style: CooText.bodyBold,
          ),
          const SizedBox(height: 10),
          Semantics(
            label: 'Today’s feeds on a 24 hour line',
            child: SizedBox(
              height: 34,
              width: double.infinity,
              child: CustomPaint(painter: _DayLinePainter(today, now)),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final h in ['12 am', '6 am', '12 pm', '6 pm', '12 am'])
                Text(
                  h,
                  style: CooText.caption.copyWith(
                    color: CooColors.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          if (today.isNotEmpty) const Divider(height: 22),
          for (final f in today.reversed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: f.type == FeedType.bottle
                          ? _bottleColor
                          : _breastColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 64,
                    child: Text(
                      formatClock(f.startedAt),
                      style: CooText.smallBold,
                    ),
                  ),
                  Expanded(child: Text(describeFeed(f), style: CooText.small)),
                  IconButton(
                    tooltip: 'Delete this feed',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: CooColors.muted,
                    ),
                    onPressed: () async {
                      final yes = await confirmDialog(
                        context,
                        title: 'Delete this feed?',
                        body: describeFeed(f),
                        yes: 'Delete',
                      );
                      if (yes) store.deleteFeed(f.id);
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DayLinePainter extends CustomPainter {
  _DayLinePainter(this.feeds, this.now);
  final List<Feed> feeds;
  final DateTime now;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final line = Paint()
      ..color = CooColors.line
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(4, y), Offset(size.width - 4, y), line);
    double x(DateTime t) =>
        4 + (t.hour * 60 + t.minute) / 1440 * (size.width - 8);
    // So far today.
    canvas.drawLine(
      Offset(4, y),
      Offset(x(now), y),
      line..color = CooColors.brandSoft.withValues(alpha: 1),
    );
    for (final f in feeds) {
      final w = f.type == FeedType.breast && f.minutes != null
          ? math.max(8.0, f.minutes! / 1440 * (size.width - 8))
          : 8.0;
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x(f.startedAt) - 4, y - 9, w, 18),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        r,
        Paint()
          ..color = f.type == FeedType.bottle ? _bottleColor : _breastColor,
      );
    }
    canvas.drawCircle(Offset(x(now), y), 4, Paint()..color = CooColors.ink);
  }

  @override
  bool shouldRepaint(_DayLinePainter old) => true;
}

/* ───────────── Week chart ───────────── */

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days});
  final List<DayFeeds> days;

  @override
  Widget build(BuildContext context) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxCount = days.fold(1, (a, d) => math.max(a, d.count));
    final avg = days.where((d) => d.count > 0).isEmpty
        ? 0
        : (days.fold(0, (a, d) => a + d.count) /
                  days.where((d) => d.count > 0).length)
              .round();
    return CooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            avg == 0 ? 'Feeds per day' : 'About $avg feeds a day',
            style: CooText.bodyBold,
          ),
          const SizedBox(height: 12),
          Semantics(
            label:
                'Feeds per day: ${days.map((d) => '${names[d.day.weekday - 1]} ${d.count}').join(', ')}',
            excludeSemantics: true,
            child: SizedBox(
              height: 130,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < days.length; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${days[i].count}',
                            style: CooText.caption.copyWith(
                              color: i == days.length - 1
                                  ? CooColors.brandDark
                                  : CooColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // The bars share whatever height the labels leave, so larger
                          // text sizes never overflow.
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionallySizedBox(
                                heightFactor: math.max(
                                  0.02,
                                  days[i].count / maxCount,
                                ),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: i == days.length - 1
                                        ? CooColors.brand
                                        : CooColors.peachSoft,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                      bottom: Radius.circular(2),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            i == days.length - 1
                                ? 'Today'
                                : names[days[i].day.weekday - 1],
                            style: CooText.caption.copyWith(
                              fontWeight: FontWeight.w500,
                              color: CooColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ───────────── Growth ───────────── */

class _GrowthCard extends StatelessWidget {
  const _GrowthCard({required this.records, required this.birth});
  final List<VaultRecord> records;
  final IsoDate birth;

  @override
  Widget build(BuildContext context) {
    final weights = records.where((r) => r.weightKg != null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final heights = records.where((r) => r.heightCm != null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (weights.isEmpty && heights.isEmpty) {
      return CooCard(
        child: Text(
          'Add weight and height after each check-up to see how your baby is growing.',
          style: CooText.small.copyWith(color: CooColors.muted),
        ),
      );
    }
    String n(double v) => v == v.roundToDouble()
        ? v.toStringAsFixed(0)
        : v.toStringAsFixed(v * 10 == (v * 10).roundToDouble() ? 1 : 2);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _MiniGrowth(
            label: 'Weight',
            value: weights.isEmpty ? '–' : '${n(weights.last.weightKg!)} kg',
            change: weights.length < 2
                ? null
                : '+${n(weights.last.weightKg! - weights.first.weightKg!)} kg since ${formatShort(weights.first.date)}',
            points: [
              for (final r in weights)
                (x: daysBetween(birth, r.date).toDouble(), y: r.weightKg!),
            ],
            color: CooColors.brand,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _MiniGrowth(
            label: 'Height',
            value: heights.isEmpty ? '–' : '${n(heights.last.heightCm!)} cm',
            change: heights.length < 2
                ? null
                : '+${n(heights.last.heightCm! - heights.first.heightCm!)} cm since ${formatShort(heights.first.date)}',
            points: [
              for (final r in heights)
                (x: daysBetween(birth, r.date).toDouble(), y: r.heightCm!),
            ],
            color: _bottleColor,
          ),
        ),
      ],
    );
  }
}

class _MiniGrowth extends StatelessWidget {
  const _MiniGrowth({
    required this.label,
    required this.value,
    required this.points,
    required this.color,
    this.change,
  });
  final String label;
  final String value;
  final String? change;
  final List<({double x, double y})> points;
  final Color color;

  @override
  Widget build(BuildContext context) => CooCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: CooText.small.copyWith(color: CooColors.muted)),
        Text(value, style: CooText.title),
        if (change != null)
          Text(
            change!,
            style: CooText.caption.copyWith(
              color: CooColors.teal,
              fontWeight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: 8),
        Semantics(
          label: '$label chart, ${points.length} measurements',
          child: SizedBox(
            height: 70,
            width: double.infinity,
            child: CustomPaint(painter: _GrowthPainter(points, color)),
          ),
        ),
      ],
    ),
  );
}

class _GrowthPainter extends CustomPainter {
  _GrowthPainter(this.points, this.color);
  final List<({double x, double y})> points;
  final Color color;
  final CooPalette palette = CooTheme.palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final xs = points.map((p) => p.x), ys = points.map((p) => p.y);
    final x0 = xs.reduce(math.min), x1 = xs.reduce(math.max);
    final y0 = ys.reduce(math.min), y1 = ys.reduce(math.max);
    Offset at(({double x, double y}) p) => Offset(
      6 + (x1 == x0 ? 0.5 : (p.x - x0) / (x1 - x0)) * (size.width - 12),
      size.height -
          6 -
          (y1 - y0 < 0.01 ? 0.5 : (p.y - y0) / (y1 - y0)) * (size.height - 12),
    );
    final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final p in points.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    final fill = Path.from(path)
      ..lineTo(at(points.last).dx, size.height)
      ..lineTo(at(points.first).dx, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.12));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (final p in points) {
      canvas.drawCircle(at(p), 3.5, Paint()..color = CooColors.white);
      canvas.drawCircle(
        at(p),
        3.5,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_GrowthPainter old) =>
      old.points != points || !identical(old.palette, palette);
}

/* ───────────── Sheets ───────────── */

Future<void> _showBottleSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CooColors.white,
      builder: (_) => const _FeedSheet(bottleOnly: true),
    );

Future<void> _showPastFeedSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CooColors.white,
      builder: (_) => const _FeedSheet(bottleOnly: false),
    );

class _FeedSheet extends StatefulWidget {
  const _FeedSheet({required this.bottleOnly});
  final bool bottleOnly;

  @override
  State<_FeedSheet> createState() => _FeedSheetState();
}

class _FeedSheetState extends State<_FeedSheet> {
  late FeedType _type = widget.bottleOnly ? FeedType.bottle : FeedType.breast;
  BreastSide _side = BreastSide.left;
  int _minutes = 15;
  int _ml = 90;
  BottleMilk _milk = BottleMilk.breastMilk;
  late DateTime _at = context.read<CooStore>().now;

  @override
  Widget build(BuildContext context) {
    final store = context.read<CooStore>();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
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
              widget.bottleOnly ? 'Bottle feed' : 'Log a feed',
              style: CooText.title,
            ),
            const SizedBox(height: 14),
            if (!widget.bottleOnly) ...[
              _Chips<FeedType>(
                values: FeedType.values,
                selected: _type,
                label: (t) => t == FeedType.breast ? 'Breast' : 'Bottle',
                onSelect: (t) => setState(() => _type = t),
              ),
              const SizedBox(height: 14),
            ],
            if (_type == FeedType.breast) ...[
              Text('Side', style: CooText.smallBold),
              const SizedBox(height: 6),
              _Chips<BreastSide>(
                values: BreastSide.values,
                selected: _side,
                label: sideLabel,
                onSelect: (s) => setState(() => _side = s),
              ),
              const SizedBox(height: 14),
              Text('How long', style: CooText.smallBold),
              const SizedBox(height: 6),
              _Chips<int>(
                values: const [5, 10, 15, 20, 30, 40],
                selected: _minutes,
                label: (m) => '$m min',
                onSelect: (m) => setState(() => _minutes = m),
              ),
            ] else ...[
              Text('Amount', style: CooText.smallBold),
              const SizedBox(height: 6),
              _Chips<int>(
                values: const [30, 60, 90, 120, 150, 180, 210],
                selected: _ml,
                label: (m) => '$m ml',
                onSelect: (m) => setState(() => _ml = m),
              ),
              const SizedBox(height: 14),
              _Chips<BottleMilk>(
                values: BottleMilk.values,
                selected: _milk,
                label: (m) =>
                    m == BottleMilk.formula ? 'Formula' : 'Breast milk',
                onSelect: (m) => setState(() => _milk = m),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Text('Started', style: CooText.smallBold),
                const SizedBox(width: 10),
                ActionChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(
                    _sameDay(_at, store.now)
                        ? formatClock(_at)
                        : '${formatShort(isoFromDateTime(_at))}, ${formatClock(_at)}',
                  ),
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_at),
                    );
                    if (t == null) return;
                    var at = DateTime(
                      store.now.year,
                      store.now.month,
                      store.now.day,
                      t.hour,
                      t.minute,
                    );
                    if (at.isAfter(store.now)) {
                      at = at.subtract(
                        const Duration(days: 1),
                      ); // a time later than now means last night
                    }
                    setState(() => _at = at);
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            CooButton(
              label: 'Save feed',
              onPressed: () {
                final f = _type == FeedType.breast
                    ? store.logFeed(
                        type: FeedType.breast,
                        startedAt: _at,
                        side: _side,
                        minutes: _minutes,
                      )
                    : store.logFeed(
                        type: FeedType.bottle,
                        startedAt: _at,
                        amountMl: _ml,
                        milk: _milk,
                      );
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Saved: ${describeFeed(f)} at ${formatClock(f.startedAt)}',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelect,
  });
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in values)
        CooChip(
          label: label(v),
          selected: v == selected,
          onTap: () => onSelect(v),
        ),
    ],
  );
}

Future<void> _showGrowthSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CooColors.white,
      builder: (_) => const _GrowthSheet(),
    );

class _GrowthSheet extends StatefulWidget {
  const _GrowthSheet();

  @override
  State<_GrowthSheet> createState() => _GrowthSheetState();
}

class _GrowthSheetState extends State<_GrowthSheet> {
  final _weight = TextEditingController();
  final _height = TextEditingController();
  IsoDate? _date;
  String? _error;

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    super.dispose();
  }

  double? _parse(String v) {
    final t = v.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    final n = double.tryParse(t);
    return n == null || n <= 0 ? double.nan : (n * 100).round() / 100;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<CooStore>();
    final today = store.today;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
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
            Text('Weight & height', style: CooText.title),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Weight (kg)',
                    controller: _weight,
                    hint: '4.9',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: LabeledField(
                    label: 'Height (cm)',
                    controller: _height,
                    hint: '57',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DateField(
              label: 'Date',
              value: _date ?? today,
              first: store.profile!.birthDate ?? addDays(today, -365),
              last: today,
              onChanged: (d) => setState(() => _date = d),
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
              label: 'Save',
              onPressed: () {
                final w = _parse(_weight.text), h = _parse(_height.text);
                if ((w?.isNaN ?? false) || (h?.isNaN ?? false)) {
                  return setState(
                    () => _error = 'Use numbers only, for example 4.9',
                  );
                }
                if (w == null && h == null) {
                  return setState(() => _error = 'Add a weight or a height');
                }
                store.addGrowth(date: _date ?? today, weightKg: w, heightCm: h);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
