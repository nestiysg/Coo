import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dates.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/ui.dart';
import 'new_record_screen.dart';

class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final records = store.records;
    final today = store.today;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
          children: [
            Text('Vault', style: CooText.display),
            Text(
              'Every record for ${store.profile!.childName}, in one safe place.',
              style: CooText.small.copyWith(color: CooColors.muted),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CooColors.tealSoft,
                borderRadius: BorderRadius.circular(CooRadius.md),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: CooColors.teal,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: CooText.small,
                        children: [
                          TextSpan(
                            text: 'Private to this device. ',
                            style: CooText.smallBold,
                          ),
                          TextSpan(
                            text:
                                '${records.length} record${records.length == 1 ? '' : 's'} saved. Nothing is uploaded.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, c) {
                final w = (c.maxWidth - 14) / 2;
                return Wrap(
                  spacing: 14,
                  runSpacing: 20,
                  children: [
                    for (final cat in categories)
                      SizedBox(
                        width: w,
                        child: _CategoryTile(
                          meta: cat,
                          records: records,
                          today: today,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      // My Wallet's green + button with a soft green glow.
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: Puffy.greenGlow,
        ),
        child: FloatingActionButton(
          tooltip: 'Add a record',
          backgroundColor: CooColors.brand,
          foregroundColor: CooColors.onBrand,
          elevation: 0,
          highlightElevation: 0,
          shape: const CircleBorder(),
          onPressed: () => openNewRecord(context),
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.meta,
    required this.records,
    required this.today,
  });
  final CategoryMeta meta;
  final List<VaultRecord> records;
  final IsoDate today;

  @override
  Widget build(BuildContext context) {
    final inCat = records.where((r) => r.category == meta.id).toList();
    final latest = inCat.isEmpty
        ? null
        : inCat.map((r) => r.date).reduce((a, b) => a.compareTo(b) > 0 ? a : b);
    return Semantics(
      button: true,
      label: '${meta.label}, ${inCat.length} records',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(CooRadius.md),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VaultCategoryScreen(category: meta.id),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          decoration: Puffy.tile(radius: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 120,
                alignment: Alignment.center,
                decoration: Puffy.inset(radius: 14, color: meta.tint),
                child: meta.art(100),
              ),
              const SizedBox(height: 8),
              Text(meta.label, style: CooText.bodyBold),
              Text(
                inCat.isEmpty
                    ? meta.hint
                    : '${inCat.length} record${inCat.length == 1 ? '' : 's'} · ${formatShort(latest!, today)}',
                style: CooText.small.copyWith(color: CooColors.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VaultCategoryScreen extends StatelessWidget {
  const VaultCategoryScreen({super.key, required this.category});
  final RecordCategory category;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final meta = categoryMeta(category);
    final birth = store.profile?.birthDate;
    final list = store.records.where((r) => r.category == category).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: CooColors.white,
        surfaceTintColor: Colors.transparent,
        title: Text(meta.label, style: CooText.heading),
        actions: [
          IconButton(
            tooltip: 'Add to ${meta.label}',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => openNewRecord(context, category: category),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          if (category == RecordCategory.growth) ...[
            GrowthChart(records: list),
            const SizedBox(height: 12),
          ],
          if (list.isEmpty)
            EmptyState(
              art: meta.art(110),
              title: 'No ${meta.label.toLowerCase()} yet',
              body:
                  '${meta.hint}. Add the first one and it will be here whenever you need it.',
            )
          else ...[
            for (final r in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CooCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: CooText.bodyBold),
                            Text(
                              '${formatLong(r.date)}'
                              '${birth != null && r.date.compareTo(birth) >= 0 ? ' · age ${formatAge(birth, r.date)}' : ''}',
                              style: CooText.small.copyWith(
                                color: CooColors.muted,
                              ),
                            ),
                            if (_measurements(r) case final m?) ...[
                              const SizedBox(height: 6),
                              Text(m, style: CooText.smallBold),
                            ],
                            if (r.notes != null) ...[
                              const SizedBox(height: 6),
                              Text(r.notes!, style: CooText.small),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete ${r.title}',
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: CooColors.muted,
                          size: 20,
                        ),
                        onPressed: () async {
                          final yes = await confirmDialog(
                            context,
                            title: 'Delete this record?',
                            body: 'This can’t be undone.',
                            yes: 'Delete',
                          );
                          if (yes) store.deleteRecord(r.id);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            CooButton(
              label: 'Add another',
              kind: ButtonKind.secondary,
              onPressed: () => openNewRecord(context, category: category),
            ),
          ],
        ],
      ),
    );
  }
}

String? _measurements(VaultRecord r) {
  String n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
  final parts = [
    if (r.weightKg != null) '${n(r.weightKg!)} kg',
    if (r.heightCm != null) '${n(r.heightCm!)} cm tall',
    if (r.headCm != null) 'head ${n(r.headCm!)} cm',
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// A simple weight-over-time line. Percentile bands come in a later version.
class GrowthChart extends StatelessWidget {
  const GrowthChart({super.key, required this.records});
  final List<VaultRecord> records;

  @override
  Widget build(BuildContext context) {
    final points = records.where((r) => r.weightKg != null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return CooCard(
      child: points.length < 2
          ? Text(
              'Add two or more weight measurements to see a growth line.',
              style: CooText.small.copyWith(color: CooColors.muted),
              textAlign: TextAlign.center,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Latest weight',
                  style: CooText.small.copyWith(color: CooColors.muted),
                ),
                Text('${points.last.weightKg} kg', style: CooText.title),
                const SizedBox(height: 8),
                Semantics(
                  label: 'Weight chart, ${points.length} measurements',
                  child: SizedBox(
                    height: 120,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _LinePainter([
                        for (final p in points)
                          (x: toDayNumber(p.date).toDouble(), y: p.weightKg!),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.points);
  final List<({double x, double y})> points;
  final CooPalette palette = CooTheme.palette;

  @override
  void paint(Canvas canvas, Size size) {
    final xs = points.map((p) => p.x);
    final ys = points.map((p) => p.y);
    final x0 = xs.reduce((a, b) => a < b ? a : b),
        x1 = xs.reduce((a, b) => a > b ? a : b);
    final y0 = ys.reduce((a, b) => a < b ? a : b),
        y1 = ys.reduce((a, b) => a > b ? a : b);
    Offset at(({double x, double y}) p) => Offset(
      10 + (p.x - x0) / ((x1 - x0) == 0 ? 1 : (x1 - x0)) * (size.width - 20),
      size.height -
          10 -
          (p.y - y0) / ((y1 - y0) < 0.1 ? 0.1 : (y1 - y0)) * (size.height - 20),
    );
    final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final p in points.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = CooColors.brand
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    for (final p in points) {
      canvas.drawCircle(at(p), 4, Paint()..color = CooColors.white);
      canvas.drawCircle(
        at(p),
        4,
        Paint()
          ..color = CooColors.brand
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.points != points || !identical(old.palette, palette);
}
