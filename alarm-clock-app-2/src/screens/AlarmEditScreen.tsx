import React, { useState, useCallback, useMemo, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  ScrollView,
  TextInput,
  SafeAreaView,
  StatusBar,
  KeyboardAvoidingView,
  Platform,
  Alert,
} from 'react-native';
import { useAlarmStore, createDefaultAlarmData } from '../store/alarmStore';
import { Alarm, AlarmFormData, AlarmTime, RepeatConfig, AlarmSound } from '../types/alarm.types';
import {
  TimePicker,
  RepeatSelector,
  SoundPicker,
} from '../components/alarm';
import { Button, Switch, Card, Icon } from '../components/common';
import { COLORS, SPACING, TYPOGRAPHY, SNOOZE_DURATIONS, BORDER_RADIUS } from '../constants';
import { formatTime, getNextAlarmDate, getTimeUntilAlarm } from '../utils/timeUtils';

interface AlarmEditScreenProps {
  alarmId?: string | null;
  onSave: () => void;
  onCancel: () => void;
  onDelete?: () => void;
}

// Snooze duration selector component
const SnoozeDurationSelector = ({
  value,
  onChange,
  disabled,
}: {
  value: number;
  onChange: (duration: number) => void;
  disabled: boolean;
}) => (
  <View style={styles.snoozeOptions}>
    {/* Using array map for rendering - O(n) where n is SNOOZE_DURATIONS.length (constant) */}
    {SNOOZE_DURATIONS.map((duration) => (
      <Button
        key={duration}
        title={`${duration}m`}
        variant={value === duration ? 'primary' : 'secondary'}
        size="small"
        onPress={() => onChange(duration)}
        disabled={disabled}
        style={styles.snoozeButton}
      />
    ))}
  </View>
);

