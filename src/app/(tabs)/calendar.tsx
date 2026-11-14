import { router } from 'expo-router';
import { useMemo } from 'react';
import { Pressable, SectionList, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { Coo } from '@/components/characters';
import { EmptyState, Text } from '@/components/ui';
import { colors, fonts, radius } from '@/constants/theme';
import { formatShort, monthLabel, relativeDays, todayISO } from '@/lib/dates';
import { upcoming } from '@/lib/journey/engine';
import type { ResolvedStep } from '@/lib/journey/types';
import { useCoo } from '@/lib/store';

export default function CalendarScreen() {
  const profile = useCoo((s) => s.profile)!;
  const progress = useCoo((s) => s.progress);
  const today = todayISO();

  const sections = useMemo(() => {
    const items = upcoming(profile, progress, today, 365);
    const groups = new Map<string, ResolvedStep[]>();
    for (const r of items) {
      // Overdue and open steps are grouped under "Now"; others under the month they open.
      const key =
        r.status === 'overdue' || r.status === 'due'
          ? 'Now'
          : monthLabel(r.progress.scheduledFor ?? r.start!);
      groups.set(key, [...(groups.get(key) ?? []), r]);
    }
    // "Now" is ordered by deadline, overdue first; months stay in opening order.
    const now = groups.get('Now');
    if (now) now.sort((a, b) => (a.end! < b.end! ? -1 : a.end! > b.end! ? 1 : 0));
    return [...groups.entries()].map(([title, data]) => ({ title, data }));
  }, [profile, progress, today]);

  return (
    <SafeAreaView edges={['top']} style={styles.screen}>
      <SectionList
        sections={sections}
        keyExtractor={(r) => r.step.id}
        contentContainerStyle={{ paddingHorizontal: 24, paddingBottom: 32 }}
        stickySectionHeadersEnabled={false}
        ListHeaderComponent={
          <View style={{ paddingTop: 24, paddingBottom: 4 }}>
            <Text variant="display">Calendar</Text>
            <Text variant="small" color={colors.muted}>The next 12 months for {profile.childName}</Text>
          </View>
        }
        ListEmptyComponent={
          <EmptyState art={<Coo size={110} />} title="Nothing scheduled" body="New steps will appear here as they come up." />
        }
        renderSectionHeader={({ section }) => (
          <Text variant="heading" style={{ marginTop: 22, marginBottom: 6 }}>{section.title}</Text>
        )}
        renderItem={({ item }) => <CalendarRow r={item} today={today} />}
      />
    </SafeAreaView>
  );
}

function CalendarRow({ r, today }: { r: ResolvedStep; today: string }) {
  const scheduled = r.progress.scheduledFor;
  const date = scheduled ?? (r.status === 'upcoming' ? r.start! : r.end!);
  const [, , d] = date.split('-').map(Number);
  const tone =
    r.status === 'overdue' ? colors.brandDark : scheduled ? colors.brand : r.status === 'due' ? colors.ink : colors.muted;
  const line = scheduled
    ? `Appointment ${relativeDays(scheduled, today)}`
    : r.status === 'overdue'
      ? `Overdue since ${formatShort(r.end!, today)}`
      : r.status === 'due'
        ? `Do by ${formatShort(r.end!, today)}`
        : `Opens ${formatShort(r.start!, today)}${r.estimated ? ' (estimated)' : ''}`;

  return (
    <Pressable
      accessibilityRole="button"
      onPress={() => router.push({ pathname: '/step/[id]', params: { id: r.step.id } })}
      style={styles.row}>
      <View style={[styles.dateBox, scheduled ? { backgroundColor: colors.brand } : null]}>
        <Text variant="caption" color={scheduled ? colors.white : colors.muted}>
          {formatShort(date, today).split(' ')[1]}
        </Text>
        <Text variant="heading" color={scheduled ? colors.white : colors.ink} style={{ fontFamily: fonts.extrabold }}>
          {d}
        </Text>
      </View>
      <View style={{ flex: 1 }}>
        <Text variant="bodyBold">{r.step.title}</Text>
        <Text variant="small" color={tone}>{line}</Text>
      </View>
      {r.step.priority === 'must' && <Text variant="caption" color={colors.muted}>★</Text>}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.white },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 14,
    paddingVertical: 10,
    borderBottomWidth: 1,
    borderBottomColor: colors.line,
  },
  dateBox: {
    width: 52,
    height: 56,
    borderRadius: radius.sm,
    backgroundColor: colors.soft,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
