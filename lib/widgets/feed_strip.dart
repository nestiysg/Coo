import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dates.dart';
import '../data/feeding.dart';
import '../data/store.dart';
import '../theme.dart';
import 'baby_icon.dart';
import 'live_clock.dart';

/// A one-line "Next feed in 25 min" shortcut to the Baby tab, shown on the Journey.
class NextFeedStrip extends StatefulWidget {
  const NextFeedStrip({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  State<NextFeedStrip> createState() => _NextFeedStripState();
}

class _NextFeedStripState extends State<NextFeedStrip> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    if (!cooLiveClock) return;
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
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
    final now = store.now;
    String title;
    String sub;
    var late = false;
    final active = store.activeFeed;
    if (active != null) {
      title = 'Feeding now · ${sideLabel(active.side)}';
      sub = 'Started ${formatClock(active.startedAt)} · tap to stop and save';
    } else if (store.feeds.isEmpty) {
      title = 'Log ${p.childName}’s feeds';
      sub = 'One tap, with a reminder before the next one';
    } else {
      final ageDays = daysBetween(p.birthDate!, store.today);
      final due = nextFeedDue(
        store.feeds,
        intervalFor(store.feedSettings, ageDays, store.feeds),
      )!;
      final m = due.difference(now).inMinutes;
      late = m <= -5;
      title = m > 0
          ? 'Next feed in ${formatMinutes(m)}'
          : late
          ? 'Feed ${formatMinutes(-m)} late'
          : 'Feed due now';
      final side = nextSide(store.feeds);
      sub =
          'Due ${formatClock(due)}${side == null ? '' : ' · offer the ${sideLabel(side).toLowerCase()} side'}';
    }
    return DecoratedBox(
      decoration: Puffy.tile(
        radius: CooRadius.md,
        tint: late ? CooColors.peachSoft : CooColors.sunSoft,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(CooRadius.md),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                SwaddledBabyIcon(
                  color: late ? CooColors.warning : CooColors.brand,
                  filled: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: CooText.bodyBold.copyWith(
                          fontWeight: FontWeight.w700,
                          color: late ? CooColors.warning : CooColors.ink,
                        ),
                      ),
                      Text(
                        sub,
                        style: CooText.small.copyWith(color: CooColors.muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
