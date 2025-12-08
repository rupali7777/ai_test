import React, { memo, useState, useCallback, useMemo } from 'react';
import {
  View,
  Text,
  StyleSheet,
  Platform,
  Modal,
  Pressable,
} from 'react-native';
import DateTimePicker, {
  DateTimePickerEvent,
} from '@react-native-community/datetimepicker';
import { AlarmTime } from '../../types/alarm.types';
import { formatTimeParts } from '../../utils/timeUtils';
import { COLORS, SPACING, TYPOGRAPHY, BORDER_RADIUS } from '../../constants';
import { Button } from '../common';

interface TimePickerProps {
  value: AlarmTime;
  onChange: (time: AlarmTime) => void;
  use24Hour?: boolean;
}

const TimePicker: React.FC<TimePickerProps> = ({
  value,
  onChange,
  use24Hour = false,
}) => {
  const [showPicker, setShowPicker] = useState(false);
  const [tempTime, setTempTime] = useState<Date>(() => {
    const date = new Date();
    date.setHours(value.hour, value.minute, 0, 0);
    return date;
  });

  // Memoize the formatted display
  const displayTime = useMemo(
    () => formatTimeParts(value, use24Hour),
    [value, use24Hour]
  );

  const handlePress = useCallback(() => {
    // Reset temp time to current value
    const date = new Date();
    date.setHours(value.hour, value.minute, 0, 0);
    setTempTime(date);
    setShowPicker(true);
  }, [value]);

  const handleDateChange = useCallback(
    (event: DateTimePickerEvent, selectedDate?: Date) => {
      if (Platform.OS === 'android') {
        setShowPicker(false);
        if (event.type === 'set' && selectedDate) {
          onChange({
            hour: selectedDate.getHours(),
            minute: selectedDate.getMinutes(),
          });
        }
      } else if (selectedDate) {
        setTempTime(selectedDate);
      }
    },
    [onChange]
  );

  const handleConfirm = useCallback(() => {
    onChange({
      hour: tempTime.getHours(),
      minute: tempTime.getMinutes(),
    });
    setShowPicker(false);
  }, [tempTime, onChange]);

  const handleCancel = useCallback(() => {
    setShowPicker(false);
  }, []);

  return (
    <>
      {/* Time Display Button */}
      <Pressable
        onPress={handlePress}
        style={({ pressed }) => [
          styles.displayContainer,
          pressed && styles.pressed,
        ]}
        accessibilityRole="button"
        accessibilityLabel={`Time: ${displayTime.hour}:${displayTime.minute} ${
          displayTime.period || ''
        }. Tap to change.`}
      >
        <View style={styles.timeDisplay}>
          <Text style={styles.timeText}>
            {displayTime.hour}:{displayTime.minute}
          </Text>
          {displayTime.period && (
            <Text style={styles.periodText}>{displayTime.period}</Text>
          )}
        </View>
      </Pressable>

      {/* iOS Modal Picker */}
      {Platform.OS === 'ios' && (
        <Modal
          visible={showPicker}
          transparent
          animationType="slide"
          onRequestClose={handleCancel}
        >
          <View style={styles.modalOverlay}>
            <Pressable style={styles.modalBackdrop} onPress={handleCancel} />
            <View style={styles.modalContent}>
              <View style={styles.modalHeader}>
                <Button
                  title="Cancel"
                  variant="ghost"
                  size="small"
                  onPress={handleCancel}
                />
                <Button
                  title="Done"
                  variant="ghost"
                  size="small"
                  onPress={handleConfirm}
                />
              </View>
              <DateTimePicker
                value={tempTime}
                mode="time"
                display="spinner"
                onChange={handleDateChange}
                is24Hour={use24Hour}
                textColor={COLORS.textPrimary}
                themeVariant="dark"
                style={styles.picker}
              />
            </View>
          </View>
        </Modal>
      )}

      {/* Android Inline Picker */}
      {Platform.OS === 'android' && showPicker && (
        <DateTimePicker
          value={tempTime}
          mode="time"
          display="spinner"
          onChange={handleDateChange}
          is24Hour={use24Hour}
        />
      )}
    </>
  );
};

const styles = StyleSheet.create({
  displayContainer: {
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: SPACING.xl,
  },
  pressed: {
    opacity: 0.7,
  },
  timeDisplay: {
    flexDirection: 'row',
    alignItems: 'baseline',
  },
  timeText: {
    ...TYPOGRAPHY.timeDisplay,
    color: COLORS.textPrimary,
  },
  periodText: {
    fontSize: 32,
    fontWeight: '300',
    color: COLORS.textPrimary,
    marginLeft: SPACING.sm,
  },
  modalOverlay: {
    flex: 1,
    justifyContent: 'flex-end',
  },
  modalBackdrop: {
    ...StyleSheet.absoluteFillObject,
    backgroundColor: COLORS.overlay,
  },
  modalContent: {
    backgroundColor: COLORS.backgroundSecondary,
    borderTopLeftRadius: BORDER_RADIUS.xl,
    borderTopRightRadius: BORDER_RADIUS.xl,
    paddingBottom: SPACING.xl,
  },
  modalHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: SPACING.md,
    paddingVertical: SPACING.sm,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: COLORS.separator,
  },
  picker: {
    height: 200,
  },
});

export default memo(TimePicker);
