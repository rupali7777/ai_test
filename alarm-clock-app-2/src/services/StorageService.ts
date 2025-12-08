import AsyncStorage from '@react-native-async-storage/async-storage';
import { Alarm, AlarmSound } from '../types/alarm.types';
import { STORAGE_KEYS } from '../constants';

class StorageService {
  private static instance: StorageService;

  private constructor() {}

  static getInstance(): StorageService {
    if (!StorageService.instance) {
      StorageService.instance = new StorageService();
    }
    return StorageService.instance;
  }

  /**
   * Save all alarms to storage
   * Time Complexity: O(n) where n is number of alarms (serialization)
   */
  async saveAlarms(alarms: Alarm[]): Promise<boolean> {
    try {
      const jsonValue = JSON.stringify(alarms);
      await AsyncStorage.setItem(STORAGE_KEYS.ALARMS, jsonValue);
      return true;
    } catch (error) {
      console.error('Error saving alarms:', error);
      return false;
    }
  }

  /**
   * Load all alarms from storage
   * Time Complexity: O(n) where n is number of alarms (deserialization)
   */
  async loadAlarms(): Promise<Alarm[]> {
    try {
      const jsonValue = await AsyncStorage.getItem(STORAGE_KEYS.ALARMS);
      if (jsonValue === null) {
        return [];
      }
      return JSON.parse(jsonValue) as Alarm[];
    } catch (error) {
      console.error('Error loading alarms:', error);
      return [];
    }
  }

  /**
   * Save a single alarm (upsert)
   * Time Complexity: O(n) for finding + O(n) for saving
   */
  async saveAlarm(alarm: Alarm): Promise<boolean> {
    try {
      const alarms = await this.loadAlarms();
      const index = alarms.findIndex((a) => a.id === alarm.id);
      
      if (index !== -1) {
        alarms[index] = alarm;
      } else {
        alarms.push(alarm);
      }
      
      return await this.saveAlarms(alarms);
    } catch (error) {
      console.error('Error saving alarm:', error);
      return false;
    }
  }

  /**
   * Delete an alarm by ID
   * Time Complexity: O(n) for filter + O(n) for saving
   */
  async deleteAlarm(alarmId: string): Promise<boolean> {
    try {
      const alarms = await this.loadAlarms();
      const filteredAlarms = alarms.filter((a) => a.id !== alarmId);
      return await this.saveAlarms(filteredAlarms);
    } catch (error) {
      console.error('Error deleting alarm:', error);
      return false;
    }
  }

  /**
   * Get a single alarm by ID
   * Time Complexity: O(n) for find
   */
  async getAlarm(alarmId: string): Promise<Alarm | null> {
    try {
      const alarms = await this.loadAlarms();
      return alarms.find((a) => a.id === alarmId) ?? null;
    } catch (error) {
      console.error('Error getting alarm:', error);
      return null;
    }
  }

  /**
   * Clear all alarms
   */
  async clearAllAlarms(): Promise<boolean> {
    try {
      await AsyncStorage.removeItem(STORAGE_KEYS.ALARMS);
      return true;
    } catch (error) {
      console.error('Error clearing alarms:', error);
      return false;
    }
  }

  /**
   * Save custom sounds
   */
  async saveCustomSounds(sounds: AlarmSound[]): Promise<boolean> {
    try {
      const jsonValue = JSON.stringify(sounds);
      await AsyncStorage.setItem(STORAGE_KEYS.CUSTOM_SOUNDS, jsonValue);
      return true;
    } catch (error) {
      console.error('Error saving custom sounds:', error);
      return false;
    }
  }

  /**
   * Load custom sounds
   */
  async loadCustomSounds(): Promise<AlarmSound[]> {
    try {
      const jsonValue = await AsyncStorage.getItem(STORAGE_KEYS.CUSTOM_SOUNDS);
      if (jsonValue === null) {
        return [];
      }
      return JSON.parse(jsonValue) as AlarmSound[];
    } catch (error) {
      console.error('Error loading custom sounds:', error);
      return [];
    }
  }

  /**
   * Save app settings
   */
  async saveSettings(settings: Record<string, unknown>): Promise<boolean> {
    try {
      const jsonValue = JSON.stringify(settings);
      await AsyncStorage.setItem(STORAGE_KEYS.SETTINGS, jsonValue);
      return true;
    } catch (error) {
      console.error('Error saving settings:', error);
      return false;
    }
  }

  /**
   * Load app settings
   */
  async loadSettings(): Promise<Record<string, unknown> | null> {
    try {
      const jsonValue = await AsyncStorage.getItem(STORAGE_KEYS.SETTINGS);
      if (jsonValue === null) {
        return null;
      }
      return JSON.parse(jsonValue);
    } catch (error) {
      console.error('Error loading settings:', error);
      return null;
    }
  }

  /**
   * Batch update multiple alarms efficiently
   * Time Complexity: O(n*m) where n is stored alarms and m is updates
   * Space Complexity: O(n)
   */
  async batchUpdateAlarms(
    updates: Array<{ id: string; changes: Partial<Alarm> }>
  ): Promise<boolean> {
    try {
      const alarms = await this.loadAlarms();
      
      // Create a map for O(1) lookup
      const alarmMap = new Map(alarms.map((a) => [a.id, a]));
      
      // Apply updates
      for (const { id, changes } of updates) {
        const alarm = alarmMap.get(id);
        if (alarm) {
          alarmMap.set(id, { ...alarm, ...changes, updatedAt: Date.now() });
        }
      }
      
      return await this.saveAlarms(Array.from(alarmMap.values()));
    } catch (error) {
      console.error('Error batch updating alarms:', error);
      return false;
    }
  }
}

export const storageService = StorageService.getInstance();
export default StorageService;
