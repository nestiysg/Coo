import { View } from 'react-native';

import { colors } from '@/constants/theme';
import type { RecordCategory, StageId } from '@/lib/journey/types';

import { Bo, Coo, Egg, Pip } from './characters';

export const STAGE_TINT: Record<StageId, string> = {
  planning: colors.cream,
  pregnancy: colors.peachSoft,
  baby: colors.sunSoft,
  toddler: colors.tealSoft,
  preschool: colors.brandSoft,
  school: colors.lilacSoft,
};

/** A small scene of the bird family for each stage, used on hero cards. */
export function StageScene({ stage, size = 120 }: { stage: StageId; size?: number }) {
  const small = Math.round(size * 0.6);
  const row = { flexDirection: 'row' as const, alignItems: 'flex-end' as const };
  switch (stage) {
    case 'planning':
      return (
        <View style={row}>
          <Bo size={small} wave />
          <Egg size={Math.round(size * 0.5)} />
          <Coo size={small} />
        </View>
      );
    case 'pregnancy':
      return (
        <View style={row}>
          <Coo size={size} acc={['bow', 'steth']} />
          <View style={{ marginBottom: 6 }}>
            <Egg size={Math.round(size * 0.55)} cracked />
          </View>
        </View>
      );
    case 'baby':
      return (
        <View style={row}>
          <Coo size={size} />
          <Pip size={small} mood="sleep" tuft={false} />
        </View>
      );
    case 'toddler':
      return (
        <View style={row}>
          <Bo size={size} wave />
          <Pip size={small} />
        </View>
      );
    case 'preschool':
      return (
        <View style={row}>
          <Pip size={Math.round(size * 0.75)} acc={['bow']} wave />
          <Coo size={size} />
        </View>
      );
    case 'school':
      return (
        <View style={row}>
          <Bo size={small} wave />
          <Pip size={Math.round(size * 0.8)} acc={['bag', 'cap']} />
          <Coo size={small} />
        </View>
      );
  }
}

export interface CategoryMeta {
  id: RecordCategory;
  label: string;
  hint: string;
  tint: string;
  Art: (p: { size: number }) => React.ReactElement;
}

export const CATEGORIES: CategoryMeta[] = [
  {
    id: 'health',
    label: 'Health & scans',
    hint: 'Check-ups, scans, test results',
    tint: colors.peachSoft,
    Art: ({ size }) => <Coo size={size} acc={['bow', 'steth']} />,
  },
  {
    id: 'vaccines',
    label: 'Vaccines',
    hint: 'Every dose, with date',
    tint: colors.tealSoft,
    Art: ({ size }) => <Bo size={size} />,
  },
  {
    id: 'growth',
    label: 'Growth',
    hint: 'Weight, height, head size',
    tint: colors.sunSoft,
    Art: ({ size }) => <Pip size={size} />,
  },
  {
    id: 'milestones',
    label: 'Milestones',
    hint: 'Firsts worth remembering',
    tint: colors.cream,
    Art: ({ size }) => <Egg size={size} cracked peek />,
  },
  {
    id: 'documents',
    label: 'Documents',
    hint: 'Certificates, IDs, school forms',
    tint: colors.lilacSoft,
    Art: ({ size }) => <Pip size={size} acc={['bag']} />,
  },
];

export function categoryMeta(id: RecordCategory): CategoryMeta {
  return CATEGORIES.find((c) => c.id === id) ?? CATEGORIES[0];
}
