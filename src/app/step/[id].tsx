import { router, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { STAGE_TINT, StageScene, categoryMeta } from '@/components/art';
import { Coo } from '@/components/characters';
import { Icon } from '@/components/icons';
import {
  Button,
  CheckRow,
  Divider,
  EmptyState,
  Field,
  IconButton,
  StatusBadge,
  Text,
  dateError,
} from '@/components/ui';
import { colors, fonts, radius } from '@/constants/theme';
import { formatLong, formatShort, relativeDays, todayISO } from '@/lib/dates';
import { stageById, stepById } from '@/lib/journey/content';
import { resolveStep } from '@/lib/journey/engine';
import { useCoo } from '@/lib/store';

const PRIORITY_LABEL = { must: 'Must-do', recommended: 'Recommended', optional: 'Optional' } as const;

export default function StepScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const step = stepById(id);
  const profile = useCoo((s) => s.profile)!;
  const progressMap = useCoo((s) => s.progress);
  const toggleTask = useCoo((s) => s.toggleTask);
  const setStepDone = useCoo((s) => s.setStepDone);
  const scheduleStep = useCoo((s) => s.scheduleStep);
  const records = useCoo((s) => s.records);
  const today = todayISO();

  const [dateInput, setDateInput] = useState(progressMap[id]?.scheduledFor ?? '');
  const [editingDate, setEditingDate] = useState(false);

  if (!step) {
    return (
      <SafeAreaView style={styles.screen}>
        <View style={{ padding: 20 }}>
          <IconButton name="back" label="Back" onPress={() => router.back()} />
        </View>
        <EmptyState art={<Coo size={100} />} title="Step not found" body="This step may have been moved." />
      </SafeAreaView>
    );
  }

  const resolved = resolveStep(step, profile, progressMap, today);
  const { progress, start, end, status } = resolved;
  const allTaskIds = step.tasks.map((t) => t.id);
  const linkedRecords = records.filter((r) => r.stepId === step.id);
  const scheduleError = dateError(dateInput);

  const saveDate = () => {
    if (scheduleError) return;
    scheduleStep(step.id, dateInput.trim() || undefined);
    setEditingDate(false);
  };

  return (
    <View style={styles.screen}>
      <ScrollView contentContainerStyle={{ paddingBottom: 130 }}>
        <View style={[styles.hero, { backgroundColor: STAGE_TINT[step.stage] }]}>
          <SafeAreaView edges={['top']} style={styles.heroBar}>
            <IconButton name="back" label="Back" onPress={() => (router.canGoBack() ? router.back() : router.replace('/'))} />
          </SafeAreaView>
          <StageScene stage={step.stage} size={150} />
        </View>

        <View style={styles.pad}>
          <StatusBadge resolved={resolved} today={today} />
          <Text variant="title" style={{ marginTop: 12 }}>{step.title}</Text>
          <Text variant="small" color={colors.muted} style={{ marginTop: 4 }}>
            {stageById(step.stage).label} · {PRIORITY_LABEL[step.priority]}
            {start && end ? ` · ${formatShort(start, today)} to ${formatShort(end, today)}` : ''}
            {resolved.estimated ? ' (estimated)' : ''}
          </Text>

          <Divider />

          <View style={styles.guideRow}>
            <View style={styles.avatar}>
              <Coo size={44} />
            </View>
            <View style={{ flex: 1 }}>
              <Text variant="bodyBold" style={{ fontFamily: fonts.bold }}>Guided by Coo</Text>
              <Text variant="small" color={colors.muted}>
                General guidance, not medical advice. Always follow your own doctor or midwife.
              </Text>
            </View>
          </View>

          <Text variant="body" style={{ marginTop: 18 }}>{step.why}</Text>

          {step.localNote && (
            <View style={styles.localNote}>
              <Icon name="info" size={18} color={colors.teal} strokeWidth={2} />
              <Text variant="small" style={{ flex: 1 }}>{step.localNote}</Text>
            </View>
          )}

          <Divider />

          <Text variant="heading">Your checklist</Text>
          <View style={{ marginTop: 6 }}>
            {step.tasks.map((t) => (
              <CheckRow
                key={t.id}
                label={t.label}
                checked={!!progress.tasks[t.id]}
                onPress={() => toggleTask(step.id, t.id, allTaskIds)}
              />
            ))}
          </View>

          <Divider />

          <Text variant="heading">Appointment or plan date</Text>
          {progress.scheduledFor && !editingDate ? (
            <View style={styles.dateRow}>
              <Icon name="calendar" size={20} color={colors.brand} />
              <View style={{ flex: 1 }}>
                <Text variant="bodyBold">{formatLong(progress.scheduledFor)}</Text>
                <Text variant="small" color={colors.muted}>{relativeDays(progress.scheduledFor, today)}</Text>
              </View>
              <Button label="Change" kind="ghost" onPress={() => setEditingDate(true)} style={{ height: 40 }} />
            </View>
          ) : (
            <View style={{ gap: 10, marginTop: 10 }}>
              <Field
                label="Date"
                value={dateInput}
                onChangeText={setDateInput}
                placeholder="YYYY-MM-DD"
                keyboardType="numbers-and-punctuation"
                error={dateInput.length >= 10 ? scheduleError : undefined}
                hint="It will appear in your Calendar."
              />
              <Button label="Save date" kind="secondary" onPress={saveDate} disabled={!!scheduleError} />
            </View>
          )}

          {step.record && (
            <>
              <Divider />
              <Text variant="heading">In your Vault</Text>
              {linkedRecords.length === 0 ? (
                <Text variant="small" color={colors.muted} style={{ marginTop: 4 }}>
                  Save results, letters and notes here so you always have them.
                </Text>
              ) : (
                linkedRecords.map((r) => (
                  <View key={r.id} style={styles.recordRow}>
                    <Text variant="bodyBold">{r.title}</Text>
                    <Text variant="small" color={colors.muted}>{formatLong(r.date)}</Text>
                  </View>
                ))
              )}
              <Button
                label={`Add to ${categoryMeta(step.record).label}`}
                kind="secondary"
                style={{ marginTop: 12 }}
                onPress={() =>
                  router.push({
                    pathname: '/record/new',
                    params: { category: step.record, stepId: step.id, title: step.title },
                  })
                }
              />
            </>
          )}
        </View>
      </ScrollView>

      <SafeAreaView edges={['bottom']} style={styles.bottomBar}>
        <View style={{ flex: 1 }}>
          <Text variant="bodyBold" style={{ fontFamily: fonts.bold, textDecorationLine: 'underline' }}>
            {status === 'done'
              ? 'Completed'
              : end
                ? `Do by ${formatShort(end, today)}`
                : 'Any time'}
          </Text>
          <Text variant="small" color={colors.muted}>
            {resolved.tasksDone} of {step.tasks.length} tasks done
          </Text>
        </View>
        <Button
          label={status === 'done' ? 'Mark not done' : 'Mark as done'}
          kind={status === 'done' ? 'secondary' : 'primary'}
          onPress={() => setStepDone(step.id, status !== 'done')}
        />
      </SafeAreaView>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.white },
  hero: { height: 290, alignItems: 'center', justifyContent: 'flex-end', paddingBottom: 14 },
  heroBar: { position: 'absolute', top: 0, left: 20, right: 20, paddingTop: 8 },
  pad: { paddingHorizontal: 24, paddingTop: 20 },
  guideRow: { flexDirection: 'row', alignItems: 'center', gap: 14 },
  avatar: {
    width: 52,
    height: 52,
    borderRadius: 26,
    backgroundColor: colors.peachSoft,
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
  localNote: {
    flexDirection: 'row',
    gap: 10,
    backgroundColor: colors.tealSoft,
    borderRadius: radius.md,
    padding: 12,
    marginTop: 14,
  },
  dateRow: { flexDirection: 'row', alignItems: 'center', gap: 12, marginTop: 10 },
  recordRow: { paddingVertical: 8, borderBottomWidth: 1, borderBottomColor: colors.line },
  bottomBar: {
    position: 'absolute',
    left: 0,
    right: 0,
    bottom: 0,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    paddingHorizontal: 24,
    paddingTop: 14,
    paddingBottom: 14,
    borderTopWidth: 1,
    borderTopColor: colors.line,
    backgroundColor: colors.white,
  },
});
