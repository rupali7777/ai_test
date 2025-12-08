import { useCallback, useEffect, useState, useRef, useMemo } from 'react';
import { AppState, AppStateStatus } from 'react-native';
import { Alarm } from '../types/alarm.types';
import { getNextAlarmDate, getTimeUntilAlarm } from '../utils/timeUtils';

/**
 * Hook for tracking app state (foreground/background)
 * Useful for refreshing alarm times when app comes to foreground
 */
export const useAppState = (
  onForeground?: () => void,
  onBackground?: () => void
): AppStateStatus => {
  const appState = useRef(AppState.currentState);
  const [currentState, setCurrentState] = useState(appState.current);

  useEffect(() => {
    const subscription = AppState.addEventListener('change', (nextAppState) => {
      if (
        appState.current.match(/inactive|background/) &&
        nextAppState === 'active'
      ) {
        onForeground?.();
      } else if (
        appState.current === 'active' &&
        nextAppState.match(/inactive|background/)
      ) {
        onBackground?.();
      }

      appState.current = nextAppState;
      setCurrentState(nextAppState);
    });

    return () => {
      subscription.remove();
    };
  }, [onForeground, onBackground]);

  return currentState;
};

/**
 * Hook for auto-updating time until next alarm
 * Updates every minute when app is in foreground
 */
export const useTimeUntilAlarm = (
  alarm: Alarm | null,
  updateInterval = 60000 // 1 minute
): string => {
  const [timeUntil, setTimeUntil] = useState('');

  // Track if app is in foreground
  const isForeground = useRef(true);

  useAppState(
    () => {
      isForeground.current = true;
    },
    () => {
      isForeground.current = false;
    }
  );

  useEffect(() => {
    const updateTime = () => {
      if (!alarm || !alarm.isActive) {
        setTimeUntil('');
        return;
      }

      const nextDate = getNextAlarmDate(alarm);
      setTimeUntil(getTimeUntilAlarm(nextDate));
    };

    // Initial update
    updateTime();

    // Set interval for updates
    const interval = setInterval(() => {
      if (isForeground.current) {
        updateTime();
      }
    }, updateInterval);

    return () => {
      clearInterval(interval);
    };
  }, [alarm, updateInterval]);

  return timeUntil;
};

/**
 * Hook for debouncing values
 * Useful for search/filter inputs
 */
export const useDebounce = <T>(value: T, delay: number): T => {
  const [debouncedValue, setDebouncedValue] = useState(value);

  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedValue(value);
    }, delay);

    return () => {
      clearTimeout(timer);
    };
  }, [value, delay]);

  return debouncedValue;
};

/**
 * Hook for memoized alarm statistics
 */
export const useAlarmStats = (alarms: Alarm[]) => {
  return useMemo(() => {
    const total = alarms.length;
    const active = alarms.filter((a) => a.isActive).length;
    const inactive = total - active;

    // Find earliest alarm
    const earliest = alarms.reduce<Alarm | null>((min, alarm) => {
      if (!alarm.isActive) return min;
      if (!min) return alarm;

      const minDate = getNextAlarmDate(min);
      const alarmDate = getNextAlarmDate(alarm);

      if (!minDate) return alarm;
      if (!alarmDate) return min;

      return alarmDate < minDate ? alarm : min;
    }, null);

    return {
      total,
      active,
      inactive,
      earliestAlarm: earliest,
      hasActiveAlarms: active > 0,
    };
  }, [alarms]);
};

/**
 * Hook for previous value reference
 * Useful for comparing current vs previous state
 */
export const usePrevious = <T>(value: T): T | undefined => {
  const ref = useRef<T>();

  useEffect(() => {
    ref.current = value;
  }, [value]);

  return ref.current;
};

/**
 * Hook for mounting state
 * Prevents state updates after unmount
 */
export const useIsMounted = (): (() => boolean) => {
  const isMounted = useRef(false);

  useEffect(() => {
    isMounted.current = true;

    return () => {
      isMounted.current = false;
    };
  }, []);

  return useCallback(() => isMounted.current, []);
};

/**
 * Hook for toggle state
 */
export const useToggle = (
  initialValue = false
): [boolean, () => void, (value: boolean) => void] => {
  const [value, setValue] = useState(initialValue);

  const toggle = useCallback(() => {
    setValue((v) => !v);
  }, []);

  return [value, toggle, setValue];
};

/**
 * Hook for real-time clock display
 * Updates every second
 */
export const useCurrentTime = (): Date => {
  const [time, setTime] = useState(new Date());

  useEffect(() => {
    const interval = setInterval(() => {
      setTime(new Date());
    }, 1000);

    return () => {
      clearInterval(interval);
    };
  }, []);

  return time;
};
