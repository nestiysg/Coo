/**
 * The Coo bird family, drawn with SVG so they stay crisp at any size.
 * - Coo: the mama bird and the app's guide (coral, pink bow)
 * - Bo:  the papa bird (teal, glasses)
 * - Pip: the child, who grows from an egg into a schoolchild
 */
import Svg, { Circle, Ellipse, G, Path, Rect } from 'react-native-svg';

import type { StageId } from '@/lib/journey/types';

const C = {
  coral: '#FF7A6B',
  coralD: '#E85B4D',
  teal: '#45C2B1',
  tealD: '#2A9E8F',
  sun: '#FFD255',
  sunD: '#F2B632',
  belly: '#FFF1E2',
  beak: '#FF9F2E',
  ink: '#2B2118',
  cheek: '#FF8FA3',
  twig: '#B07A4F',
  twigD: '#8A5A36',
};

type Accessory = 'bow' | 'glasses' | 'cap' | 'bag' | 'steth' | 'headset';

interface BirdProps {
  size?: number;
  body?: string;
  dark?: string;
  acc?: Accessory[];
  mood?: 'happy' | 'sleep';
  tuft?: boolean;
  wave?: boolean;
}

export function Bird({
  size = 120,
  body = C.coral,
  dark = C.coralD,
  acc = [],
  mood = 'happy',
  tuft = true,
  wave = false,
}: BirdProps) {
  return (
    <Svg width={size} height={size} viewBox="0 0 100 100">
      <Ellipse cx={50} cy={95} rx={24} ry={3.5} fill="rgba(0,0,0,0.08)" />
      <Path
        d="M42 86v7M58 86v7M38 93h8M54 93h8"
        stroke={C.beak}
        strokeWidth={3}
        strokeLinecap="round"
      />
      {tuft && <Path d="M48 22q-4-12 4-14q-2 6 3 6q-2 6-7 8z" fill={dark} />}
      <Ellipse cx={50} cy={56} rx={35} ry={33} fill={body} />
      <Ellipse cx={50} cy={68} rx={21} ry={19} fill={C.belly} />
      <Ellipse cx={16} cy={64} rx={8} ry={14} fill={dark} transform="rotate(18 16 64)" />
      {wave ? (
        <Ellipse cx={86} cy={46} rx={8} ry={15} fill={dark} transform="rotate(35 86 46)" />
      ) : (
        <Ellipse cx={84} cy={64} rx={8} ry={14} fill={dark} transform="rotate(-18 84 64)" />
      )}
      {mood === 'sleep' ? (
        <Path
          d="M36 50q4 4 8 0M56 50q4 4 8 0"
          stroke={C.ink}
          strokeWidth={2.6}
          fill="none"
          strokeLinecap="round"
        />
      ) : (
        <G>
          <Circle cx={40} cy={49} r={4.6} fill={C.ink} />
          <Circle cx={60} cy={49} r={4.6} fill={C.ink} />
          <Circle cx={41.6} cy={47.4} r={1.6} fill="#fff" />
          <Circle cx={61.6} cy={47.4} r={1.6} fill="#fff" />
        </G>
      )}
      <Circle cx={31} cy={58} r={4.5} fill={C.cheek} opacity={0.55} />
      <Circle cx={69} cy={58} r={4.5} fill={C.cheek} opacity={0.55} />
      <Path d="M45 56l5 6 5-6z" fill={C.beak} />

      {acc.includes('bow') && (
        <G transform="translate(64 22) rotate(18)">
          <Path d="M0 0l-10-7v14zM0 0l10-7v14z" fill={C.cheek} />
          <Circle r={3.2} fill="#ff6f8a" />
        </G>
      )}
      {acc.includes('glasses') && (
        <G fill="none" stroke={C.ink} strokeWidth={2}>
          <Circle cx={40} cy={49} r={8} />
          <Circle cx={60} cy={49} r={8} />
          <Path d="M48 49h4" />
        </G>
      )}
      {acc.includes('cap') && (
        <G>
          <Path d="M30 26l20-10 20 10-20 9z" fill={C.ink} />
          <Path d="M38 30v7q12 6 24 0v-7" fill="#3a3a3a" />
          <Path d="M70 26v12" stroke={C.sun} strokeWidth={2} />
          <Circle cx={70} cy={39} r={2.4} fill={C.sun} />
        </G>
      )}
      {acc.includes('bag') && (
        <G>
          <Rect x={78} y={52} width={16} height={22} rx={5} fill="#5B7CFA" />
          <Rect x={80} y={62} width={12} height={7} rx={2} fill="#7f9bff" />
          <Path d="M80 54q-6 2-9 12" stroke="#3d5bd6" strokeWidth={3} fill="none" />
        </G>
      )}
      {acc.includes('steth') && (
        <G>
          <Path d="M36 74q14 12 28 0" stroke="#555" strokeWidth={2.4} fill="none" />
          <Circle cx={64} cy={74} r={3.6} fill="#999" />
        </G>
      )}
      {acc.includes('headset') && (
        <G>
          <Path d="M22 50q0-34 28-34t28 34" stroke={C.ink} strokeWidth={3} fill="none" />
          <Rect x={17} y={46} width={9} height={14} rx={4} fill={C.ink} />
          <Rect x={74} y={46} width={9} height={14} rx={4} fill={C.ink} />
        </G>
      )}
    </Svg>
  );
}

