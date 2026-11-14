import { router } from 'expo-router';
import { useState } from 'react';
import { Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { STAGE_TINT, StageScene } from '@/components/art';
import { Coo, StagePip } from '@/components/characters';
import { Icon } from '@/components/icons';
import { CheckCircle, EmptyState, SectionTitle, StatusBadge, Text } from '@/components/ui';
import { colors, fonts, radius, shadow } from '@/constants/theme';
import { formatAge, formatShort, todayISO, type ISODate } from '@/lib/dates';
import { STAGES, stageById } from '@/lib/journey/content';
import {
  catchUp,
  currentStage,
  pregnancyWeek,
  stageCompletion,
  stageSteps,
  thisWeek,
  upcoming,
} from '@/lib/journey/engine';
import type { FamilyProfile, ResolvedStep, StageId } from '@/lib/journey/types';
import { useCoo } from '@/lib/store';

function journeySubtitle(profile: FamilyProfile, today: ISODate): string {
  const stage = currentStage(profile, today);
  if (stage === 'planning') return 'Planning · getting ready';
  if (stage === 'pregnancy') {
    const w = pregnancyWeek(profile, today);
    return `Pregnancy · Week ${w?.weeks ?? '?'} · Due ${formatShort(profile.dueDate!, today)}`;
  }
  return `${stageById(stage).label} · ${formatAge(profile.birthDate!, today)} old`;
}

export default function JourneyScreen() {
  const profile = useCoo((s) => s.profile)!;
  const progress = useCoo((s) => s.progress);
  const today = todayISO();
  const nowStage = currentStage(profile, today);
  // Remember which stage tab the parent picked, but snap back to the current stage
  // when life moves on (e.g. the baby is born).
  const [picked, setPicked] = useState<{ stage: StageId; when: StageId }>({ stage: nowStage, when: nowStage });
  const selected = picked.when === nowStage ? picked.stage : nowStage;
  const setSelected = (stage: StageId) => setPicked({ stage, when: nowStage });
  const [showCatchUp, setShowCatchUp] = useState(false);

  // The React Compiler memoises these automatically.
  const week = thisWeek(profile, progress, today);
  const soon = upcoming(profile, progress, today, 120)
    .filter((r) => r.status === 'upcoming' && !week.some((w) => w.step.id === r.step.id))
    .slice(0, 3);
  const earlier = catchUp(profile, progress, today);
  const stageList = stageSteps(selected, profile, progress, today);

  const name = profile.childName;
  const babyOverdue =
    nowStage === 'pregnancy' && profile.dueDate !== undefined && profile.dueDate < today;

  return (
    <SafeAreaView edges={['top']} style={styles.screen}>
      <ScrollView contentContainerStyle={{ paddingBottom: 32 }} stickyHeaderIndices={[1]}>
        <View style={styles.searchPill}>
          <Icon name="journey" size={22} color={colors.brand} strokeWidth={2.2} />
          <View style={{ flex: 1 }}>
            <Text variant="smallBold" style={{ fontSize: 14 }}>{name}’s journey</Text>
            <Text variant="caption" color={colors.muted} style={{ fontSize: 12 }}>
              {journeySubtitle(profile, today)}
            </Text>
          </View>
        </View>

        {/* Stage bar, like Airbnb's category row */}
        <View style={styles.stageBarWrap}>
          <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={styles.stageBar}>
            {STAGES.map((s) => {
              const on = s.id === selected;
              return (
                <Pressable
                  key={s.id}
                  accessibilityRole="tab"
                  accessibilityState={{ selected: on }}
                  onPress={() => setSelected(s.id)}
                  style={[styles.stageTab, on && styles.stageTabOn]}>
                  <View style={{ opacity: on ? 1 : 0.6 }}>
                    <StagePip stage={s.id} size={30} />
                  </View>
                  <Text variant="caption" color={on ? colors.ink : colors.muted} style={{ fontSize: 12 }}>
                    {s.label}
                  </Text>
                  {s.id === nowStage && <View style={styles.nowDot} />}
                </Pressable>
              );
            })}
          </ScrollView>
        </View>

        <View style={styles.pad}>
          {babyOverdue && (
            <Pressable onPress={() => router.navigate('/family')} style={styles.notice}>
              <Text variant="smallBold">Has {name} arrived? 🎉</Text>
              <Text variant="small" color={colors.muted}>
                Add the birth date in Family to unlock the newborn steps.
              </Text>
            </Pressable>
          )}

          {selected === nowStage ? (
            <>
              <SectionTitle title="This week’s steps" />
              {week.length === 0 ? (
                <EmptyState
                  art={<Coo size={110} wave />}
                  title="You’re all caught up"
                  body="Nothing needs doing this week. I’ll let you know when the next step opens."
                />
              ) : (
                <>
                  <HeroCard resolved={week[0]} today={today} />
                  {week.length > 1 && (
                    <View style={styles.grid}>
                      {week.slice(1).map((r) => (
                        <MiniCard key={r.step.id} resolved={r} today={today} />
                      ))}
                    </View>
                  )}
                </>
              )}

              {earlier.length > 0 && (
                <View style={styles.catchUp}>
                  <Pressable
                    accessibilityRole="button"
                    accessibilityState={{ expanded: showCatchUp }}
                    onPress={() => setShowCatchUp(!showCatchUp)}
                    style={{ flexDirection: 'row', alignItems: 'center', gap: 12 }}>
                    <View style={{ flex: 1 }}>
                      <Text variant="bodyBold">Catch up: {earlier.length} earlier steps</Text>
                      <Text variant="small" color={colors.muted}>
                        These were before you joined Coo. Tick off what you’ve already done.
                      </Text>
                    </View>
                    <View style={{ transform: [{ rotate: showCatchUp ? '90deg' : '0deg' }] }}>
                      <Icon name="chevron" size={18} color={colors.ink} strokeWidth={2.4} />
                    </View>
                  </Pressable>
                  {showCatchUp && (
                    <View style={{ marginTop: 6 }}>
                      {earlier.map((r) => (
                        <StepRow key={r.step.id} resolved={r} today={today} />
                      ))}
                    </View>
                  )}
                </View>
              )}

              {soon.length > 0 && (
                <View style={{ marginTop: 28, gap: 6 }}>
                  <SectionTitle title="Coming up" />
                  {soon.map((r) => (
                    <StepRow key={r.step.id} resolved={r} today={today} />
                  ))}
                </View>
              )}
            </>
          ) : (
            <StageOverview stage={selected} list={stageList} today={today} />
          )}
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

function openStep(id: string) {
  router.push({ pathname: '/step/[id]', params: { id } });
}

function HeroCard({ resolved, today }: { resolved: ResolvedStep; today: ISODate }) {
  const { step, tasksDone } = resolved;
  return (
    <Pressable accessibilityRole="button" onPress={() => openStep(step.id)} style={{ marginTop: 12 }}>
      <View style={[styles.hero, { backgroundColor: STAGE_TINT[step.stage] }]}>
        <View style={styles.badgeSlot}>
          <StatusBadge resolved={resolved} today={today} />
        </View>
        <StageScene stage={step.stage} size={130} />
      </View>
      <View style={styles.metaRow}>
        <Text variant="bodyBold" style={{ fontFamily: fonts.bold, flex: 1 }}>{step.title}</Text>
        {step.priority === 'must' && <Text variant="smallBold">★ Must-do</Text>}
      </View>
      <Text variant="small" color={colors.muted}>{step.summary}</Text>
      <Text variant="small" style={{ marginTop: 2 }}>
        <Text variant="smallBold">{tasksDone} of {step.tasks.length}</Text>
        <Text variant="small" color={colors.muted}> tasks done</Text>
      </Text>
    </Pressable>
  );
}

function MiniCard({ resolved, today }: { resolved: ResolvedStep; today: ISODate }) {
  const { step } = resolved;
  return (
    <Pressable accessibilityRole="button" onPress={() => openStep(step.id)} style={styles.mini}>
      <View style={[styles.miniArt, { backgroundColor: STAGE_TINT[step.stage] }]}>
        <StageScene stage={step.stage} size={64} />
        <View style={{ position: 'absolute', top: 8, left: 8, right: 8 }}>
          <StatusBadge resolved={resolved} today={today} />
        </View>
      </View>
      <Text variant="smallBold" style={{ marginTop: 8 }} numberOfLines={2}>{step.title}</Text>
      <Text variant="caption" color={colors.muted} style={{ fontSize: 12 }} numberOfLines={1}>
        {resolved.tasksDone} of {step.tasks.length} tasks done
      </Text>
    </Pressable>
  );
}

function StepRow({ resolved, today }: { resolved: ResolvedStep; today: ISODate }) {
  const { step, status, start, end } = resolved;
  const when =
    status === 'done'
      ? `Done${resolved.progress.doneAt ? ` · ${formatShort(resolved.progress.doneAt, today)}` : ''}`
      : status === 'past' || status === 'unavailable'
        ? 'Not needed now'
        : status === 'catchup'
          ? 'Before you joined · tap to tick off'
        : start && end
          ? `${formatShort(start, today)} – ${formatShort(end, today)}${resolved.estimated ? ' (est.)' : ''}`
          : '';
  return (
    <Pressable accessibilityRole="button" onPress={() => openStep(step.id)} style={styles.row}>
      <CheckCircle checked={status === 'done'} tone={status === 'overdue' ? 'brand' : status === 'due' ? 'sun' : 'teal'} />
      <View style={{ flex: 1 }}>
        <Text variant="bodyBold" style={status === 'done' ? { color: colors.muted } : undefined}>
          {step.title}
        </Text>
        <Text
          variant="small"
          color={status === 'overdue' ? colors.brandDark : colors.muted}>
          {status === 'overdue' ? `Overdue · ${when}` : when}
        </Text>
      </View>
      <Icon name="chevron" size={16} color="#999" strokeWidth={2.4} />
    </Pressable>
  );
}

function StageOverview({ stage, list, today }: { stage: StageId; list: ResolvedStep[]; today: ISODate }) {
  const progress = useCoo((s) => s.progress);
  const { done, total } = stageCompletion(stage, progress);
  const info = stageById(stage);
  return (
    <View>
      <View style={[styles.hero, { backgroundColor: STAGE_TINT[stage], height: 170 }]}>
        <StageScene stage={stage} size={110} />
      </View>
      <Text variant="title" style={{ marginTop: 14 }}>{info.label}</Text>
      <Text variant="small" color={colors.muted}>{info.tagline}</Text>
      <View style={styles.progressRow}>
        <View style={styles.track}>
          <View style={[styles.fill, { width: `${total ? (done / total) * 100 : 0}%` }]} />
        </View>
        <Text variant="smallBold">{done}/{total}</Text>
      </View>
      <View style={{ marginTop: 8 }}>
        {list.map((r) => (
          <StepRow key={r.step.id} resolved={r} today={today} />
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.white },
  pad: { paddingHorizontal: 24, paddingTop: 18 },
  searchPill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    marginHorizontal: 24,
    marginTop: 8,
    height: 60,
    borderRadius: radius.pill,
    paddingHorizontal: 20,
    backgroundColor: colors.white,
    borderWidth: 1,
    borderColor: '#EEEEEE',
    ...shadow.card,
  },
  stageBarWrap: { backgroundColor: colors.white, borderBottomWidth: 1, borderBottomColor: colors.line },
  stageBar: { paddingHorizontal: 20, paddingTop: 16, gap: 22 },
  stageTab: {
    alignItems: 'center',
    gap: 6,
    paddingBottom: 10,
    borderBottomWidth: 2,
    borderBottomColor: 'transparent',
  },
  stageTabOn: { borderBottomColor: colors.ink },
  nowDot: {
    position: 'absolute',
    top: 0,
    right: -4,
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: colors.brand,
  },
  catchUp: {
    marginTop: 24,
    borderWidth: 1,
    borderColor: colors.line,
    borderRadius: radius.md,
    padding: 16,
  },
  notice: {
    backgroundColor: colors.sunSoft,
    borderRadius: radius.md,
    padding: 14,
    marginBottom: 18,
  },
  hero: {
    height: 230,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'flex-end',
    paddingBottom: 12,
    overflow: 'hidden',
  },
  badgeSlot: { position: 'absolute', top: 12, left: 12 },
  metaRow: { flexDirection: 'row', alignItems: 'center', gap: 8, marginTop: 10 },
  grid: { flexDirection: 'row', flexWrap: 'wrap', gap: 14, marginTop: 20 },
  mini: { width: '47%' },
  miniArt: {
    height: 130,
    borderRadius: radius.md,
    alignItems: 'center',
    justifyContent: 'flex-end',
    paddingBottom: 6,
  },
  row: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingVertical: 10 },
  progressRow: { flexDirection: 'row', alignItems: 'center', gap: 10, marginTop: 12 },
  track: { flex: 1, height: 8, borderRadius: 4, backgroundColor: colors.soft, overflow: 'hidden' },
  fill: { height: '100%', backgroundColor: colors.teal, borderRadius: 4 },
});
