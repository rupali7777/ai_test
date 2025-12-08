import { AlarmSound, DayOfWeek } from '../types/alarm.types';
import { Platform } from 'react-native';

// Day labels - optimized for quick lookup using array index
export const DAY_LABELS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'] as const;
export const DAY_FULL_LABELS = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'
] as const;

// Predefined alarm sounds
export const DEFAULT_SOUNDS: AlarmSound[] = [
  {
    id: 'default',
    name: 'Default',
    uri: Platform.select({
      ios: 'default',
      android: 'default',
    }) ?? 'default',
    isCustom: false,
  },
  {
    id: 'gentle',
    name: 'Gentle Wake',
    uri: 'gentle_wake',
    isCustom: false,
  },
  {
    id: 'morning',
    name: 'Morning Rise',
    uri: 'morning_rise',
    isCustom: false,
  },
  {
    id: 'classic',
    name: 'Classic Alarm',
    uri: 'classic_alarm',
    isCustom: false,
  },
  {
    id: 'birds',
    name: 'Birds Chirping',
    uri: 'birds_chirping',
    isCustom: false,
  },
  {
    id: 'ocean',
    name: 'Ocean Waves',
    uri: 'ocean_waves',
    isCustom: false,
  },
];

// Preset repeat configurations for quick selection
export const REPEAT_PRESETS = [
  { type: 'once', label: 'Once' },
  { type: 'daily', label: 'Every day' },
  { type: 'weekdays', label: 'Weekdays' },
  { type: 'weekends', label: 'Weekends' },
  { type: 'custom', label: 'Custom' },
] as const;

// Weekday indices (Mon-Fri)
export const WEEKDAYS: DayOfWeek[] = [1, 2, 3, 4, 5];

// Weekend indices (Sat-Sun)
export const WEEKENDS: DayOfWeek[] = [0, 6];

// Snooze duration options (in minutes)
export const SNOOZE_DURATIONS = [1, 5, 10, 15, 20, 30] as const;

// Theme colors - Native iOS/Android inspired
export const COLORS = {
  // Primary colors
  primary: '#007AFF',
  primaryDark: '#0056CC',
  primaryLight: '#4DA3FF',
  
  // Background colors
  background: '#000000',
  backgroundSecondary: '#1C1C1E',
  backgroundTertiary: '#2C2C2E',
  card: '#1C1C1E',
  cardElevated: '#2C2C2E',
  
  // Text colors
  textPrimary: '#FFFFFF',
  textSecondary: '#8E8E93',
  textTertiary: '#636366',
  
  // Accent colors
  success: '#34C759',
  warning: '#FF9500',
  error: '#FF3B30',
  
  // Switch colors
  switchTrackOn: '#34C759',
  switchTrackOff: '#39393D',
  switchThumb: '#FFFFFF',
  
  // Border/separator
  separator: '#38383A',
  border: '#3A3A3C',
  
  // Overlay
  overlay: 'rgba(0, 0, 0, 0.5)',
  
  // Gradient
  gradientStart: '#1C1C1E',
  gradientEnd: '#000000',
} as const;

// Typography scale
export const TYPOGRAPHY = {
  // Time display (large)
  timeDisplay: {
    fontSize: 80,
    fontWeight: '200' as const,
    letterSpacing: -2,
  },
  // Section headers
  header: {
    fontSize: 34,
    fontWeight: '700' as const,
    letterSpacing: 0.4,
  },
  // Card title
  title: {
    fontSize: 17,
    fontWeight: '600' as const,
    letterSpacing: -0.4,
  },
  // Body text
  body: {
    fontSize: 17,
    fontWeight: '400' as const,
    letterSpacing: -0.4,
  },
  // Caption/secondary text
  caption: {
    fontSize: 13,
    fontWeight: '400' as const,
    letterSpacing: -0.1,
  },
  // Small labels
  label: {
    fontSize: 11,
    fontWeight: '500' as const,
    letterSpacing: 0.1,
  },
} as const;

// Spacing scale (4px base unit)
export const SPACING = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
} as const;

// Border radius scale
export const BORDER_RADIUS = {
  sm: 8,
  md: 12,
  lg: 16,
  xl: 20,
  full: 9999,
} as const;

// Animation durations
export const ANIMATION = {
  fast: 150,
  normal: 250,
  slow: 400,
} as const;

// Storage keys
export const STORAGE_KEYS = {
  ALARMS: '@alarm_clock/alarms',
  SETTINGS: '@alarm_clock/settings',
  CUSTOM_SOUNDS: '@alarm_clock/custom_sounds',
} as const;

// Notification channel IDs
export const NOTIFICATION_CHANNELS = {
  ALARM: 'alarm-channel',
  SNOOZE: 'snooze-channel',
} as const;