type CharProps = Omit<BirdProps, 'body' | 'dark'>;

export const Coo = ({ acc = ['bow'], ...p }: CharProps) => (
  <Bird body={C.coral} dark={C.coralD} acc={acc} {...p} />
);
export const Bo = ({ acc = ['glasses'], ...p }: CharProps) => (
  <Bird body={C.teal} dark={C.tealD} acc={acc} {...p} />
);
export const Pip = (p: CharProps) => <Bird body={C.sun} dark={C.sunD} {...p} />;

export function Egg({
  size = 90,
  cracked = false,
  peek = false,
}: {
  size?: number;
  cracked?: boolean;
  peek?: boolean;
}) {
  return (
    <Svg width={size} height={size} viewBox="0 0 100 100">
      <Ellipse cx={50} cy={94} rx={22} ry={3.5} fill="rgba(0,0,0,0.08)" />
      <Path
        d="M50 8C28 8 18 46 18 62c0 18 14 30 32 30s32-12 32-30C82 46 72 8 50 8z"
        fill="#FFF4DD"
        stroke="#F1D9A8"
        strokeWidth={2}
      />
      <Circle cx={38} cy={40} r={4} fill="#F7D98C" />
      <Circle cx={62} cy={58} r={5} fill="#F7D98C" />
      <Circle cx={44} cy={74} r={3} fill="#F7D98C" />
      {cracked && (
        <Path
          d="M22 50l10 6 8-8 10 8 9-9 9 8 10-5"
          stroke="#d9b56f"
          strokeWidth={2.4}
          fill="none"
          strokeLinejoin="round"
        />
      )}
      {peek && (
        <G transform="translate(0 -6)">
          <Circle cx={43} cy={44} r={3.2} fill={C.ink} />
          <Circle cx={57} cy={44} r={3.2} fill={C.ink} />
          <Path d="M46 49l4 4 4-4z" fill={C.beak} />
        </G>
      )}
      <Path
        d="M30 26q6-10 14-12"
        stroke="#fff"
        strokeWidth={4}
        strokeLinecap="round"
        fill="none"
        opacity={0.8}
      />
    </Svg>
  );
}

export function Nest({ width = 220 }: { width?: number }) {
  return (
    <Svg width={width} height={width * 0.32} viewBox="0 0 220 70">
      <Path d="M10 18q100 70 200 0q-6 46-100 50Q16 64 10 18z" fill={C.twig} />
      <Path d="M10 18q100 46 200 0" stroke={C.twigD} strokeWidth={5} fill="none" strokeLinecap="round" />
      <G stroke={C.twigD} strokeWidth={2.4} strokeLinecap="round" opacity={0.7}>
        <Path d="M30 34l30 10M70 44l40 4M120 48l40-6M160 40l28-12M50 52l40 6M110 58l40-4" />
      </G>
      <G stroke="#D9A574" strokeWidth={2} strokeLinecap="round">
        <Path d="M40 40l24 6M130 50l30-6M90 60l26 0" />
      </G>
    </Svg>
  );
}

/** Pip as they look at each stage of the journey. */
export function StagePip({ stage, size = 30 }: { stage: StageId; size?: number }) {
  switch (stage) {
    case 'planning':
      return <Egg size={size} />;
    case 'pregnancy':
      return <Egg size={size} cracked />;
    case 'baby':
      return <Pip size={size} mood="sleep" tuft={false} />;
    case 'toddler':
      return <Pip size={size} />;
    case 'preschool':
      return <Pip size={size} acc={['bow']} />;
    case 'school':
      return <Pip size={size} acc={['bag']} />;
  }
}

/** The Coo logo mark: a small coral bird over a nest curve. */
export function Logo({ size = 30 }: { size?: number }) {
  return (
    <Svg width={size} height={size} viewBox="0 0 32 32">
      <Path d="M4 16q12 12 24 0q-2 10-12 11Q6 26 4 16z" fill="#FF5A4E" />
      <Circle cx={16} cy={11} r={6} fill="#FF5A4E" />
      <Circle cx={18} cy={10} r={1.4} fill="#fff" />
    </Svg>
  );
}
