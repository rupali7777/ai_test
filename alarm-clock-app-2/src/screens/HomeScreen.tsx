import React, { useCallback, useEffect, useMemo } from 'react';
import {
  View,
  Text,
  StyleSheet,
  FlatList,
  ListRenderItem,
  StatusBar,
  SafeAreaView,
  Pressable,
} from 'react-native';
import { useAlarmStore } from '../store/alarmStore';
import { Alarm } from '../types/alarm.types';
import { AlarmCard } from '../components/alarm';
import { Icon } from '../components/common';
import { COLORS, SPACING, TYPOGRAPHY } from '../constants';
import { getNextAlarmDate, getTimeUntilAlarm } from '../utils/timeUtils';

interface HomeScreenProps {
  onAddAlarm: () => void;
  onEditAlarm: (alarmId: string) => void;
}

// Empty state component
const EmptyState = ({ onAdd }: { onAdd: () => void }) => (
  <View style={styles.emptyContainer}>
    <Icon name="alarm-clock" size={64} color={COLORS.textTertiary} />
    <Text style={styles.emptyTitle}>No Alarms</Text>
    <Text style={styles.emptySubtitle}>
      Tap the + button to create your first alarm
    </Text>
    <Pressable onPress={onAdd} style={styles.emptyButton}>
      <Text style={styles.emptyButtonText}>Add Alarm</Text>
    </Pressable>
  </View>
);

// Next alarm banner component
const NextAlarmBanner = ({ alarm }: { alarm: Alarm | null }) => {
  if (!alarm) return null;

  const nextDate = getNextAlarmDate(alarm);
  const timeUntil = getTimeUntilAlarm(nextDate);

  if (!timeUntil) return null;

  return (
    <View style={styles.nextAlarmBanner}>
      <Icon name="bell" size={16} color={COLORS.primary} />
      <Text style={styles.nextAlarmText}>{timeUntil}</Text>
    </View>
  );
};

const HomeScreen: React.FC<HomeScreenProps> = ({
  onAddAlarm,
  onEditAlarm,
}) => {
  const { alarms, isLoading, loadAlarms, toggleAlarm, deleteAlarm } =
    useAlarmStore();

  // Load alarms on mount
  useEffect(() => {
    loadAlarms();
  }, [loadAlarms]);

  // Find the next active alarm
  const nextAlarm = useMemo(() => {
    const activeAlarms = alarms.filter((a) => a.isActive);
    if (activeAlarms.length === 0) return null;

    return activeAlarms.reduce((nearest, current) => {
      const nearestDate = getNextAlarmDate(nearest);
      const currentDate = getNextAlarmDate(current);

      if (!nearestDate) return current;
      if (!currentDate) return nearest;

      return currentDate < nearestDate ? current : nearest;
    });
  }, [alarms]);

  // Memoized handlers
  const handleToggle = useCallback(
    (id: string) => {
      toggleAlarm(id);
    },
    [toggleAlarm]
  );

  const handleEdit = useCallback(
    (id: string) => {
      onEditAlarm(id);
    },
    [onEditAlarm]
  );

  const handleDelete = useCallback(
    (id: string) => {
      deleteAlarm(id);
    },
    [deleteAlarm]
  );

  // Render item with memoized callbacks
  const renderAlarmItem: ListRenderItem<Alarm> = useCallback(
    ({ item }) => (
      <AlarmCard
        alarm={item}
        onPress={() => handleEdit(item.id)}
        onToggle={() => handleToggle(item.id)}
        onLongPress={() => handleDelete(item.id)}
      />
    ),
    [handleEdit, handleToggle, handleDelete]
  );

  const keyExtractor = useCallback((item: Alarm) => item.id, []);

  // Header component
  const ListHeader = useMemo(
    () => (
      <View style={styles.header}>
        <View style={styles.headerTop}>
          <Text style={styles.headerTitle}>Alarm</Text>
          <Pressable
            onPress={onAddAlarm}
            style={({ pressed }) => [
              styles.addButton,
              pressed && styles.addButtonPressed,
            ]}
            accessibilityRole="button"
            accessibilityLabel="Add new alarm"
          >
            <Icon name="plus" size={24} color={COLORS.primary} />
          </Pressable>
        </View>
        <NextAlarmBanner alarm={nextAlarm} />
      </View>
    ),
    [nextAlarm, onAddAlarm]
  );

  if (isLoading) {
    return (
      <SafeAreaView style={styles.container}>
        <StatusBar barStyle="light-content" />
        <View style={styles.loadingContainer}>
          <Text style={styles.loadingText}>Loading alarms...</Text>
        </View>
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="light-content" />
      <FlatList
        data={alarms}
        renderItem={renderAlarmItem}
        keyExtractor={keyExtractor}
        ListHeaderComponent={ListHeader}
        ListEmptyComponent={<EmptyState onAdd={onAddAlarm} />}
        contentContainerStyle={[
          styles.listContent,
          alarms.length === 0 && styles.listContentEmpty,
        ]}
        showsVerticalScrollIndicator={false}
        // Performance optimizations
        removeClippedSubviews={true}
        maxToRenderPerBatch={10}
        windowSize={5}
        initialNumToRender={10}
        // Maintain scroll position
        maintainVisibleContentPosition={{
          minIndexForVisible: 0,
        }}
      />
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: COLORS.background,
  },
  loadingContainer: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
  loadingText: {
    ...TYPOGRAPHY.body,
    color: COLORS.textSecondary,
  },
  header: {
    paddingHorizontal: SPACING.md,
    paddingTop: SPACING.md,
    paddingBottom: SPACING.lg,
  },
  headerTop: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  headerTitle: {
    ...TYPOGRAPHY.header,
    color: COLORS.textPrimary,
  },
  addButton: {
    width: 44,
    height: 44,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 22,
  },
  addButtonPressed: {
    backgroundColor: COLORS.backgroundTertiary,
  },
  nextAlarmBanner: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: SPACING.sm,
    marginTop: SPACING.md,
    paddingVertical: SPACING.sm,
    paddingHorizontal: SPACING.md,
    backgroundColor: COLORS.backgroundSecondary,
    borderRadius: SPACING.sm,
  },
  nextAlarmText: {
    ...TYPOGRAPHY.caption,
    color: COLORS.primary,
  },
  listContent: {
    paddingBottom: SPACING.xxl,
  },
  listContentEmpty: {
    flex: 1,
  },
  emptyContainer: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: SPACING.xl,
  },
  emptyTitle: {
    ...TYPOGRAPHY.title,
    color: COLORS.textPrimary,
    marginTop: SPACING.lg,
  },
  emptySubtitle: {
    ...TYPOGRAPHY.body,
    color: COLORS.textSecondary,
    textAlign: 'center',
    marginTop: SPACING.sm,
  },
  emptyButton: {
    marginTop: SPACING.xl,
    paddingVertical: SPACING.md,
    paddingHorizontal: SPACING.xl,
    backgroundColor: COLORS.primary,
    borderRadius: SPACING.md,
  },
  emptyButtonText: {
    ...TYPOGRAPHY.body,
    color: COLORS.textPrimary,
    fontWeight: '600',
  },
});

export default HomeScreen;
