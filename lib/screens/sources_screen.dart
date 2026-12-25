import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../data/sources.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/ui.dart';

/// Every official page behind Coo's health guidance, by stage.
class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final country = context.watch<CooStore>().profile?.country;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 40),
        children: [
          Text('Health sources', style: CooText.display),
          const SizedBox(height: 6),
          Text(
            'Read more about Coo’s health guidance on these official pages. '
            'Advice can differ where you live, so always follow your own doctor or midwife.',
            style: CooText.small.copyWith(color: CooColors.muted),
          ),
          for (final e in allSources(country).entries) ...[
            const SizedBox(height: 22),
            SectionTitle(stageById(e.key).label),
            for (final s in e.value) LinkRow(label: s.name, url: s.url),
          ],
        ],
      ),
    );
  }
}
