import React, { useState, useCallback, useEffect } from 'react';
import { StyleSheet, View, Modal, Platform } from 'react-native';
import { HomeScreen, AlarmEditScreen } from './src/screens';
import { notificationService } from './src/services/NotificationService';
import { handleSnoozeAction, handleDismissAction } from './src/store/alarmStore';
import { COLORS } from './src/constants';

type Screen = 'home' | 'edit';

const App: React.FC = () => {
  const [currentScreen, setCurrentScreen] = useState<Screen>('home');
  const [editingAlarmId, setEditingAlarmId] = useState<string | null>(null);

  // Initialize notification handlers
  useEffect(() => {
    // Setup foreground notification handler
    const unsubscribe = notificationService.setupForegroundHandler(
      (alarmId) => {
        console.log('Alarm dismissed:', alarmId);
        handleDismissAction(alarmId);
      },
      (alarmId) => {
        console.log('Alarm snoozed:', alarmId);
        handleSnoozeAction(alarmId);
      }
    );

    return () => {
      unsubscribe();
    };
  }, []);

  // Navigation handlers
  const handleAddAlarm = useCallback(() => {
    setEditingAlarmId(null);
    setCurrentScreen('edit');
  }, []);

  const handleEditAlarm = useCallback((alarmId: string) => {
    setEditingAlarmId(alarmId);
    setCurrentScreen('edit');
  }, []);

  const handleSaveAlarm = useCallback(() => {
    setCurrentScreen('home');
    setEditingAlarmId(null);
  }, []);

  const handleCancelEdit = useCallback(() => {
    setCurrentScreen('home');
    setEditingAlarmId(null);
  }, []);

  const handleDeleteAlarm = useCallback(() => {
    setCurrentScreen('home');
    setEditingAlarmId(null);
  }, []);

  return (
    <View style={styles.container}>
      {/* Home Screen */}
      <HomeScreen
        onAddAlarm={handleAddAlarm}
        onEditAlarm={handleEditAlarm}
      />

      {/* Edit Screen Modal */}
      <Modal
        visible={currentScreen === 'edit'}
        animationType="slide"
        presentationStyle={Platform.OS === 'ios' ? 'pageSheet' : 'fullScreen'}
        onRequestClose={handleCancelEdit}
      >
        <AlarmEditScreen
          alarmId={editingAlarmId}
          onSave={handleSaveAlarm}
          onCancel={handleCancelEdit}
          onDelete={handleDeleteAlarm}
        />
      </Modal>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: COLORS.background,
  },
});

export default App;
