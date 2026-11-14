import type { ReactNode } from 'react';
import {
  Pressable,
  StyleSheet,
  Text as RNText,
  TextInput,
  View,
  type StyleProp,
  type TextProps,
  type TextStyle,
  type ViewStyle,
} from 'react-native';

import { colors, fonts, radius } from '@/constants/theme';
import { formatShort, isValidISODate, relativeDays, type ISODate } from '@/lib/dates';
import type { ResolvedStep } from '@/lib/journey/types';

import { Icon } from './icons';

/* ───────────── Text ───────────── */

type Variant = 'display' | 'title' | 'heading' | 'body' | 'bodyBold' | 'small' | 'smallBold' | 'caption';

const variantStyle: Record<Variant, TextStyle> = {
  display: { fontFamily: fonts.extrabold, fontSize: 30, lineHeight: 36, letterSpacing: -0.3 },
  title: { fontFamily: fonts.extrabold, fontSize: 24, lineHeight: 30, letterSpacing: -0.2 },
  heading: { fontFamily: fonts.bold, fontSize: 18, lineHeight: 24 },
  body: { fontFamily: fonts.regular, fontSize: 15, lineHeight: 22 },
  bodyBold: { fontFamily: fonts.semibold, fontSize: 15, lineHeight: 22 },
  small: { fontFamily: fonts.regular, fontSize: 13, lineHeight: 19 },
  smallBold: { fontFamily: fonts.bold, fontSize: 13, lineHeight: 19 },
  caption: { fontFamily: fonts.semibold, fontSize: 11, lineHeight: 15 },
};

export function Text({
  variant = 'body',
  color = colors.ink,
  style,
  ...rest
}: TextProps & { variant?: Variant; color?: string }) {
  return <RNText {...rest} style={[variantStyle[variant], { color }, style]} />;
}

/* ───────────── Buttons ───────────── */

export function Button({
  label,
  onPress,
  kind = 'primary',
  disabled,
  style,
}: {
  label: string;
  onPress: () => void;
  kind?: 'primary' | 'secondary' | 'ghost';
  disabled?: boolean;
  style?: StyleProp<ViewStyle>;
}) {
  return (
    <Pressable
      accessibilityRole="button"
      onPress={onPress}
      disabled={disabled}
      style={({ pressed }) => [
        styles.btn,
        kind === 'primary' && styles.btnPrimary,
        kind === 'secondary' && styles.btnSecondary,
        kind === 'ghost' && styles.btnGhost,
        disabled && { opacity: 0.4 },
        pressed && { opacity: 0.8 },
        style,
      ]}>
      <Text
        variant="bodyBold"
        style={{ fontFamily: fonts.bold, fontSize: 16 }}
        color={kind === 'primary' ? colors.white : colors.ink}>
        {label}
      </Text>
    </Pressable>
  );
}

export function Chip({
  label,
  selected,
  onPress,
  icon,
}: {
  label: string;
  selected?: boolean;
  onPress?: () => void;
  icon?: ReactNode;
}) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityState={{ selected }}
      onPress={onPress}
      style={[styles.chip, selected && styles.chipOn]}>
      {icon}
      <Text variant="smallBold" color={selected ? colors.white : colors.ink}>
        {label}
      </Text>
    </Pressable>
  );
}

export function IconButton({
  name,
  onPress,
  label,
}: {
  name: 'back' | 'close' | 'trash' | 'plus';
  onPress: () => void;
  label: string;
}) {
  return (
    <Pressable accessibilityRole="button" accessibilityLabel={label} onPress={onPress} style={styles.iconBtn}>
      <Icon name={name} size={16} strokeWidth={2.6} />
    </Pressable>
  );
}

/* ───────────── Checklist ───────────── */

export function CheckCircle({ checked, tone = 'teal' }: { checked: boolean; tone?: 'teal' | 'brand' | 'sun' }) {
  const toneColor = tone === 'brand' ? colors.brand : tone === 'sun' ? colors.sun : '#CFCFCF';
  return (
    <View
      style={[
        styles.check,
        { borderColor: checked ? colors.teal : toneColor },
        checked && { backgroundColor: colors.teal },
      ]}>
      {checked && <Icon name="check" size={14} color={colors.white} strokeWidth={3.4} />}
    </View>
  );
}

export function CheckRow({
  label,
  sub,
  checked,
  onPress,
}: {
  label: string;
  sub?: string;
  checked: boolean;
  onPress: () => void;
}) {
  return (
    <Pressable
      accessibilityRole="checkbox"
      accessibilityState={{ checked }}
      onPress={onPress}
      style={styles.checkRow}>
      <CheckCircle checked={checked} />
      <View style={{ flex: 1 }}>
        <Text variant="bodyBold" style={checked && { color: colors.muted }}>
          {label}
        </Text>
        {sub ? <Text variant="small" color={colors.muted}>{sub}</Text> : null}
      </View>
    </Pressable>
  );
}

/* ───────────── Form fields ───────────── */