const AlarmEditScreen: React.FC<AlarmEditScreenProps> = ({
  alarmId,
  onSave,
  onCancel,
  onDelete,
}) => {
  const { getAlarmById, addAlarm, updateAlarm, deleteAlarm } = useAlarmStore();
  
  const existingAlarm = useMemo(
    () => (alarmId ? getAlarmById(alarmId) : null),
    [alarmId, getAlarmById]
  );

  const isEditing = !!existingAlarm;

  // Form state
  const [formData, setFormData] = useState<AlarmFormData>(() =>
    existingAlarm
      ? {
          time: existingAlarm.time,
          label: existingAlarm.label,
          isActive: existingAlarm.isActive,
          repeat: existingAlarm.repeat,
          sound: existingAlarm.sound,
          vibrate: existingAlarm.vibrate,
          snoozeEnabled: existingAlarm.snoozeEnabled,
          snoozeDuration: existingAlarm.snoozeDuration,
        }
      : createDefaultAlarmData()
  );

  const [isSaving, setIsSaving] = useState(false);

  // Calculate preview info
  const previewAlarm = useMemo((): Alarm => ({
    ...formData,
    id: 'preview',
    createdAt: Date.now(),
    updatedAt: Date.now(),
  }), [formData]);

  const nextOccurrence = useMemo(() => {
    const nextDate = getNextAlarmDate(previewAlarm);
    return getTimeUntilAlarm(nextDate);
  }, [previewAlarm]);

  // Form update handlers - using useCallback for stable references
  const handleTimeChange = useCallback((time: AlarmTime) => {
    setFormData((prev) => ({ ...prev, time }));
  }, []);

  const handleLabelChange = useCallback((label: string) => {
    setFormData((prev) => ({ ...prev, label }));
  }, []);

  const handleRepeatChange = useCallback((repeat: RepeatConfig) => {
    setFormData((prev) => ({ ...prev, repeat }));
  }, []);

  const handleSoundChange = useCallback((sound: AlarmSound) => {
    setFormData((prev) => ({ ...prev, sound }));
  }, []);

  const handleVibrateChange = useCallback((vibrate: boolean) => {
    setFormData((prev) => ({ ...prev, vibrate }));
  }, []);

  const handleSnoozeEnabledChange = useCallback((snoozeEnabled: boolean) => {
    setFormData((prev) => ({ ...prev, snoozeEnabled }));
  }, []);

  const handleSnoozeDurationChange = useCallback((snoozeDuration: number) => {
    setFormData((prev) => ({ ...prev, snoozeDuration }));
  }, []);

  // Save handler
  const handleSave = useCallback(async () => {
    try {
      setIsSaving(true);

      if (isEditing && alarmId) {
        await updateAlarm(alarmId, formData);
      } else {
        await addAlarm(formData);
      }

      onSave();
    } catch (error) {
      console.error('Error saving alarm:', error);
      Alert.alert('Error', 'Failed to save alarm. Please try again.');
    } finally {
      setIsSaving(false);
    }
  }, [isEditing, alarmId, formData, updateAlarm, addAlarm, onSave]);

  // Delete handler
  const handleDelete = useCallback(() => {
    if (!alarmId) return;

    Alert.alert(
      'Delete Alarm',
      'Are you sure you want to delete this alarm?',
      [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Delete',
          style: 'destructive',
          onPress: async () => {
            try {
              await deleteAlarm(alarmId);
              onDelete?.();
            } catch (error) {
              console.error('Error deleting alarm:', error);
              Alert.alert('Error', 'Failed to delete alarm.');
            }
          },
        },
      ]
    );
  }, [alarmId, deleteAlarm, onDelete]);

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="light-content" />
      <KeyboardAvoidingView
        behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
        style={styles.keyboardView}
      >
        {/* Header */}
        <View style={styles.header}>
          <Button
            title="Cancel"
            variant="ghost"
            size="small"
            onPress={onCancel}
          />
          <Text style={styles.headerTitle}>
            {isEditing ? 'Edit Alarm' : 'Add Alarm'}
          </Text>
          <Button
            title="Save"
            variant="ghost"
            size="small"
            onPress={handleSave}
            loading={isSaving}
          />
        </View>

        <ScrollView
          style={styles.scrollView}
          contentContainerStyle={styles.scrollContent}
          showsVerticalScrollIndicator={false}
          keyboardShouldPersistTaps="handled"
        >
          {/* Time Picker */}
          <TimePicker value={formData.time} onChange={handleTimeChange} />

          {/* Next Occurrence Preview */}
          {nextOccurrence && (
            <View style={styles.previewBanner}>
              <Icon name="bell" size={14} color={COLORS.success} />
              <Text style={styles.previewText}>{nextOccurrence}</Text>
            </View>
          )}

          {/* Label Input */}
          <View style={styles.section}>
            <Text style={styles.sectionTitle}>Label</Text>
            <Card padding="none">
              <TextInput
                style={styles.labelInput}
                value={formData.label}
                onChangeText={handleLabelChange}
                placeholder="Alarm"
                placeholderTextColor={COLORS.textTertiary}
                maxLength={50}
                returnKeyType="done"
              />
            </Card>
          </View>

          {/* Repeat Selector */}
          <View style={styles.section}>
            <Text style={styles.sectionTitle}>Repeat</Text>
            <RepeatSelector
              value={formData.repeat}
              onChange={handleRepeatChange}
            />
          </View>

          {/* Sound Picker */}
          <View style={styles.section}>
            <Text style={styles.sectionTitle}>Sound & Vibration</Text>
            <SoundPicker
              value={formData.sound}
              onChange={handleSoundChange}
            />
            <Card padding="medium" style={styles.optionCard}>
              <Switch
                label="Vibrate"
                value={formData.vibrate}
                onValueChange={handleVibrateChange}
              />
            </Card>
          </View>

          {/* Snooze Settings */}
          <View style={styles.section}>
            <Text style={styles.sectionTitle}>Snooze</Text>
            <Card padding="medium">
              <Switch
                label="Enable Snooze"
                description="Allow snoozing when alarm rings"
                value={formData.snoozeEnabled}
                onValueChange={handleSnoozeEnabledChange}
              />
              {formData.snoozeEnabled && (
                <>
                  <View style={styles.divider} />
                  <Text style={styles.snoozeLabel}>Snooze Duration</Text>
                  <SnoozeDurationSelector
                    value={formData.snoozeDuration}
                    onChange={handleSnoozeDurationChange}
                    disabled={!formData.snoozeEnabled}
                  />
                </>
              )}
            </Card>
          </View>

          {/* Delete Button (only for existing alarms) */}
          {isEditing && (
            <View style={styles.deleteSection}>
              <Button
                title="Delete Alarm"
                variant="danger"
                onPress={handleDelete}
                icon={<Icon name="trash" size={18} color={COLORS.textPrimary} />}
                fullWidth
              />
            </View>
          )}
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: COLORS.background,
  },
  keyboardView: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: SPACING.sm,
    paddingVertical: SPACING.sm,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: COLORS.separator,
  },
  headerTitle: {
    ...TYPOGRAPHY.title,
    color: COLORS.textPrimary,
  },
  scrollView: {
    flex: 1,
  },
  scrollContent: {
    paddingHorizontal: SPACING.md,
    paddingBottom: SPACING.xxl,
  },
  previewBanner: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: SPACING.sm,
    paddingVertical: SPACING.sm,
    marginBottom: SPACING.md,
  },
  previewText: {
    ...TYPOGRAPHY.caption,
    color: COLORS.success,
  },
  section: {
    marginTop: SPACING.lg,
  },
  sectionTitle: {
    ...TYPOGRAPHY.caption,
    color: COLORS.textSecondary,
    textTransform: 'uppercase',
    letterSpacing: 1,
    marginBottom: SPACING.sm,
    paddingHorizontal: SPACING.sm,
  },
  labelInput: {
    ...TYPOGRAPHY.body,
    color: COLORS.textPrimary,
    paddingVertical: SPACING.md,
    paddingHorizontal: SPACING.md,
  },
  optionCard: {
    marginTop: SPACING.sm,
  },
  divider: {
    height: StyleSheet.hairlineWidth,
    backgroundColor: COLORS.separator,
    marginVertical: SPACING.md,
  },
  snoozeLabel: {
    ...TYPOGRAPHY.caption,
    color: COLORS.textSecondary,
    marginBottom: SPACING.sm,
  },
  snoozeOptions: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: SPACING.sm,
  },
  snoozeButton: {
    minWidth: 50,
  },
  deleteSection: {
    marginTop: SPACING.xl,
    paddingTop: SPACING.lg,
    borderTopWidth: StyleSheet.hairlineWidth,
    borderTopColor: COLORS.separator,
  },
});

export default AlarmEditScreen;
