import { router, useLocalSearchParams } from 'expo-router';
import { Alert, Platform, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import Svg, { Circle, Polyline } from 'react-native-svg';

import { CATEGORIES, categoryMeta } from '@/components/art';
import { Icon } from '@/components/icons';
import { Button, Card, EmptyState, IconButton, Text } from '@/components/ui';
import { colors, radius } from '@/constants/theme';
import { formatAge, formatLong } from '@/lib/dates';
import type { RecordCategory } from '@/lib/journey/types';
import { useCoo, type VaultRecord } from '@/lib/store';

function confirmDelete(onConfirm: () => void) {
  if (Platform.OS === 'web') {
    if (globalThis.confirm?.('Delete this record?')) onConfirm();
    return;
  }
  Alert.alert('Delete this record?', 'This can’t be undone.', [
    { text: 'Cancel', style: 'cancel' },
    { text: 'Delete', style: 'destructive', onPress: onConfirm },
  ]);
}

export default function CategoryScreen() {
  const { category } = useLocalSearchParams<{ category: string }>();
  const valid = CATEGORIES.some((c) => c.id === category);
  const meta = categoryMeta((valid ? category : 'health') as RecordCategory);
  const records = useCoo((s) => s.records);
  const deleteRecord = useCoo((s) => s.deleteRecord);
  const birthDate = useCoo((s) => s.profile?.birthDate);

  const list = records
    .filter((r) => r.category === meta.id)
    .sort((a, b) => (a.date < b.date ? 1 : a.date > b.date ? -1 : 0));

  return (
    <SafeAreaView edges={['top']} style={styles.screen}>
      <View style={styles.header}>
        <IconButton name="back" label="Back" onPress={() => (router.canGoBack() ? router.back() : router.replace('/vault'))} />
        <Text variant="heading" style={{ flex: 1 }}>{meta.label}</Text>
        <IconButton
          name="plus"
          label={`Add to ${meta.label}`}
          onPress={() => router.push({ pathname: '/record/new', params: { category: meta.id } })}
        />
      </View>

      <ScrollView contentContainerStyle={{ padding: 24, paddingTop: 8, gap: 12 }}>
        {meta.id === 'growth' && <GrowthChart records={list} />}

        {list.length === 0 ? (
          <EmptyState
            art={<meta.Art size={110} />}
            title={`No ${meta.label.toLowerCase()} yet`}
            body={`${meta.hint}. Add the first one and it will be here whenever you need it.`}
          />
        ) : (
          list.map((r) => (
            <Card key={r.id}>
              <View style={{ flexDirection: 'row', gap: 12, alignItems: 'flex-start' }}>
                <View style={{ flex: 1 }}>
                  <Text variant="bodyBold">{r.title}</Text>
                  <Text variant="small" color={colors.muted}>
                    {formatLong(r.date)}
                    {birthDate && r.date >= birthDate ? ` · age ${formatAge(birthDate, r.date)}` : ''}
                  </Text>
                  {measurements(r) && <Text variant="smallBold" style={{ marginTop: 6 }}>{measurements(r)}</Text>}
                  {r.notes ? <Text variant="small" style={{ marginTop: 6 }}>{r.notes}</Text> : null}
                </View>
                <Pressable
                  accessibilityRole="button"
                  accessibilityLabel={`Delete ${r.title}`}
                  hitSlop={10}
                  onPress={() => confirmDelete(() => deleteRecord(r.id))}>
                  <Icon name="trash" size={18} color={colors.muted} />
                </Pressable>
              </View>
            </Card>
          ))
        )}

        {list.length > 0 && (
          <Button
            label="Add another"
            kind="secondary"
            onPress={() => router.push({ pathname: '/record/new', params: { category: meta.id } })}
          />
        )}
      </ScrollView>
    </SafeAreaView>
  );
}

function measurements(r: VaultRecord): string | null {
  const parts = [
    r.weightKg !== undefined ? `${r.weightKg} kg` : null,
    r.heightCm !== undefined ? `${r.heightCm} cm tall` : null,
    r.headCm !== undefined ? `head ${r.headCm} cm` : null,
  ].filter(Boolean);
  return parts.length ? parts.join(' · ') : null;
}

/** A simple weight-over-time line. Percentile bands come in a later version. */
function GrowthChart({ records }: { records: VaultRecord[] }) {
  const points = records
    .filter((r) => r.weightKg !== undefined)
    .sort((a, b) => (a.date < b.date ? -1 : 1));
  if (points.length < 2) {
    return (
      <View style={[styles.chartCard, { alignItems: 'center' }]}>
        <Text variant="small" color={colors.muted} style={{ textAlign: 'center' }}>
          Add two or more weight measurements to see a growth line.
        </Text>
      </View>
    );
  }
  const W = 300;
  const H = 120;
  const t0 = Date.parse(points[0].date);
  const t1 = Date.parse(points[points.length - 1].date);
  const ws = points.map((p) => p.weightKg!);
  const lo = Math.min(...ws);
  const hi = Math.max(...ws);
  const xy = points.map((p) => {
    const x = 10 + ((Date.parse(p.date) - t0) / Math.max(1, t1 - t0)) * (W - 20);
    const y = H - 10 - ((p.weightKg! - lo) / Math.max(0.1, hi - lo)) * (H - 20);
    return { x, y };
  });
  const latest = points[points.length - 1];
  return (
    <View style={styles.chartCard}>
      <Text variant="small" color={colors.muted}>Latest weight</Text>
      <Text variant="title">{latest.weightKg} kg</Text>
      <Svg width="100%" height={H} viewBox={`0 0 ${W} ${H}`} style={{ marginTop: 8 }}>
        <Polyline
          points={xy.map((p) => `${p.x},${p.y}`).join(' ')}
          stroke={colors.brand}
          strokeWidth={3}
          fill="none"
          strokeLinejoin="round"
          strokeLinecap="round"
        />
        {xy.map((p, i) => (
          <Circle key={i} cx={p.x} cy={p.y} r={4} fill={colors.white} stroke={colors.brand} strokeWidth={2.5} />
        ))}
      </Svg>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.white },
  header: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingHorizontal: 20, paddingVertical: 10 },
  chartCard: { borderWidth: 1, borderColor: colors.line, borderRadius: radius.md, padding: 16 },
});