export function Field({
  label,
  value,
  onChangeText,
  placeholder,
  hint,
  error,
  keyboardType,
  multiline,
}: {
  label: string;
  value: string;
  onChangeText: (v: string) => void;
  placeholder?: string;
  hint?: string;
  error?: string;
  keyboardType?: 'default' | 'decimal-pad' | 'numbers-and-punctuation';
  multiline?: boolean;
}) {
  return (
    <View style={{ gap: 6 }}>
      <Text variant="smallBold">{label}</Text>
      <TextInput
        accessibilityLabel={label}
        value={value}
        onChangeText={onChangeText}
        placeholder={placeholder}
        placeholderTextColor="#A0A0A0"
        keyboardType={keyboardType}
        multiline={multiline}
        style={[styles.input, multiline && { minHeight: 90, textAlignVertical: 'top' }, error ? { borderColor: colors.danger } : null]}
      />
      {error ? (
        <Text variant="small" color={colors.danger}>{error}</Text>
      ) : hint ? (
        <Text variant="small" color={colors.muted}>{hint}</Text>
      ) : null}
    </View>
  );
}

/** A date typed as YYYY-MM-DD. Returns an error message when invalid. */
export function dateError(value: string, { required = false } = {}): string | undefined {
  if (!value.trim()) return required ? 'Please enter a date' : undefined;
  if (!isValidISODate(value)) return 'Use the format YYYY-MM-DD, for example 2027-03-14';
  return undefined;
}

/* ───────────── Cards & badges ───────────── */

export function Card({ children, style }: { children: ReactNode; style?: StyleProp<ViewStyle> }) {
  return <View style={[styles.card, style]}>{children}</View>;
}

export function Divider({ style }: { style?: StyleProp<ViewStyle> }) {
  return <View style={[{ height: 1, backgroundColor: colors.line, marginVertical: 18 }, style]} />;
}

export function StatusBadge({ resolved, today }: { resolved: ResolvedStep; today: ISODate }) {
  const { status, start, end } = resolved;
  let text = '';
  let fg: string = colors.ink;
  let bg: string = colors.white;
  switch (status) {
    case 'done':
      text = '✓ Done';
      fg = colors.teal;
      break;
    case 'overdue':
      text = end ? `Overdue · was due ${formatShort(end, today)}` : 'Overdue';
      fg = colors.brandDark;
      break;
    case 'catchup':
      text = 'Before you joined · done?';
      fg = colors.muted;
      break;
    case 'due':
      text = end ? `Due by ${formatShort(end, today)}` : 'Due now';
      break;
    case 'upcoming':
      text = start ? `Opens ${relativeDays(start, today)}` : 'Coming up';
      fg = colors.muted;
      break;
    case 'past':
      text = 'Earlier stage';
      fg = colors.muted;
      break;
    case 'unavailable':
      text = 'Not on your timeline';
      fg = colors.muted;
      break;
  }
  return (
    <View style={[styles.badge, { backgroundColor: bg }]}>
      <Text variant="caption" color={fg} style={{ fontFamily: fonts.bold }}>
        {text}
      </Text>
    </View>
  );
}

export function SectionTitle({ title, right }: { title: string; right?: ReactNode }) {
  return (
    <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'baseline' }}>
      <Text variant="heading">{title}</Text>
      {right}
    </View>
  );
}

export function EmptyState({ art, title, body }: { art: ReactNode; title: string; body: string }) {
  return (
    <View style={{ alignItems: 'center', paddingVertical: 32, gap: 8 }}>
      {art}
      <Text variant="heading" style={{ textAlign: 'center' }}>{title}</Text>
      <Text variant="small" color={colors.muted} style={{ textAlign: 'center', maxWidth: 280 }}>
        {body}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  btn: {
    height: 52,
    borderRadius: radius.sm,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 22,
  },
  btnPrimary: { backgroundColor: colors.brand },
  btnSecondary: { backgroundColor: colors.white, borderWidth: 1, borderColor: colors.ink },
  btnGhost: { backgroundColor: 'transparent' },
  chip: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    borderWidth: 1,
    borderColor: '#DDDDDD',
    borderRadius: radius.pill,
    paddingHorizontal: 14,
    paddingVertical: 8,
    backgroundColor: colors.white,
  },
  chipOn: { backgroundColor: colors.ink, borderColor: colors.ink },
  iconBtn: {
    width: 36,
    height: 36,
    borderRadius: 18,
    backgroundColor: colors.white,
    alignItems: 'center',
    justifyContent: 'center',
    shadowColor: '#000',
    shadowOpacity: 0.18,
    shadowRadius: 4,
    shadowOffset: { width: 0, height: 1 },
    elevation: 3,
  },
  check: {
    width: 26,
    height: 26,
    borderRadius: 13,
    borderWidth: 2,
    alignItems: 'center',
    justifyContent: 'center',
  },
  checkRow: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingVertical: 8 },
  input: {
    borderWidth: 1,
    borderColor: '#B0B0B0',
    borderRadius: radius.sm,
    paddingHorizontal: 14,
    paddingVertical: 12,
    fontFamily: fonts.medium,
    fontSize: 16,
    color: colors.ink,
    backgroundColor: colors.white,
  },
  card: {
    borderRadius: radius.md,
    borderWidth: 1,
    borderColor: colors.line,
    padding: 16,
    backgroundColor: colors.white,
  },
  badge: {
    alignSelf: 'flex-start',
    borderRadius: radius.pill,
    paddingHorizontal: 10,
    paddingVertical: 5,
    shadowColor: '#000',
    shadowOpacity: 0.12,
    shadowRadius: 6,
    shadowOffset: { width: 0, height: 2 },
    elevation: 2,
  },
});
