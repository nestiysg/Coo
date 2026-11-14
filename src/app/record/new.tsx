import { router, useLocalSearchParams } from 'expo-router';
import { useState } from 'react';
import { KeyboardAvoidingView, Platform, ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { CATEGORIES } from '@/components/art';
import { Button, Chip, Field, IconButton, Text, dateError } from '@/components/ui';
import { colors } from '@/constants/theme';
import { daysBetween, todayISO } from '@/lib/dates';
import type { RecordCategory } from '@/lib/journey/types';
import { useCoo } from '@/lib/store';

function parseMeasure(v: string): number | undefined | 'invalid' {
  const t = v.trim().replace(',', '.');
  if (!t) return undefined;
  const n = Number(t);
  return Number.isFinite(n) && n > 0 ? Math.round(n * 100) / 100 : 'invalid';
}

export default function NewRecord() {
  const params = useLocalSearchParams<{ category?: string; stepId?: string; title?: string }>();
  const initialCategory = CATEGORIES.some((c) => c.id === params.category)
    ? (params.category as RecordCategory)
    : 'health';
  const addRecord = useCoo((s) => s.addRecord);
  const today = todayISO();

  const [category, setCategory] = useState<RecordCategory>(initialCategory);
  const [title, setTitle] = useState(params.title ?? '');
  const [date, setDate] = useState(today);
  const [notes, setNotes] = useState('');
  const [weight, setWeight] = useState('');
  const [height, setHeight] = useState('');
  const [head, setHead] = useState('');
  const [tried, setTried] = useState(false);

  let dateProblem = dateError(date, { required: true });
  if (!dateProblem && daysBetween(today, date) > 366) dateProblem = 'That date is more than a year away.';
  const w = parseMeasure(weight);
  const h = parseMeasure(height);
  const hc = parseMeasure(head);
  const isGrowth = category === 'growth';
  const measureProblem =
    isGrowth && (w === 'invalid' || h === 'invalid' || hc === 'invalid')
      ? 'Use numbers only, for example 8.6'
      : isGrowth && w === undefined && h === undefined && hc === undefined
        ? 'Add at least one measurement'
        : undefined;
  const titleProblem = !isGrowth && !title.trim() ? 'Give this record a title' : undefined;
  const invalid = !!(dateProblem || measureProblem || titleProblem);

  const save = () => {
    setTried(true);
    if (invalid) return;
    addRecord({
      category,
      title: title.trim() || 'Growth check',
      date,
      notes: notes.trim() || undefined,
      weightKg: isGrowth && typeof w === 'number' ? w : undefined,
      heightCm: isGrowth && typeof h === 'number' ? h : undefined,
      headCm: isGrowth && typeof hc === 'number' ? hc : undefined,
      stepId: params.stepId,
    });
    router.back();
  };

  return (
    <SafeAreaView style={styles.screen}>
      <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        <View style={styles.header}>
          <IconButton name="close" label="Close" onPress={() => router.back()} />
          <Text variant="heading">New record</Text>
          <View style={{ width: 36 }} />
        </View>

        <ScrollView contentContainerStyle={{ padding: 24, gap: 18 }} keyboardShouldPersistTaps="handled">
          <View style={{ gap: 8 }}>
            <Text variant="smallBold">Type</Text>
            <View style={styles.chips}>
              {CATEGORIES.map((c) => (
                <Chip key={c.id} label={c.label} selected={c.id === category} onPress={() => setCategory(c.id)} />
              ))}
            </View>
          </View>

          <Field
            label={isGrowth ? 'Title (optional)' : 'Title'}
            value={title}
            onChangeText={setTitle}
            placeholder={isGrowth ? 'e.g. 6-month check' : 'e.g. Anatomy scan report'}
            error={tried ? titleProblem : undefined}
          />
          <Field
            label="Date"
            value={date}
            onChangeText={setDate}
            placeholder="YYYY-MM-DD"
            keyboardType="numbers-and-punctuation"
            error={tried || date.length >= 10 ? dateProblem : undefined}
          />

          {isGrowth && (
            <View style={{ gap: 12 }}>
              <View style={{ flexDirection: 'row', gap: 10 }}>
                <View style={{ flex: 1 }}>
                  <Field label="Weight (kg)" value={weight} onChangeText={setWeight} placeholder="8.6" keyboardType="decimal-pad" />
                </View>
                <View style={{ flex: 1 }}>
                  <Field label="Height (cm)" value={height} onChangeText={setHeight} placeholder="70" keyboardType="decimal-pad" />
                </View>
              </View>
              <Field label="Head (cm, optional)" value={head} onChangeText={setHead} placeholder="44" keyboardType="decimal-pad" />
              {tried && measureProblem ? (
                <Text variant="small" color={colors.danger}>{measureProblem}</Text>
              ) : null}
            </View>
          )}

          <Field
            label="Notes (optional)"
            value={notes}
            onChangeText={setNotes}
            placeholder="Results, doctor’s advice, how it went…"
            multiline
          />
        </ScrollView>

        <View style={styles.bottomBar}>
          <Button label="Save to Vault" onPress={save} />
        </View>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.white },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 20,
    paddingVertical: 10,
    borderBottomWidth: 1,
    borderBottomColor: colors.line,
  },
  chips: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  bottomBar: { padding: 20, borderTopWidth: 1, borderTopColor: colors.line },
});
