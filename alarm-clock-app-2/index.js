/**
 * @format
 */

import { AppRegistry } from 'react-native';
import App from './App';
import { name as appName } from './app.json';
import NotificationService from './src/services/NotificationService';
import { handleSnoozeAction, handleDismissAction } from './src/store/alarmStore';

// Setup background notification handler
// This must be called at the top level to handle events when app is killed
NotificationService.setupBackgroundHandler(
  async (alarmId) => {
    console.log('[Background] Alarm dismissed:', alarmId);
    await handleDismissAction(alarmId);
  },
  async (alarmId) => {
    console.log('[Background] Alarm snoozed:', alarmId);
    await handleSnoozeAction(alarmId);
  }
);

AppRegistry.registerComponent(appName, () => App);
