import notifee, {
  AndroidImportance,
  AndroidVisibility,
  AndroidCategory,
  TriggerType,
  TimestampTrigger,
  EventType,
  Event,
  Notification,
  AuthorizationStatus,
} from '@notifee/react-native';
import { Platform, PermissionsAndroid } from 'react-native';
import { Alarm, AlarmNotificationData } from '../types/alarm.types';
import { NOTIFICATION_CHANNELS, COLORS } from '../constants';
import { getNextAlarmDate, formatTime, getSnoozeTime } from '../utils/timeUtils';

class NotificationService {
  private static instance: NotificationService;
  private isInitialized = false;

  private constructor() {}

  static getInstance(): NotificationService {
    if (!NotificationService.instance) {
      NotificationService.instance = new NotificationService();
    }
    return NotificationService.instance;
  }

  /**
   * Initialize notification channels and request permissions
   */
  async initialize(): Promise<boolean> {
    if (this.isInitialized) return true;

    try {
      // Request permissions
      const hasPermission = await this.requestPermissions();
      if (!hasPermission) {
        console.warn('Notification permissions not granted');
        return false;
      }

      // Create notification channels for Android
      if (Platform.OS === 'android') {
        await this.createNotificationChannels();
      }

      this.isInitialized = true;
      return true;
    } catch (error) {
      console.error('Failed to initialize notifications:', error);
      return false;
    }
  }

  /**
   * Request notification permissions
   */
  private async requestPermissions(): Promise<boolean> {
    try {
      // Request notification permission
      const settings = await notifee.requestPermission();
      
      if (settings.authorizationStatus < AuthorizationStatus.AUTHORIZED) {
        return false;
      }

      // For Android 12+, request exact alarm permission
      if (Platform.OS === 'android' && Platform.Version >= 31) {
        const alarmPermission = await notifee.getNotificationSettings();
        
        if (!alarmPermission.android?.alarm) {
          await notifee.openAlarmPermissionSettings();
        }
      }

      // Request POST_NOTIFICATIONS permission for Android 13+
      if (Platform.OS === 'android' && Platform.Version >= 33) {
        await PermissionsAndroid.request(
          PermissionsAndroid.PERMISSIONS.POST_NOTIFICATIONS
        );
      }

      return true;
    } catch (error) {
      console.error('Error requesting permissions:', error);
      return false;
    }
  }

  /**
   * Create notification channels for Android
   */
  private async createNotificationChannels(): Promise<void> {
    // Main alarm channel - high priority for lock screen
    await notifee.createChannel({
      id: NOTIFICATION_CHANNELS.ALARM,
      name: 'Alarms',
      description: 'Alarm notifications',
      importance: AndroidImportance.HIGH,
      visibility: AndroidVisibility.PUBLIC,
      sound: 'default',
      vibration: true,
      vibrationPattern: [300, 500, 300, 500],
      lights: true,
      lightColor: COLORS.primary,
      bypassDnd: true,
    });

    // Snooze channel
    await notifee.createChannel({
      id: NOTIFICATION_CHANNELS.SNOOZE,
      name: 'Snoozed Alarms',
      description: 'Snoozed alarm notifications',
      importance: AndroidImportance.HIGH,
      visibility: AndroidVisibility.PUBLIC,
      sound: 'default',
      vibration: true,
      bypassDnd: true,
    });
  }

  /**
   * Schedule an alarm notification
   */
  async scheduleAlarm(alarm: Alarm): Promise<string | null> {
    if (!alarm.isActive) return null;

    const alarmDate = getNextAlarmDate(alarm);
    if (!alarmDate) return null;

    try {
      // Cancel any existing notification for this alarm
      await this.cancelAlarm(alarm.id);

      const trigger: TimestampTrigger = {
        type: TriggerType.TIMESTAMP,
        timestamp: alarmDate.getTime(),
        alarmManager: {
          allowWhileIdle: true,
        },
      };

      const notificationData: AlarmNotificationData = {
        alarmId: alarm.id,
        type: 'alarm',
      };

      const notificationId = await notifee.createTriggerNotification(
        {
          id: `alarm_${alarm.id}`,
          title: alarm.label || 'Alarm',
          body: formatTime(alarm.time),
          data: notificationData as unknown as Record<string, string>,
          android: {
            channelId: NOTIFICATION_CHANNELS.ALARM,
            importance: AndroidImportance.HIGH,
            visibility: AndroidVisibility.PUBLIC,
            category: AndroidCategory.ALARM,
            fullScreenAction: {
              id: 'default',
            },
            pressAction: {
              id: 'default',
            },
            actions: [
              {
                title: 'Dismiss',
                pressAction: { id: 'dismiss' },
              },
              ...(alarm.snoozeEnabled
                ? [
                    {
                      title: `Snooze (${alarm.snoozeDuration}m)`,
                      pressAction: { id: 'snooze' },
                    },
                  ]
                : []),
            ],
            sound: alarm.sound.uri,
            vibrationPattern: alarm.vibrate ? [300, 500, 300, 500] : undefined,
            loopSound: true,
            ongoing: true,
            autoCancel: false,
          },
          ios: {
            sound: alarm.sound.uri,
            critical: true,
            criticalVolume: 1.0,
            interruptionLevel: 'timeSensitive',
            categoryId: 'alarm',
          },
        },
        trigger
      );

      console.log(`Alarm scheduled: ${alarm.id} for ${alarmDate.toISOString()}`);
      return notificationId;
    } catch (error) {
      console.error('Failed to schedule alarm:', error);
      return null;
    }
  }

