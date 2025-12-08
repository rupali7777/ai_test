import React, { memo, useCallback, useMemo } from 'react';
import { View, Text, StyleSheet, Pressable } from 'react-native';
import { RepeatConfig, DayOfWeek, RepeatType } from '../../types/alarm.types';
import {
  DAY_LABELS,
  WEEKDAYS,
  WEEKENDS,
  COLORS,
  SPACING,
  TYPOGRAPHY,
  BORDER_RADIUS,
  REPEAT_PRESETS,
} from '../../constants';
import { Card, Icon } from '../common';

interface RepeatSelectorProps {
  value: RepeatConfig;
  onChange: (config: RepeatConfig) => void;
}

// Day toggle button component - memoized for performance
const DayButton = memo<{
  day: DayOfWeek;
  label: string;
  selected: boolean;
  onPress: (day: DayOfWeek) => void;
}>(({ day, label, selected, onPress }) => {
  const handlePress = useCallback(() => {
    onPress(day);
  }, [day, onPress]);

  return (
    <Pressable
      onPress={handlePress}
      style={[styles.dayButton, selected && styles.dayButtonSelected]}
      accessibilityRole="checkbox"
      accessibilityState={{ checked: selected }}
      accessibilityLabel={DAY_LABELS[day]}
    >
      <Text
        style={[
          styles.dayButtonText,
          selected && styles.dayButtonTextSelected,
        ]}
      >
        {label}
      </Text>
    </Pressable>
  );
});

// Preset option button - memoized
const PresetOption = memo<{
  type: RepeatType;
  label: string;
  selected: boolean;
  onPress: (type: RepeatType) => void;
}>(({ type, label, selected, onPress }) => {
  const handlePress = useCallback(() => {
    onPress(type);
  }, [type, onPress]);

  return (
    <Pressable
      onPress={handlePress}
      style={[styles.presetOption, selected && styles.presetOptionSelected]}
      accessibilityRole="radio"
      accessibilityState={{ checked: selected }}
    >
      <Text
        style={[
          styles.presetText,
          selected && styles.presetTextSelected,
        ]}
      >
        {label}
      </Text>
      {selected && (
        <Icon name="check" size={18} color={COLORS.primary} />
      )}
    </Pressable>
  );
});

const RepeatSelector: React.FC<RepeatSelectorProps> = ({
  value,
  onChange,
}) => {
  // Calculate which days are selected based on repeat type
  const selectedDays = useMemo((): Set<DayOfWeek> => {
    switch (value.type) {
      case 'daily':
        return new Set([0, 1, 2, 3, 4, 5, 6] as DayOfWeek[]);
      case 'weekdays':
        return new Set(WEEKDAYS);
      case 'weekends':
        return new Set(WEEKENDS);
      case 'custom':
        return new Set(value.customDays ?? []);
      case 'once':
      default:
        return new Set();
    }
  }, [value]);

  // Handle preset selection
  const handlePresetSelect = useCallback(
    (type: RepeatType) => {
      if (type === 'custom') {
        // When switching to custom, preserve current days or default to weekdays
        const currentDays =
          value.type === 'custom'
            ? value.customDays
            : value.type === 'daily'
            ? [0, 1, 2, 3, 4, 5, 6]
            : value.type === 'weekdays'
            ? WEEKDAYS
            : value.type === 'weekends'
            ? WEEKENDS
            : [];
        onChange({ type: 'custom', customDays: currentDays as DayOfWeek[] });
      } else {
        onChange({ type });
      }
    },
    [value, onChange]
  );

  // Handle day toggle in custom mode
  const handleDayToggle = useCallback(
    (day: DayOfWeek) => {
      const newDays = new Set(selectedDays);
      
      if (newDays.has(day)) {
        newDays.delete(day);
      } else {
        newDays.add(day);
      }

      const daysArray = Array.from(newDays).sort() as DayOfWeek[];

      // Determine the appropriate type based on selection
      if (daysArray.length === 0) {
        onChange({ type: 'once' });
      } else if (daysArray.length === 7) {
        onChange({ type: 'daily' });
      } else if (
        daysArray.length === 5 &&
        WEEKDAYS.every((d) => newDays.has(d))
      ) {
        onChange({ type: 'weekdays' });
      } else if (
        daysArray.length === 2 &&
        WEEKENDS.every((d) => newDays.has(d))
      ) {
        onChange({ type: 'weekends' });
      } else {
        onChange({ type: 'custom', customDays: daysArray });
      }
    },
    [selectedDays, onChange]
  );

  return (
    <View style={styles.container}>
      {/* Preset Options */}
      <Card padding="none" style={styles.presetsCard}>
        {REPEAT_PRESETS.map(({ type, label }) => (
          <PresetOption
            key={type}
            type={type as RepeatType}
            label={label}
            selected={value.type === type}
            onPress={handlePresetSelect}
          />
        ))}
      </Card>

      {/* Day Selector (visible for custom or to show current selection) */}
      {(value.type === 'custom' || selectedDays.size > 0) && (
        <View style={styles.daysSection}>
          <Text style={styles.sectionTitle}>
            {value.type === 'custom' ? 'Select days' : 'Active days'}
          </Text>
          <View style={styles.daysRow}>
            {/* Render days using map - O(7) constant time */}
            {([0, 1, 2, 3, 4, 5, 6] as DayOfWeek[]).map((day) => (
              <DayButton
                key={day}
                day={day}
                label={DAY_LABELS[day].charAt(0)}
                selected={selectedDays.has(day)}
                onPress={
                  value.type === 'custom' ? handleDayToggle : () => {}
                }
              />
            ))}
          </View>
        </View>
      )}
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    gap: SPACING.md,
  },
  presetsCard: {
    overflow: 'hidden',
  },
  presetOption: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingVertical: SPACING.md,
    paddingHorizontal: SPACING.md,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: COLORS.separator,
  },
  presetOptionSelected: {
    backgroundColor: COLORS.backgroundTertiary,
  },
  presetText: {
    ...TYPOGRAPHY.body,
    color: COLORS.textPrimary,
  },
  presetTextSelected: {
    color: COLORS.primary,
    fontWeight: '600',
  },
  sectionTitle: {
    ...TYPOGRAPHY.caption,
    color: COLORS.textSecondary,
    marginBottom: SPACING.sm,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  daysSection: {
    paddingHorizontal: SPACING.sm,
  },
  daysRow: {
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  dayButton: {
    width: 40,
    height: 40,
    borderRadius: BORDER_RADIUS.full,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: COLORS.backgroundTertiary,
  },
  dayButtonSelected: {
    backgroundColor: COLORS.primary,
  },
  dayButtonText: {
    ...TYPOGRAPHY.caption,
    fontWeight: '600',
    color: COLORS.textSecondary,
  },
  dayButtonTextSelected: {
    color: COLORS.textPrimary,
  },
});

export default memo(RepeatSelector);
