import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../data/dates.dart';
import '../data/engine.dart';
import '../data/models.dart';
import '../data/sources.dart';
import '../data/store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/links.dart';
import '../widgets/nestiy.dart';
import '../widgets/own_step_sheet.dart';
import '../widgets/ui.dart';
import 'new_record_screen.dart';

const _priorityLabel = {
  Priority.must: 'Must-do',
  Priority.recommended: 'Recommended',
  Priority.optional: 'Optional',
};

class StepScreen extends StatelessWidget {
  const StepScreen({super.key, required this.stepId});
  final String stepId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final step = store.profile == null
        ? null
        : findStep(stepId, store.profile!, store.customSteps);
    if (step == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: CooColors.white),
        body: const EmptyState(
          art: NestiyImage(NestiyPose.oops, size: 110),
          title: 'Step not found',
          body: 'This step may have been moved.',
        ),
      );
    }

    final today = store.today;
    final own = step.custom
        ? store.customSteps.where((c) => c.id == step.id).firstOrNull
        : null;
    final r = resolveStep(step, store.profile!, store.progress, today);
    final allTaskIds = step.tasks.map((t) => t.id).toList();
    final linked = store.records.where((x) => x.stepId == step.id).toList();
    final isDone = r.status == StepStatus.done;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: 300,
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
              decoration: BoxDecoration(
                color: stageTint[step.stage],
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
                boxShadow: Puffy.shadows(),
              ),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: StageScene(stage: step.stage, size: 180),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: RoundIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
            sliver: SliverList.list(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: StatusBadge(resolved: r, today: today),
                ),
                const SizedBox(height: 12),
                Text(step.title, style: CooText.title),
                const SizedBox(height: 4),
                Text(
                  '${stageById(step.stage).label} · ${_priorityLabel[step.priority]}'
                  '${r.start != null && r.end != null ? ' · ${formatShort(r.start!, today)} to ${formatShort(r.end!, today)}' : ''}'
                  '${r.estimated ? ' (estimated)' : ''}',
                  style: CooText.small.copyWith(color: CooColors.muted),
                ),
                const Divider(height: 36),
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: Puffy.inset(
                        radius: 26,
                        color: CooColors.peachSoft,
                      ),
                      child: const NestiyImage(NestiyPose.talking, size: 46),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Guided by Nestiy',
                            style: CooText.bodyBold.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'General guidance, not medical advice. Always follow your own doctor or midwife.',
                            style: CooText.small.copyWith(
                              color: CooColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (own != null) ...[
                  if (own.notes != null) Text(own.notes!, style: CooText.body),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => showOwnStepSheet(
                        context,
                        stage: own.stage,
                        existing: own,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit or delete this step'),
                    ),
                  ),
                ] else
                  Text(step.why, style: CooText.body),
                if (step.localNote != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: CooColors.tealSoft,
                      borderRadius: BorderRadius.circular(CooRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: CooColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(step.localNote!, style: CooText.small),
                        ),
                      ],
                    ),
                  ),
                ],
                if (sourceOf(step) case final source?) ...[
                  const SizedBox(height: 8),
                  LinkRow(
                    icon: Icons.menu_book_rounded,
                    label: 'Source: ${source.name}',
                    url: source.url,
                  ),
                ],
                const Divider(height: 36),
                const SectionTitle('Your checklist'),
                const SizedBox(height: 6),
                for (final t in step.tasks)
                  CheckRow(
                    label: t.label,
                    checked: r.progress.isTaskDone(t.id),
                    onTap: () => store.toggleTask(step.id, t.id, allTaskIds),
                  ),
                for (final t in r.progress.customTasks)
                  Row(
                    children: [
                      Expanded(
                        child: CheckRow(
                          label: t.label,
                          sub: 'Your task',
                          checked: r.progress.isTaskDone(t.id),
                          onTap: () =>
                              store.toggleTask(step.id, t.id, allTaskIds),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove “${t.label}”',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: CooColors.muted,
                        ),
                        onPressed: () => store.removeCustomTask(step.id, t.id),
                      ),
                    ],
                  ),
                _AddTaskField(
                  onAdd: (label) => store.addCustomTask(step.id, label),
                ),
                const Divider(height: 36),
                const SectionTitle('Appointment or plan date'),
                const SizedBox(height: 10),
                DateField(
                  label: 'Date',
                  value: r.progress.scheduledFor,
                  first: addDays(today, -365),
                  last: addDays(today, 730),
                  initial: r.start != null && r.start!.compareTo(today) > 0
                      ? r.start
                      : today,
                  helper: r.progress.scheduledFor != null
                      ? '${relativeDays(r.progress.scheduledFor!, today)[0].toUpperCase()}${relativeDays(r.progress.scheduledFor!, today).substring(1)} · shown in your Calendar'
                      : 'It will appear in your Calendar.',
                  onChanged: (d) => store.scheduleStep(step.id, d),
                ),
                if (r.progress.scheduledFor != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => store.scheduleStep(step.id, null),
                      child: const Text('Clear date'),
                    ),
                  ),
                if (step.record != null) ...[
                  const Divider(height: 36),
                  const SectionTitle('In your Vault'),
                  const SizedBox(height: 4),
                  if (linked.isEmpty)
                    Text(
                      'Save results, letters and notes here so you always have them.',
                      style: CooText.small.copyWith(color: CooColors.muted),
                    )
                  else
                    for (final rec in linked)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: CooColors.line),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rec.title, style: CooText.bodyBold),
                            Text(
                              formatLong(rec.date),
                              style: CooText.small.copyWith(
                                color: CooColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  const SizedBox(height: 12),
                  CooButton(
                    label: 'Add to ${categoryMeta(step.record!).label}',
                    kind: ButtonKind.secondary,
                    onPressed: () => openNewRecord(
                      context,
                      category: step.record!,
                      stepId: step.id,
                      title: step.title,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: CooColors.white,
          border: Border(top: BorderSide(color: CooColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDone
                            ? 'Completed'
                            : (r.end != null
                                  ? 'Do by ${formatShort(r.end!, today)}'
                                  : 'Any time'),
                        style: CooText.bodyBold.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      Text(
                        r.taskTotal == 0
                            ? 'Your own step'
                            : '${r.tasksDone} of ${r.taskTotal} tasks done',
                        style: CooText.small.copyWith(color: CooColors.muted),
                      ),
                    ],
                  ),
                ),
                CooButton(
                  label: isDone ? 'Mark not done' : 'Mark as done',
                  kind: isDone ? ButtonKind.secondary : ButtonKind.primary,
                  expand: false,
                  onPressed: () => store.setStepDone(step.id, !isDone),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Add a task": the family's own item for this step's checklist.
class _AddTaskField extends StatefulWidget {
  const _AddTaskField({required this.onAdd});
  final ValueChanged<String> onAdd;

  @override
  State<_AddTaskField> createState() => _AddTaskFieldState();
}

class _AddTaskFieldState extends State<_AddTaskField> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _add() {
    if (_c.text.trim().isEmpty) return;
    widget.onAdd(_c.text);
    _c.clear();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: TextField(
      controller: _c,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _add(),
      style: CooText.body,
      decoration: InputDecoration(
        hintText: 'Add your own task',
        prefixIcon: const Icon(Icons.add_rounded),
        suffixIcon: IconButton(
          tooltip: 'Add task',
          icon: const Icon(Icons.check_rounded),
          onPressed: _add,
        ),
      ),
    ),
  );
}