  /**
   * Schedule a snooze notification
   */
  async scheduleSnooze(
    alarm: Alarm,
    snoozeDuration: number
  ): Promise<string | null> {
    const snoozeDate = getSnoozeTime(snoozeDuration);

    try {
      const trigger: TimestampTrigger = {
        type: TriggerType.TIMESTAMP,
        timestamp: snoozeDate.getTime(),
        alarmManager: {
          allowWhileIdle: true,
        },
      };

      const notificationData: AlarmNotificationData = {
        alarmId: alarm.id,
        type: 'snooze',
      };

      const notificationId = await notifee.createTriggerNotification(
        {
          id: `snooze_${alarm.id}`,
          title: `${alarm.label || 'Alarm'} (Snoozed)`,
          body: `Snoozed for ${snoozeDuration} minutes`,
          data: notificationData as unknown as Record<string, string>,
          android: {
            channelId: NOTIFICATION_CHANNELS.SNOOZE,
            importance: AndroidImportance.HIGH,
            visibility: AndroidVisibility.PUBLIC,
            category: AndroidCategory.ALARM,
            fullScreenAction: {
              id: 'default',
            },
            pressAction: {
              id: 'default',
            },
            actions: [
              {
                title: 'Dismiss',
                pressAction: { id: 'dismiss' },
              },
              {
                title: `Snooze (${snoozeDuration}m)`,
                pressAction: { id: 'snooze' },
              },
            ],
            sound: alarm.sound.uri,
            vibrationPattern: alarm.vibrate ? [300, 500, 300, 500] : undefined,
            loopSound: true,
            ongoing: true,
            autoCancel: false,
          },
          ios: {
            sound: alarm.sound.uri,
            critical: true,
            criticalVolume: 1.0,
            interruptionLevel: 'timeSensitive',
            categoryId: 'alarm',
          },
        },
        trigger
      );

      console.log(`Snooze scheduled: ${alarm.id} for ${snoozeDate.toISOString()}`);
      return notificationId;
    } catch (error) {
      console.error('Failed to schedule snooze:', error);
      return null;
    }
  }

  /**
   * Cancel a scheduled alarm
   */
  async cancelAlarm(alarmId: string): Promise<void> {
    try {
      await notifee.cancelNotification(`alarm_${alarmId}`);
      await notifee.cancelNotification(`snooze_${alarmId}`);
      console.log(`Alarm cancelled: ${alarmId}`);
    } catch (error) {
      console.error('Failed to cancel alarm:', error);
    }
  }

  /**
   * Cancel all alarms
   */
  async cancelAllAlarms(): Promise<void> {
    try {
      await notifee.cancelAllNotifications();
      console.log('All alarms cancelled');
    } catch (error) {
      console.error('Failed to cancel all alarms:', error);
    }
  }

  /**
   * Dismiss a currently showing notification
   */
  async dismissNotification(notificationId: string): Promise<void> {
    try {
      await notifee.cancelNotification(notificationId);
    } catch (error) {
      console.error('Failed to dismiss notification:', error);
    }
  }

  /**
   * Get all pending alarm notifications
   */
  async getPendingAlarms(): Promise<string[]> {
    try {
      const triggers = await notifee.getTriggerNotificationIds();
      return triggers.filter((id) => id.startsWith('alarm_') || id.startsWith('snooze_'));
    } catch (error) {
      console.error('Failed to get pending alarms:', error);
      return [];
    }
  }

  /**
   * Setup foreground notification event handler
   */
  setupForegroundHandler(
    onDismiss: (alarmId: string) => void,
    onSnooze: (alarmId: string) => void
  ): () => void {
    return notifee.onForegroundEvent(async ({ type, detail }: Event) => {
      const { notification, pressAction } = detail;
      
      if (!notification?.data) return;
      
      const data = notification.data as unknown as AlarmNotificationData;

      switch (type) {
        case EventType.ACTION_PRESS:
          if (pressAction?.id === 'dismiss') {
            onDismiss(data.alarmId);
            await this.dismissNotification(notification.id ?? '');
          } else if (pressAction?.id === 'snooze') {
            onSnooze(data.alarmId);
            await this.dismissNotification(notification.id ?? '');
          }
          break;

        case EventType.DISMISSED:
          onDismiss(data.alarmId);
          break;
      }
    });
  }

  /**
   * Setup background notification event handler (call in index.js)
   */
  static setupBackgroundHandler(
    onDismiss: (alarmId: string) => Promise<void>,
    onSnooze: (alarmId: string) => Promise<void>
  ): void {
    notifee.onBackgroundEvent(async ({ type, detail }: Event) => {
      const { notification, pressAction } = detail;
      
      if (!notification?.data) return;
      
      const data = notification.data as unknown as AlarmNotificationData;

      switch (type) {
        case EventType.ACTION_PRESS:
          if (pressAction?.id === 'dismiss') {
            await onDismiss(data.alarmId);
            if (notification.id) {
              await notifee.cancelNotification(notification.id);
            }
          } else if (pressAction?.id === 'snooze') {
            await onSnooze(data.alarmId);
            if (notification.id) {
              await notifee.cancelNotification(notification.id);
            }
          }
          break;

        case EventType.DISMISSED:
          await onDismiss(data.alarmId);
          break;
      }
    });
  }
}

export const notificationService = NotificationService.getInstance();
export default NotificationService;
