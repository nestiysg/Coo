import { useState, type ReactNode } from 'react';
import { KeyboardAvoidingView, Platform, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { Bo, Coo, Egg, Logo, Nest, Pip } from '@/components/characters';
import { Button, Field, IconButton, Text, dateError } from '@/components/ui';
import { colors, fonts, radius } from '@/constants/theme';
import { PREGNANCY_DAYS, addDays, daysBetween, formatLong, todayISO } from '@/lib/dates';
import type { FamilyProfile } from '@/lib/journey/types';
import { useCoo } from '@/lib/store';

type Situation = 'planning' | 'expecting' | 'born';
type DateMode = 'due' | 'lmp';

export default function Onboarding() {
  const completeOnboarding = useCoo((s) => s.completeOnboarding);
  const loadDemo = useCoo((s) => s.loadDemo);
  const today = todayISO();

  const [page, setPage] = useState(0);
  const [parent1, setParent1] = useState('');
  const [parent2, setParent2] = useState('');
  const [situation, setSituation] = useState<Situation | null>(null);
  const [dateMode, setDateMode] = useState<DateMode>('due');
  const [date, setDate] = useState('');
  const [childName, setChildName] = useState('');
  const [showErrors, setShowErrors] = useState(false);

  /* ── validation for the dates page ── */
  let dateProblem = dateError(date, { required: situation !== 'planning' });
  if (!dateProblem && date) {
    const diff = daysBetween(today, date);
    if (situation === 'expecting' && dateMode === 'due' && (diff < -30 || diff > PREGNANCY_DAYS))
      dateProblem = 'That due date looks too far away. Please check it.';
    if (situation === 'expecting' && dateMode === 'lmp' && (diff > 0 || diff < -PREGNANCY_DAYS - 30))
      dateProblem = 'That date should be within the last 10 months.';
    if (situation === 'born' && diff > 0) dateProblem = 'The birth date can’t be in the future.';
    if (situation === 'born' && diff < -365 * 7) dateProblem = 'Coo currently covers children up to school age.';
  }

  const finish = () => {
    if (situation !== 'planning' && dateProblem) {
      setShowErrors(true);
      return;
    }
    const profile: FamilyProfile = {
      parentNames: [parent1.trim(), parent2.trim()].filter(Boolean),
      childName: childName.trim() || 'Baby',
      createdAt: today,
    };
    if (situation === 'planning') profile.planningStart = today;
    if (situation === 'expecting') profile.dueDate = dateMode === 'due' ? date : addDays(date, PREGNANCY_DAYS);
    if (situation === 'born') profile.birthDate = date;
    completeOnboarding(profile);
  };

  const computedDue =
    situation === 'expecting' && dateMode === 'lmp' && !dateProblem && date
      ? formatLong(addDays(date, PREGNANCY_DAYS))
      : null;

  if (page === 0) {
    return (
      <View style={[styles.flex, { backgroundColor: colors.cream }]}>
        <SafeAreaView style={styles.flex}>
          <View style={styles.brandRow}>
            <Logo size={30} />
            <Text variant="title" color={colors.brand} style={{ letterSpacing: -0.5 }}>
              coo
            </Text>
          </View>
          <View style={styles.scene}>
            <View style={{ position: 'absolute', left: 10, top: 10 }}>
              <Bo size={120} wave />
            </View>
            <View style={{ position: 'absolute', right: 10, top: 0 }}>
              <Coo size={130} />
            </View>
            <View style={{ position: 'absolute', top: 150, alignItems: 'center', alignSelf: 'center' }}>
              <View style={{ marginBottom: -38, zIndex: 2 }}>
                <Egg size={86} cracked peek />
              </View>
              <Nest width={230} />
            </View>
          </View>
          <View style={{ paddingHorizontal: 24, alignItems: 'center' }}>
            <Text variant="display" style={{ textAlign: 'center' }}>
              From first dream{'\n'}to first day of school.
            </Text>
            <Text variant="body" color={colors.muted} style={{ textAlign: 'center', marginTop: 12 }}>
              Coo guides you through every step and keeps every record safe in one place.
            </Text>
          </View>
          <View style={styles.footer}>
            <Button label="Start our journey" onPress={() => setPage(1)} />
            <Button label="Explore with a sample family" kind="secondary" onPress={loadDemo} />
          </View>
        </SafeAreaView>
      </View>
    );
  }

  return (
    <SafeAreaView style={styles.flex}>
      <KeyboardAvoidingView style={styles.flex} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        <View style={styles.topBar}>
          <IconButton name="back" label="Back" onPress={() => setPage(page - 1)} />
          <View style={styles.progressTrack}>
            <View style={[styles.progressFill, { width: `${(page / 3) * 100}%` }]} />
          </View>
          <Text variant="smallBold" color={colors.muted}>
            {page} of 3
          </Text>
        </View>

        <ScrollView contentContainerStyle={styles.body} keyboardShouldPersistTaps="handled">
          {page === 1 && (
            <>
              <Guide>Hello! I’m Coo. I’ll guide you through every step. First, who’s in your nest?</Guide>
              <Field label="Your name" value={parent1} onChangeText={setParent1} placeholder="e.g. Nesti" />
              <Field
                label="Partner’s name (optional)"
                value={parent2}
                onChangeText={setParent2}
                placeholder="e.g. Bo"
                hint="You can invite them to share the journey later."
              />
            </>
          )}

          {page === 2 && (
            <>
              <Guide>Where are you on your journey?</Guide>
              <Option
                selected={situation === 'planning'}
                onPress={() => setSituation('planning')}
                art={<Egg size={56} />}
                title="We’re planning a baby"
                sub="Get ready before pregnancy"
              />
              <Option
                selected={situation === 'expecting'}
                onPress={() => setSituation('expecting')}
                art={<Egg size={56} cracked />}
                title="We’re expecting"
                sub="Week-by-week pregnancy steps"
              />
              <Option
                selected={situation === 'born'}
                onPress={() => setSituation('born')}
                art={<Pip size={56} />}
                title="Our child is here"
                sub="From newborn to school"
              />
            </>
          )}

          {page === 3 && situation === 'planning' && (
            <>
              <Guide>Exciting! I’ll start you with the steps to take before pregnancy.</Guide>
              <Field
                label="A name or nickname for your future baby (optional)"
                value={childName}
                onChangeText={setChildName}
                placeholder="e.g. Pip"
              />
            </>
          )}

          {page === 3 && situation === 'expecting' && (
            <>
              <Guide>Congratulations! When is your baby due?</Guide>
              <View style={{ flexDirection: 'row', gap: 8 }}>
                <Toggle label="I know my due date" on={dateMode === 'due'} onPress={() => setDateMode('due')} />
                <Toggle label="I know my last period" on={dateMode === 'lmp'} onPress={() => setDateMode('lmp')} />
              </View>
              <Field
                label={dateMode === 'due' ? 'Due date' : 'First day of your last period'}
                value={date}
                onChangeText={setDate}
                placeholder="YYYY-MM-DD"
                keyboardType="numbers-and-punctuation"
                error={showErrors || date.length >= 10 ? dateProblem : undefined}
                hint={computedDue ? `Estimated due date: ${computedDue}` : 'You can change this later.'}
              />
              <Field label="Baby’s name or nickname (optional)" value={childName} onChangeText={setChildName} placeholder="e.g. Pip" />
            </>
          )}

          {page === 3 && situation === 'born' && (
            <>
              <Guide>Lovely! Tell me about your little one.</Guide>
              <Field label="Child’s name" value={childName} onChangeText={setChildName} placeholder="e.g. Pip" />
              <Field
                label="Date of birth"
                value={date}
                onChangeText={setDate}
                placeholder="YYYY-MM-DD"
                keyboardType="numbers-and-punctuation"
                error={showErrors || date.length >= 10 ? dateProblem : undefined}
              />
            </>
          )}
        </ScrollView>

        <View style={styles.bottomBar}>
          {page === 1 && <Button label="Continue" disabled={!parent1.trim()} onPress={() => setPage(2)} />}
          {page === 2 && <Button label="Continue" disabled={!situation} onPress={() => setPage(3)} />}
          {page === 3 && <Button label="Open our journey" onPress={finish} />}
        </View>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

function Guide({ children }: { children: ReactNode }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'flex-end', gap: 10, marginBottom: 8 }}>
      <Coo size={64} />
      <View style={styles.bubble}>
        <Text variant="bodyBold">{children}</Text>
      </View>
    </View>
  );
}

