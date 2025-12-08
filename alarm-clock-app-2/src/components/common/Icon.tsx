import React, { memo } from 'react';
import { ViewStyle } from 'react-native';
import {
  AlarmClock,
  Plus,
  Bell,
  BellOff,
  Trash2,
  Settings,
  ChevronRight,
  ChevronLeft,
  Check,
  X,
  Moon,
  Sun,
  Volume2,
  VolumeX,
  Vibrate,
  Clock,
  Calendar,
  Repeat,
  Music,
  Play,
  Pause,
  Edit2,
  type LucideIcon,
} from 'lucide-react-native';
import { COLORS } from '../../constants';

// Map of icon names to components for dynamic rendering
const ICON_MAP: Record<string, LucideIcon> = {
  'alarm-clock': AlarmClock,
  plus: Plus,
  bell: Bell,
  'bell-off': BellOff,
  trash: Trash2,
  settings: Settings,
  'chevron-right': ChevronRight,
  'chevron-left': ChevronLeft,
  check: Check,
  x: X,
  moon: Moon,
  sun: Sun,
  'volume-on': Volume2,
  'volume-off': VolumeX,
  vibrate: Vibrate,
  clock: Clock,
  calendar: Calendar,
  repeat: Repeat,
  music: Music,
  play: Play,
  pause: Pause,
  edit: Edit2,
};

export type IconName = keyof typeof ICON_MAP;

interface IconProps {
  name: IconName;
  size?: number;
  color?: string;
  strokeWidth?: number;
  style?: ViewStyle;
}

const Icon: React.FC<IconProps> = ({
  name,
  size = 24,
  color = COLORS.textPrimary,
  strokeWidth = 2,
  style,
}) => {
  const IconComponent = ICON_MAP[name];

  if (!IconComponent) {
    console.warn(`Icon "${name}" not found`);
    return null;
  }

  return (
    <IconComponent
      size={size}
      color={color}
      strokeWidth={strokeWidth}
      style={style}
    />
  );
};

// Export individual icons for direct usage when performance is critical
export {
  AlarmClock as AlarmClockIcon,
  Plus as PlusIcon,
  Bell as BellIcon,
  BellOff as BellOffIcon,
  Trash2 as TrashIcon,
  Settings as SettingsIcon,
  ChevronRight as ChevronRightIcon,
  ChevronLeft as ChevronLeftIcon,
  Check as CheckIcon,
  X as CloseIcon,
  Moon as MoonIcon,
  Sun as SunIcon,
  Volume2 as VolumeOnIcon,
  VolumeX as VolumeOffIcon,
  Vibrate as VibrateIcon,
  Clock as ClockIcon,
  Calendar as CalendarIcon,
  Repeat as RepeatIcon,
  Music as MusicIcon,
  Play as PlayIcon,
  Pause as PauseIcon,
  Edit2 as EditIcon,
};

export default memo(Icon);
