import React, { memo, useCallback, useMemo } from 'react';
import {
  View,
  Text,
  StyleSheet,
  Pressable,
  Animated,
} from 'react-native';
import { Alarm } from '../../types/alarm.types';
import { Card, Switch, Icon } from '../common';
import {
  formatTimeParts,
  formatRepeatLabel,
  getNextAlarmDate,
  getTimeUntilAlarm,
} from '../../utils/timeUtils';
import { COLORS, SPACING, TYPOGRAPHY } from '../../constants';

interface AlarmCardProps {
  alarm: Alarm;
  onPress: () => void;
  onToggle: () => void;
  onLongPress?: () => void;
}

const AlarmCard: React.FC<AlarmCardProps> = ({
  alarm,
  onPress,
  onToggle,
  onLongPress,
}) => {
  const { hour, minute, period } = useMemo(
    () => formatTimeParts(alarm.time),
    [alarm.time]
  );

  const repeatLabel = useMemo(
    () => formatRepeatLabel(alarm.repeat),
    [alarm.repeat]
  );

  const timeUntil = useMemo(() => {
    if (!alarm.isActive) return '';
    const nextDate = getNextAlarmDate(alarm);
    return getTimeUntilAlarm(nextDate);
  }, [alarm]);

  const handleToggle = useCallback(() => {
    onToggle();
  }, [onToggle]);

  return (
    <Card style={styles.card} padding="none">
      <Pressable
        onPress={onPress}
        onLongPress={onLongPress}
        style={({ pressed }) => [
          styles.container,
          pressed && styles.pressed,
        ]}
        accessibilityRole="button"
        accessibilityLabel={`Alarm at ${hour}:${minute} ${period || ''}, ${
          alarm.isActive ? 'enabled' : 'disabled'
        }`}
      >
        {/* Time Display */}
        <View style={styles.timeContainer}>
          <View style={styles.timeRow}>
            <Text
              style={[
                styles.time,
                !alarm.isActive && styles.inactiveText,
              ]}
            >
              {hour}:{minute}
            </Text>
            {period && (
              <Text
                style={[
                  styles.period,
                  !alarm.isActive && styles.inactiveText,
                ]}
              >
                {period}
              </Text>
            )}
          </View>

          {/* Label & Repeat Info */}
          <View style={styles.infoRow}>
            {alarm.label ? (
              <Text
                style={[
                  styles.label,
                  !alarm.isActive && styles.inactiveText,
                ]}
                numberOfLines={1}
              >
                {alarm.label}
              </Text>
            ) : null}
            <Text
              style={[
                styles.repeat,
                !alarm.isActive && styles.inactiveText,
              ]}
            >
              {repeatLabel}
            </Text>
            {alarm.isActive && timeUntil ? (
              <Text style={styles.timeUntil}>{timeUntil}</Text>
            ) : null}
          </View>

          {/* Features Indicators */}
          <View style={styles.features}>
            {alarm.snoozeEnabled && (
              <Icon
                name="clock"
                size={14}
                color={
                  alarm.isActive
                    ? COLORS.textSecondary
                    : COLORS.textTertiary
                }
              />
            )}
            {alarm.vibrate && (
              <Icon
                name="vibrate"
                size={14}
                color={
                  alarm.isActive
                    ? COLORS.textSecondary
                    : COLORS.textTertiary
                }
              />
            )}
            {alarm.sound.id !== 'default' && (
              <Icon
                name="music"
                size={14}
                color={
                  alarm.isActive
                    ? COLORS.textSecondary
                    : COLORS.textTertiary
                }
              />
            )}
          </View>
        </View>

        {/* Toggle Switch */}
        <View style={styles.switchContainer}>
          <Switch
            value={alarm.isActive}
            onValueChange={handleToggle}
          />
        </View>
      </Pressable>
    </Card>
  );
};

const styles = StyleSheet.create({
  card: {
    marginHorizontal: SPACING.md,
    marginVertical: SPACING.xs,
  },
  container: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingVertical: SPACING.md,
    paddingLeft: SPACING.lg,
    paddingRight: SPACING.md,
  },
  pressed: {
    backgroundColor: COLORS.backgroundTertiary,
  },
  timeContainer: {
    flex: 1,
  },
  timeRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
  },
  time: {
    fontSize: 48,
    fontWeight: '200',
    color: COLORS.textPrimary,
    letterSpacing: -1,
  },
  period: {
    fontSize: 20,
    fontWeight: '400',
    color: COLORS.textPrimary,
    marginLeft: SPACING.xs,
  },
  inactiveText: {
    color: COLORS.textTertiary,
  },
  infoRow: {
    flexDirection: 'row',
    alignItems: 'center',
    marginTop: 2,
    gap: SPACING.sm,
  },
  label: {
    ...TYPOGRAPHY.caption,
    color: COLORS.textSecondary,
    maxWidth: 100,
  },
  repeat: {
    ...TYPOGRAPHY.caption,
    color: COLORS.textSecondary,
  },
  timeUntil: {
    ...TYPOGRAPHY.caption,
    color: COLORS.primary,
  },
  features: {
    flexDirection: 'row',
    gap: SPACING.sm,
    marginTop: SPACING.xs,
  },
  switchContainer: {
    marginLeft: SPACING.md,
  },
});

export default memo(AlarmCard);
