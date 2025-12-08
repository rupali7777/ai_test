// Core type definitions for the Alarm Clock App

export type DayOfWeek = 0 | 1 | 2 | 3 | 4 | 5 | 6; // Sunday = 0, Saturday = 6

export type RepeatType = 
  | 'once'
  | 'daily'
  | 'weekdays'
  | 'weekends'
  | 'custom';

export interface RepeatConfig {
  type: RepeatType;
  customDays?: DayOfWeek[]; // Used when type is 'custom'
}

export interface Alarm {
  id: string;
  time: AlarmTime;
  label: string;
  isActive: boolean;
  repeat: RepeatConfig;
  sound: AlarmSound;
  vibrate: boolean;
  snoozeEnabled: boolean;
  snoozeDuration: number; // in minutes
  createdAt: number;
  updatedAt: number;
}

export interface AlarmTime {
  hour: number;   // 0-23
  minute: number; // 0-59
}

export interface AlarmSound {
  id: string;
  name: string;
  uri: string;
  isCustom: boolean;
}

export type AlarmFormData = Omit<Alarm, 'id' | 'createdAt' | 'updatedAt'>;

// Notification related types
export interface AlarmNotificationData {
  alarmId: string;
  type: 'alarm' | 'snooze';
}

// Store types
export interface AlarmStore {
  alarms: Alarm[];
  selectedAlarmId: string | null;
  isLoading: boolean;
  
  // Actions
  loadAlarms: () => Promise<void>;
  addAlarm: (alarm: AlarmFormData) => Promise<Alarm>;
  updateAlarm: (id: string, updates: Partial<AlarmFormData>) => Promise<void>;
  deleteAlarm: (id: string) => Promise<void>;
  toggleAlarm: (id: string) => Promise<void>;
  setSelectedAlarm: (id: string | null) => void;
  getAlarmById: (id: string) => Alarm | undefined;
}

// UI Component Props
export interface AlarmCardProps {
  alarm: Alarm;
  onPress: () => void;
  onToggle: () => void;
  onDelete: () => void;
}

export interface TimePickerProps {
  value: AlarmTime;
  onChange: (time: AlarmTime) => void;
}

export interface RepeatSelectorProps {
  value: RepeatConfig;
  onChange: (config: RepeatConfig) => void;
}

export interface SoundPickerProps {
  value: AlarmSound;
  onChange: (sound: AlarmSound) => void;
}

// Utility types
export type DeepPartial<T> = {
  [P in keyof T]?: T[P] extends object ? DeepPartial<T[P]> : T[P];
};
