import Svg, { Circle, Path, Rect } from 'react-native-svg';

export type IconName =
  | 'journey'
  | 'vault'
  | 'calendar'
  | 'family'
  | 'back'
  | 'check'
  | 'chevron'
  | 'plus'
  | 'shield'
  | 'close'
  | 'trash'
  | 'info'
  | 'alert';

interface Props {
  name: IconName;
  size?: number;
  color?: string;
  strokeWidth?: number;
}

export function Icon({ name, size = 24, color = '#222', strokeWidth = 1.8 }: Props) {
  const common = {
    stroke: color,
    strokeWidth,
    fill: 'none',
    strokeLinecap: 'round' as const,
    strokeLinejoin: 'round' as const,
  };
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24">
      {name === 'journey' && (
        <>
          <Path d="M4 19c4 0 4-6 8-6s4 6 8 6" {...common} />
          <Circle cx={12} cy={7} r={3} {...common} />
        </>
      )}
      {name === 'vault' && (
        <>
          <Rect x={4} y={5} width={16} height={15} rx={3} {...common} />
          <Path d="M4 10h16M10 14h4" {...common} />
        </>
      )}
      {name === 'calendar' && (
        <>
          <Rect x={4} y={5} width={16} height={15} rx={3} {...common} />
          <Path d="M4 10h16M9 3v4M15 3v4" {...common} />
        </>
      )}
      {name === 'family' && (
        <>
          <Circle cx={9} cy={8} r={3} {...common} />
          <Circle cx={17} cy={10} r={2.4} {...common} />
          <Path d="M3 20c0-4 3-6 6-6s6 2 6 6M14 20c0-3 1.6-5 4-5s3 2 3 5" {...common} />
        </>
      )}
      {name === 'back' && <Path d="M15 5l-7 7 7 7" {...common} />}
      {name === 'check' && <Path d="M5 12l5 5 9-10" {...common} />}
      {name === 'chevron' && <Path d="M9 5l7 7-7 7" {...common} />}
      {name === 'plus' && <Path d="M12 5v14M5 12h14" {...common} />}
      {name === 'close' && <Path d="M6 6l12 12M18 6L6 18" {...common} />}
      {name === 'trash' && <Path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13" {...common} />}
      {name === 'shield' && (
        <>
          <Path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z" {...common} />
          <Path d="M8.5 12l2.5 2.5 4.5-5" {...common} />
        </>
      )}
      {name === 'info' && (
        <>
          <Circle cx={12} cy={12} r={9} {...common} />
          <Path d="M12 11v6M12 7.5v.01" {...common} />
        </>
      )}
      {name === 'alert' && (
        <>
          <Path d="M12 3l10 18H2z" {...common} />
          <Path d="M12 10v5M12 18v.01" {...common} />
        </>
      )}
    </Svg>
  );
}
