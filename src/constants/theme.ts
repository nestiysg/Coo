/** Coo design tokens: warm, Airbnb-style neutrals with Coo coral as the brand colour. */
export const colors = {
  brand: '#FF5A4E',
  brandDark: '#E8434F',
  brandSoft: '#FFF1EF',
  sun: '#FFC845',
  sunSoft: '#FFF2CC',
  teal: '#2A9E8F',
  tealSoft: '#E8F7F4',
  lilacSoft: '#E7E9FF',
  peachSoft: '#FFE3DC',
  cream: '#FFF6EE',
  ink: '#222222',
  muted: '#717171',
  line: '#EBEBEB',
  soft: '#F7F7F7',
  white: '#FFFFFF',
  danger: '#D93B3B',
} as const;

export const fonts = {
  regular: 'PlusJakartaSans_400Regular',
  medium: 'PlusJakartaSans_500Medium',
  semibold: 'PlusJakartaSans_600SemiBold',
  bold: 'PlusJakartaSans_700Bold',
  extrabold: 'PlusJakartaSans_800ExtraBold',
} as const;

export const radius = { sm: 10, md: 16, lg: 24, pill: 999 } as const;

export const space = { xs: 4, sm: 8, md: 16, lg: 24, xl: 32 } as const;

export const shadow = {
  card: {
    shadowColor: '#000',
    shadowOpacity: 0.12,
    shadowRadius: 12,
    shadowOffset: { width: 0, height: 3 },
    elevation: 4,
  },
} as const;
