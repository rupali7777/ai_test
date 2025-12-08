import { 
  AlarmTime, 
  RepeatConfig, 
  DayOfWeek,
  Alarm 
} from '../types/alarm.types';
import { DAY_LABELS, DAY_FULL_LABELS, WEEKDAYS, WEEKENDS } from '../constants';

/**
 * Format time to display string (e.g., "07:30 AM")
 * Time Complexity: O(1)
 */
export const formatTime = (time: AlarmTime, use24Hour = false): string => {
  const { hour, minute } = time;
  
  if (use24Hour) {
    return `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`;
  }
  
  const period = hour >= 12 ? 'PM' : 'AM';
  const displayHour = hour % 12 || 12;
  return `${displayHour}:${minute.toString().padStart(2, '0')} ${period}`;
};

/**
 * Format time parts separately for custom rendering
 * Time Complexity: O(1)
 */
export const formatTimeParts = (time: AlarmTime, use24Hour = false) => {
  const { hour, minute } = time;
  
  if (use24Hour) {
    return {
      hour: hour.toString().padStart(2, '0'),
      minute: minute.toString().padStart(2, '0'),
      period: null,
    };
  }
  
  return {
    hour: (hour % 12 || 12).toString(),
    minute: minute.toString().padStart(2, '0'),
    period: hour >= 12 ? 'PM' : 'AM',
  };
};

/**
 * Get next alarm occurrence as Date
 * Time Complexity: O(7) worst case for weekly repeats
 */
export const getNextAlarmDate = (alarm: Alarm): Date | null => {
  if (!alarm.isActive) return null;
  
  const now = new Date();
  const { hour, minute } = alarm.time;
  const { type, customDays } = alarm.repeat;
  
  // Get days to check based on repeat type
  const daysToCheck = getDaysToCheck(type, customDays);
  
  // If one-time alarm, just return today or tomorrow
  if (type === 'once') {
    const alarmDate = new Date();
    alarmDate.setHours(hour, minute, 0, 0);
    
    // If time has passed today, set for tomorrow
    if (alarmDate <= now) {
      alarmDate.setDate(alarmDate.getDate() + 1);
    }
    
    return alarmDate;
  }
  
  // For repeating alarms, find the next valid day
  const currentDay = now.getDay() as DayOfWeek;
  
  // Check next 7 days to find the nearest occurrence
  for (let offset = 0; offset < 7; offset++) {
    const checkDay = ((currentDay + offset) % 7) as DayOfWeek;
    
    if (daysToCheck.includes(checkDay)) {
      const alarmDate = new Date();
      alarmDate.setDate(alarmDate.getDate() + offset);
      alarmDate.setHours(hour, minute, 0, 0);
      
      // If it's today but time has passed, continue to next occurrence
      if (alarmDate > now) {
        return alarmDate;
      }
    }
  }
  
  // If we're here for a repeating alarm, get the first occurrence next week
  for (let offset = 0; offset < 7; offset++) {
    const checkDay = ((currentDay + offset) % 7) as DayOfWeek;
    
    if (daysToCheck.includes(checkDay)) {
      const alarmDate = new Date();
      alarmDate.setDate(alarmDate.getDate() + offset + 7);
      alarmDate.setHours(hour, minute, 0, 0);
      return alarmDate;
    }
  }
  
  return null;
};

/**
 * Get days array based on repeat type
 * Time Complexity: O(1)
 */
const getDaysToCheck = (
  type: RepeatConfig['type'], 
  customDays?: DayOfWeek[]
): DayOfWeek[] => {
  switch (type) {
    case 'daily':
      return [0, 1, 2, 3, 4, 5, 6];
    case 'weekdays':
      return WEEKDAYS;
    case 'weekends':
      return WEEKENDS;
    case 'custom':
      return customDays ?? [];
    case 'once':
    default:
      return [0, 1, 2, 3, 4, 5, 6]; // All days for one-time (will use next available)
  }
};

/**
 * Format repeat config to human-readable string
 * Time Complexity: O(n) where n is number of custom days
 */
