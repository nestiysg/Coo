import { useState } from 'react';
import { Alert, Platform, ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { Bo, Coo, StagePip } from '@/components/characters';
import { Button, Card, Divider, Field, Text, dateError } from '@/components/ui';
import { colors, radius } from '@/constants/theme';
import { daysBetween, formatAge, formatLong, todayISO } from '@/lib/dates';
import { stageById } from '@/lib/journey/content';
import { currentStage, pregnancyWeek } from '@/lib/journey/engine';
import { useCoo } from '@/lib/store';

function confirm(title: string, body: string, onYes: () => void) {
  if (Platform.OS === 'web') {
    if (globalThis.confirm?.(`${title}\n\n${body}`)) onYes();
    return;
  }
  Alert.alert(title, body, [
    { text: 'Cancel', style: 'cancel' },
    { text: 'Yes, continue', style: 'destructive', onPress: onYes },
  ]);
}

export default function FamilyScreen() {
  const profile = useCoo((s) => s.profile)!;
  const updateProfile = useCoo((s) => s.updateProfile);
  const resetAll = useCoo((s) => s.resetAll);
  const today = todayISO();
  const stage = currentStage(profile, today);

  const [editing, setEditing] = useState(false);
  const [parent1, setParent1] = useState(profile.parentNames[0] ?? '');
  const [parent2, setParent2] = useState(profile.parentNames[1] ?? '');
  const [childName, setChildName] = useState(profile.childName);
  const [milestoneDate, setMilestoneDate] = useState('');

  let milestoneError = dateError(milestoneDate, { required: true });
  if (!milestoneError && stage === 'pregnancy' && daysBetween(today, milestoneDate) > 0)
    milestoneError = 'The birth date can’t be in the future.';
  if (!milestoneError && stage === 'planning' && daysBetween(today, milestoneDate) < 0)
    milestoneError = 'The due date should be in the future.';

  const saveNames = () => {
    updateProfile({
      parentNames: [parent1.trim(), parent2.trim()].filter(Boolean),
      childName: childName.trim() || profile.childName,
    });
    setEditing(false);
  };

  const status =
    stage === 'planning'
      ? 'Planning'
      : stage === 'pregnancy'
        ? `Week ${pregnancyWeek(profile, today)?.weeks} of pregnancy`
        : `${formatAge(profile.birthDate!, today)} old · ${stageById(stage).label}`;

  return (
    <SafeAreaView edges={['top']} style={styles.screen}>
      <ScrollView contentContainerStyle={{ padding: 24, paddingBottom: 40 }}>
        <Text variant="display">Family</Text>

        <View style={styles.hero}>
          <View style={{ flexDirection: 'row', alignItems: 'flex-end' }}>
            <Coo size={92} />
            <StagePip stage={stage} size={64} />
            <Bo size={92} wave />
          </View>
          <Text variant="title" style={{ marginTop: 8 }}>{profile.childName}</Text>
          <Text variant="small" color={colors.muted}>{status}</Text>
          <Text variant="small" color={colors.muted}>
            {profile.parentNames.join(' & ') || 'Your family'}
          </Text>
        </View>

        {/* The key life-event transitions */}
        {stage === 'pregnancy' && (
          <Card style={{ marginTop: 20, gap: 10 }}>
            <Text variant="heading">Has {profile.childName} arrived? 🎉</Text>
            <Text variant="small" color={colors.muted}>
              Add the birth date and Coo will switch to newborn steps: registration, screening and first check-ups.
            </Text>
            <Field
              label="Date of birth"
              value={milestoneDate}
              onChangeText={setMilestoneDate}
              placeholder="YYYY-MM-DD"
              keyboardType="numbers-and-punctuation"
              error={milestoneDate.length >= 10 ? milestoneError : undefined}
            />
            <Button
              label="Welcome our baby"
              disabled={!!milestoneError}
              onPress={() => updateProfile({ birthDate: milestoneDate })}
            />
          </Card>
        )}
        {stage === 'planning' && (
          <Card style={{ marginTop: 20, gap: 10 }}>
            <Text variant="heading">Expecting? Congratulations!</Text>
            <Text variant="small" color={colors.muted}>
              Add your due date and Coo will start your week-by-week pregnancy steps.
            </Text>
            <Field
              label="Due date"
              value={milestoneDate}
              onChangeText={setMilestoneDate}
              placeholder="YYYY-MM-DD"
              keyboardType="numbers-and-punctuation"
              error={milestoneDate.length >= 10 ? milestoneError : undefined}
            />
            <Button
              label="Start pregnancy steps"
              disabled={!!milestoneError}
              onPress={() => updateProfile({ dueDate: milestoneDate })}
            />
          </Card>
        )}

        <Divider style={{ marginVertical: 24 }} />

        <Text variant="heading">Details</Text>
        {editing ? (
          <View style={{ gap: 14, marginTop: 12 }}>
            <Field label="Your name" value={parent1} onChangeText={setParent1} />
            <Field label="Partner’s name" value={parent2} onChangeText={setParent2} />
            <Field label="Child’s name" value={childName} onChangeText={setChildName} />
            <Button label="Save" onPress={saveNames} />
          </View>
        ) : (
          <View style={{ marginTop: 8 }}>
            <Detail label="Parents" value={profile.parentNames.join(' & ') || '—'} />
            <Detail label="Child" value={profile.childName} />
            {profile.dueDate && <Detail label="Due date" value={formatLong(profile.dueDate)} />}
            {profile.birthDate && <Detail label="Date of birth" value={formatLong(profile.birthDate)} />}
            <Detail label="Using Coo since" value={formatLong(profile.createdAt)} />
            <Button label="Edit details" kind="secondary" style={{ marginTop: 14 }} onPress={() => setEditing(true)} />
          </View>
        )}

        <Divider style={{ marginVertical: 24 }} />

        <View style={styles.disclaimer}>
          <Text variant="smallBold">About Coo’s guidance</Text>
          <Text variant="small" color={colors.muted}>
            Coo gives general information to help you stay organised. It is not medical advice. Schedules for vaccines,
            check-ups and paperwork vary by country, so always follow your doctor, midwife and local authorities. In an
            emergency, call your local emergency number.
          </Text>
        </View>

        <Button
          label="Delete all data on this device"
          kind="ghost"
          style={{ marginTop: 16 }}
          onPress={() =>
            confirm(
              'Delete everything?',
              'This removes your family profile, progress and all Vault records from this device. It can’t be undone.',
              resetAll,
            )
          }
        />
      </ScrollView>
    </SafeAreaView>
  );
}

function Detail({ label, value }: { label: string; value: string }) {
  return (
    <View style={styles.detail}>
      <Text variant="small" color={colors.muted}>{label}</Text>
      <Text variant="bodyBold">{value}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.white },
  hero: {
    marginTop: 16,
    alignItems: 'center',
    backgroundColor: colors.cream,
    borderRadius: radius.lg,
    paddingVertical: 20,
  },
  detail: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    paddingVertical: 12,
    borderBottomWidth: 1,
    borderBottomColor: colors.line,
  },
  disclaimer: { backgroundColor: colors.soft, borderRadius: radius.md, padding: 14, gap: 4 },
});