function Option({
  selected,
  onPress,
  art,
  title,
  sub,
}: {
  selected: boolean;
  onPress: () => void;
  art: ReactNode;
  title: string;
  sub: string;
}) {
  return (
    <Pressable
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      onPress={onPress}
      style={[styles.option, selected && styles.optionOn]}>
      {art}
      <View style={{ flex: 1 }}>
        <Text variant="bodyBold" style={{ fontFamily: fonts.bold }}>{title}</Text>
        <Text variant="small" color={colors.muted}>{sub}</Text>
      </View>
    </Pressable>
  );
}

function Toggle({ label, on, onPress }: { label: string; on: boolean; onPress: () => void }) {
  return (
    <Pressable
      accessibilityRole="radio"
      accessibilityState={{ selected: on }}
      onPress={onPress}
      style={[styles.toggle, on && styles.toggleOn]}>
      <Text variant="smallBold" color={on ? colors.white : colors.ink} style={{ textAlign: 'center' }}>
        {label}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  flex: { flex: 1, backgroundColor: colors.white },
  brandRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8, marginTop: 20 },
  scene: { height: 300, marginTop: 24, marginHorizontal: 24 },
  footer: { marginTop: 'auto', padding: 24, gap: 12 },
  topBar: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingHorizontal: 20, paddingTop: 8 },
  progressTrack: { flex: 1, height: 6, borderRadius: 3, backgroundColor: colors.soft, overflow: 'hidden' },
  progressFill: { height: '100%', backgroundColor: colors.brand, borderRadius: 3 },
  body: { padding: 24, gap: 18 },
  bubble: {
    flex: 1,
    backgroundColor: colors.soft,
    borderRadius: 18,
    borderBottomLeftRadius: 4,
    padding: 14,
  },
  option: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 14,
    borderWidth: 1,
    borderColor: '#DDDDDD',
    borderRadius: radius.md,
    padding: 14,
  },
  optionOn: { borderColor: colors.ink, borderWidth: 2, backgroundColor: colors.soft },
  toggle: {
    flex: 1,
    borderWidth: 1,
    borderColor: '#DDDDDD',
    borderRadius: radius.pill,
    paddingVertical: 10,
    paddingHorizontal: 8,
  },
  toggleOn: { backgroundColor: colors.ink, borderColor: colors.ink },
  bottomBar: { padding: 20, borderTopWidth: 1, borderTopColor: colors.line },
});