export const formatRepeatLabel = (repeat: RepeatConfig): string => {
  const { type, customDays } = repeat;
  
  switch (type) {
    case 'once':
      return 'Once';
    case 'daily':
      return 'Every day';
    case 'weekdays':
      return 'Weekdays';
    case 'weekends':
      return 'Weekends';
    case 'custom':
      if (!customDays || customDays.length === 0) {
        return 'Never';
      }
      if (customDays.length === 7) {
        return 'Every day';
      }
      // Sort days starting from Monday for better readability
      const sortedDays = [...customDays].sort((a, b) => {
        // Convert Sunday (0) to 7 for sorting
        const aVal = a === 0 ? 7 : a;
        const bVal = b === 0 ? 7 : b;
        return aVal - bVal;
      });
      return sortedDays.map(day => DAY_LABELS[day]).join(', ');
    default:
      return '';
  }
};

/**
 * Get time until next alarm in human-readable format
 * Time Complexity: O(1)
 */
export const getTimeUntilAlarm = (alarmDate: Date | null): string => {
  if (!alarmDate) return '';
  
  const now = new Date();
  const diff = alarmDate.getTime() - now.getTime();
  
  if (diff < 0) return '';
  
  const minutes = Math.floor(diff / (1000 * 60));
  const hours = Math.floor(minutes / 60);
  const days = Math.floor(hours / 24);
  
  const remainingHours = hours % 24;
  const remainingMinutes = minutes % 60;
  
  const parts: string[] = [];
  
  if (days > 0) {
    parts.push(`${days}d`);
  }
  if (remainingHours > 0) {
    parts.push(`${remainingHours}h`);
  }
  if (remainingMinutes > 0 || parts.length === 0) {
    parts.push(`${remainingMinutes}m`);
  }
  
  return `Alarm in ${parts.join(' ')}`;
};

/**
 * Sort alarms by time
 * Time Complexity: O(n log n)
 */
export const sortAlarmsByTime = (alarms: Alarm[]): Alarm[] => {
  return [...alarms].sort((a, b) => {
    const aMinutes = a.time.hour * 60 + a.time.minute;
    const bMinutes = b.time.hour * 60 + b.time.minute;
    return aMinutes - bMinutes;
  });
};

/**
 * Sort alarms by next occurrence
 * Time Complexity: O(n log n)
 */
export const sortAlarmsByNextOccurrence = (alarms: Alarm[]): Alarm[] => {
  return [...alarms].sort((a, b) => {
    const aDate = getNextAlarmDate(a);
    const bDate = getNextAlarmDate(b);
    
    // Active alarms first, then by time
    if (!aDate && !bDate) return 0;
    if (!aDate) return 1;
    if (!bDate) return -1;
    
    return aDate.getTime() - bDate.getTime();
  });
};

/**
 * Check if alarm is set for today
 * Time Complexity: O(1)
 */
export const isAlarmToday = (alarm: Alarm): boolean => {
  const nextDate = getNextAlarmDate(alarm);
  if (!nextDate) return false;
  
  const today = new Date();
  return (
    nextDate.getDate() === today.getDate() &&
    nextDate.getMonth() === today.getMonth() &&
    nextDate.getFullYear() === today.getFullYear()
  );
};

/**
 * Get day name from date
 * Time Complexity: O(1)
 */
export const getDayName = (date: Date, full = false): string => {
  const day = date.getDay();
  return full ? DAY_FULL_LABELS[day] : DAY_LABELS[day];
};

/**
 * Compare two alarm times
 * Time Complexity: O(1)
 */
export const compareAlarmTimes = (a: AlarmTime, b: AlarmTime): number => {
  const aMinutes = a.hour * 60 + a.minute;
  const bMinutes = b.hour * 60 + b.minute;
  return aMinutes - bMinutes;
};

/**
 * Check if two repeat configs are equal
 * Time Complexity: O(n) where n is number of custom days
 */
export const areRepeatConfigsEqual = (a: RepeatConfig, b: RepeatConfig): boolean => {
  if (a.type !== b.type) return false;
  
  if (a.type === 'custom' && b.type === 'custom') {
    const aDays = a.customDays ?? [];
    const bDays = b.customDays ?? [];
    
    if (aDays.length !== bDays.length) return false;
    
    const aSet = new Set(aDays);
    return bDays.every(day => aSet.has(day));
  }
  
  return true;
};

/**
 * Generate a unique ID for alarms
 * Time Complexity: O(1)
 */
export const generateAlarmId = (): string => {
  return `alarm_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
};

/**
 * Get snooze time (current time + snooze duration)
 * Time Complexity: O(1)
 */
export const getSnoozeTime = (snoozeDurationMinutes: number): Date => {
  const snoozeDate = new Date();
  snoozeDate.setMinutes(snoozeDate.getMinutes() + snoozeDurationMinutes);
  return snoozeDate;
};
