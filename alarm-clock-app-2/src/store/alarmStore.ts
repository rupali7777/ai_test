import { create } from 'zustand';
import { Alarm, AlarmStore, AlarmFormData } from '../types/alarm.types';
import { storageService } from '../services/StorageService';
import { notificationService } from '../services/NotificationService';
import { generateAlarmId, sortAlarmsByTime } from '../utils/timeUtils';
import { DEFAULT_SOUNDS } from '../constants';

export const useAlarmStore = create<AlarmStore>((set, get) => ({
  alarms: [],
  selectedAlarmId: null,
  isLoading: true,

  /**
   * Load alarms from storage and schedule active ones
   */
  loadAlarms: async () => {
    try {
      set({ isLoading: true });
      
      // Initialize notifications
      await notificationService.initialize();
      
      // Load from storage
      const alarms = await storageService.loadAlarms();
      const sortedAlarms = sortAlarmsByTime(alarms);
      
      set({ alarms: sortedAlarms, isLoading: false });
      
      // Reschedule all active alarms
      for (const alarm of sortedAlarms) {
        if (alarm.isActive) {
          await notificationService.scheduleAlarm(alarm);
        }
      }
    } catch (error) {
      console.error('Error loading alarms:', error);
      set({ isLoading: false });
    }
  },

  /**
   * Add a new alarm
   */
  addAlarm: async (alarmData: AlarmFormData): Promise<Alarm> => {
    const now = Date.now();
    const newAlarm: Alarm = {
      ...alarmData,
      id: generateAlarmId(),
      createdAt: now,
      updatedAt: now,
    };

    try {
      // Schedule notification if active
      if (newAlarm.isActive) {
        await notificationService.scheduleAlarm(newAlarm);
      }

      // Update state and persist
      const currentAlarms = get().alarms;
      const updatedAlarms = sortAlarmsByTime([...currentAlarms, newAlarm]);
      
      set({ alarms: updatedAlarms });
      await storageService.saveAlarms(updatedAlarms);
      
      return newAlarm;
    } catch (error) {
      console.error('Error adding alarm:', error);
      throw error;
    }
  },

  /**
   * Update an existing alarm
   */
  updateAlarm: async (id: string, updates: Partial<AlarmFormData>) => {
    const { alarms } = get();
    const alarmIndex = alarms.findIndex((a) => a.id === id);
    
    if (alarmIndex === -1) {
      console.warn(`Alarm not found: ${id}`);
      return;
    }

    try {
      const updatedAlarm: Alarm = {
        ...alarms[alarmIndex],
        ...updates,
        updatedAt: Date.now(),
      };

      // Update notification
      if (updatedAlarm.isActive) {
        await notificationService.scheduleAlarm(updatedAlarm);
      } else {
        await notificationService.cancelAlarm(id);
      }

      // Update state and persist
      const updatedAlarms = [...alarms];
      updatedAlarms[alarmIndex] = updatedAlarm;
      const sortedAlarms = sortAlarmsByTime(updatedAlarms);
      
      set({ alarms: sortedAlarms });
      await storageService.saveAlarms(sortedAlarms);
    } catch (error) {
      console.error('Error updating alarm:', error);
      throw error;
    }
  },

  /**
   * Delete an alarm
   */
  deleteAlarm: async (id: string) => {
    try {
      // Cancel notification
      await notificationService.cancelAlarm(id);

      // Update state and persist
      const { alarms } = get();
      const filteredAlarms = alarms.filter((a) => a.id !== id);
      
      set({ alarms: filteredAlarms, selectedAlarmId: null });
      await storageService.saveAlarms(filteredAlarms);
    } catch (error) {
      console.error('Error deleting alarm:', error);
      throw error;
    }
  },

  /**
   * Toggle alarm active state
   */
  toggleAlarm: async (id: string) => {
    const { alarms } = get();
    const alarm = alarms.find((a) => a.id === id);
    
    if (!alarm) {
      console.warn(`Alarm not found: ${id}`);
      return;
    }

    try {
      const updatedAlarm: Alarm = {
        ...alarm,
        isActive: !alarm.isActive,
        updatedAt: Date.now(),
      };

      // Update notification
      if (updatedAlarm.isActive) {
        await notificationService.scheduleAlarm(updatedAlarm);
      } else {
        await notificationService.cancelAlarm(id);
      }

      // Update state and persist
      const updatedAlarms = alarms.map((a) => (a.id === id ? updatedAlarm : a));
      
      set({ alarms: updatedAlarms });
      await storageService.saveAlarms(updatedAlarms);
    } catch (error) {
      console.error('Error toggling alarm:', error);
      throw error;
    }
  },

  /**
   * Set selected alarm for editing
   */
  setSelectedAlarm: (id: string | null) => {
    set({ selectedAlarmId: id });
  },

  /**
   * Get alarm by ID
   */
  getAlarmById: (id: string): Alarm | undefined => {
    return get().alarms.find((a) => a.id === id);
  },
}));

/**
 * Create default alarm form data
 */
export const createDefaultAlarmData = (): AlarmFormData => {
  const now = new Date();
  return {
    time: {
      hour: now.getHours(),
      minute: now.getMinutes(),
    },
    label: '',
    isActive: true,
    repeat: {
      type: 'once',
    },
    sound: DEFAULT_SOUNDS[0],
    vibrate: true,
    snoozeEnabled: true,
    snoozeDuration: 5,
  };
};

/**
 * Handle snooze action (can be called from background)
 */
export const handleSnoozeAction = async (alarmId: string): Promise<void> => {
  try {
    const alarm = await storageService.getAlarm(alarmId);
    if (alarm && alarm.snoozeEnabled) {
      await notificationService.scheduleSnooze(alarm, alarm.snoozeDuration);
    }
  } catch (error) {
    console.error('Error handling snooze:', error);
  }
};

/**
 * Handle dismiss action (can be called from background)
 */
export const handleDismissAction = async (alarmId: string): Promise<void> => {
  try {
    const alarm = await storageService.getAlarm(alarmId);
    if (alarm && alarm.repeat.type !== 'once') {
      // Reschedule for next occurrence
      await notificationService.scheduleAlarm(alarm);
    }
  } catch (error) {
    console.error('Error handling dismiss:', error);
  }
};
