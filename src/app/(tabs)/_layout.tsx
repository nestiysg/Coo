import { Tabs } from 'expo-router/tabs';
import { Platform, type ColorValue } from 'react-native';

import { Icon, type IconName } from '@/components/icons';
import { colors, fonts } from '@/constants/theme';

const tab = (title: string, icon: IconName) => ({
  title,
  tabBarIcon: ({ color }: { color: ColorValue }) => (
    <Icon name={icon} color={typeof color === 'string' ? color : colors.muted} size={24} />
  ),
});

export default function TabsLayout() {
  return (
    <Tabs
      screenOptions={{
        headerShown: false,
        tabBarActiveTintColor: colors.brand,
        tabBarInactiveTintColor: colors.muted,
        tabBarLabelStyle: { fontFamily: fonts.semibold, fontSize: 11 },
        tabBarStyle: {
          borderTopColor: colors.line,
          backgroundColor: colors.white,
          // Native tab bars size themselves around the safe area; the web one needs room for labels.
          ...(Platform.OS === 'web' ? { height: 64, paddingTop: 6, paddingBottom: 8 } : null),
        },
        sceneStyle: { backgroundColor: colors.white },
      }}>
      <Tabs.Screen name="index" options={tab('Journey', 'journey')} />
      <Tabs.Screen name="vault" options={tab('Vault', 'vault')} />
      <Tabs.Screen name="calendar" options={tab('Calendar', 'calendar')} />
      <Tabs.Screen name="family" options={tab('Family', 'family')} />
    </Tabs>
  );
}
