import { router } from 'expo-router';
import { Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { CATEGORIES } from '@/components/art';
import { Icon } from '@/components/icons';
import { Text } from '@/components/ui';
import { colors, radius } from '@/constants/theme';
import { formatShort, todayISO } from '@/lib/dates';
import { useCoo } from '@/lib/store';

export default function VaultScreen() {
  const records = useCoo((s) => s.records);
  const profile = useCoo((s) => s.profile)!;
  const today = todayISO();

  return (
    <SafeAreaView edges={['top']} style={styles.screen}>
      <ScrollView contentContainerStyle={{ padding: 24, paddingBottom: 110 }}>
        <Text variant="display">Vault</Text>
        <Text variant="small" color={colors.muted} style={{ marginTop: 2 }}>
          Every record for {profile.childName}, in one safe place.
        </Text>

        <View style={styles.privacy}>
          <Icon name="shield" size={20} color={colors.teal} strokeWidth={2} />
          <Text variant="small" style={{ flex: 1 }}>
            <Text variant="smallBold">Private to this device.</Text> {records.length} record
            {records.length === 1 ? '' : 's'} saved. Nothing is uploaded.
          </Text>
        </View>

        <View style={styles.grid}>
          {CATEGORIES.map(({ id, label, hint, tint, Art }) => {
            const inCat = records.filter((r) => r.category === id);
            const latest = inCat.reduce<string | undefined>(
              (acc, r) => (!acc || r.date > acc ? r.date : acc),
              undefined,
            );
            return (
              <Pressable
                key={id}
                accessibilityRole="button"
                accessibilityLabel={`${label}, ${inCat.length} records`}
                style={styles.tile}
                onPress={() => router.push({ pathname: '/vault/[category]', params: { category: id } })}>
                <View style={[styles.tileArt, { backgroundColor: tint }]}>
                  <Art size={92} />
                </View>
                <Text variant="bodyBold" style={{ marginTop: 8 }}>{label}</Text>
                <Text variant="small" color={colors.muted} numberOfLines={1}>
                  {inCat.length === 0
                    ? hint
                    : `${inCat.length} record${inCat.length === 1 ? '' : 's'} · ${formatShort(latest!, today)}`}
                </Text>
              </Pressable>
            );
          })}
        </View>
      </ScrollView>

      <Pressable
        accessibilityRole="button"
        accessibilityLabel="Add a record"
        style={styles.fab}
        onPress={() => router.push('/record/new')}>
        <Icon name="plus" size={22} color={colors.white} strokeWidth={2.8} />
      </Pressable>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.white },
  privacy: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 12,
    backgroundColor: colors.tealSoft,
    borderRadius: radius.md,
    padding: 14,
    marginTop: 18,
  },
  grid: { flexDirection: 'row', flexWrap: 'wrap', justifyContent: 'space-between', rowGap: 20, marginTop: 20 },
  tile: { width: '47.5%' },
  tileArt: { height: 140, borderRadius: radius.md, alignItems: 'center', justifyContent: 'center' },
  fab: {
    position: 'absolute',
    right: 22,
    bottom: 22,
    width: 58,
    height: 58,
    borderRadius: 29,
    backgroundColor: colors.brand,
    alignItems: 'center',
    justifyContent: 'center',
    shadowColor: colors.brand,
    shadowOpacity: 0.45,
    shadowRadius: 12,
    shadowOffset: { width: 0, height: 6 },
    elevation: 6,
  },
});
