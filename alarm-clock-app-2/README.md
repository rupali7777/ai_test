# Alarm Clock App

A feature-rich, native-feeling alarm clock application built with React Native 0.81. This app supports notifications, lock screen display, custom audio, and flexible repeat patterns.

## Features

- ⏰ **Full Alarm Management** - Create, edit, delete, and toggle alarms
- 🔔 **Lock Screen Notifications** - Full-screen alarm display on lock screen
- 🎵 **Custom Sounds** - Choose from preset sounds or add custom audio
- 🔁 **Flexible Repeat Patterns** - Once, daily, weekdays, weekends, or custom days
- 😴 **Snooze Support** - Configurable snooze duration (1-30 minutes)
- 📳 **Vibration** - Optional haptic feedback
- 🌙 **Native Dark Theme** - iOS/Android native dark mode design
- 💾 **Persistent Storage** - Alarms saved across app restarts
- 🔋 **Background Support** - Alarms work even when app is closed

## Tech Stack

- **React Native** 0.81 (Latest)
- **TypeScript** - Type-safe codebase
- **Zustand** - Lightweight state management
- **Notifee** - Advanced notification system
- **Lucide React Native** - Lightweight, tree-shakable icons
- **AsyncStorage** - Persistent storage

## Project Structure

```
alarm-clock-app/
├── src/
│   ├── components/
│   │   ├── common/           # Reusable UI components
│   │   │   ├── Button.tsx
│   │   │   ├── Card.tsx
│   │   │   ├── Icon.tsx
│   │   │   └── Switch.tsx
│   │   └── alarm/            # Alarm-specific components
│   │       ├── AlarmCard.tsx
│   │       ├── TimePicker.tsx
│   │       ├── RepeatSelector.tsx
│   │       └── SoundPicker.tsx
│   ├── screens/
│   │   ├── HomeScreen.tsx    # Main alarm list
│   │   └── AlarmEditScreen.tsx
│   ├── services/
│   │   ├── NotificationService.ts  # Alarm notifications
│   │   └── StorageService.ts       # Data persistence
│   ├── store/
│   │   └── alarmStore.ts     # Zustand state management
│   ├── hooks/
│   │   └── index.ts          # Custom React hooks
│   ├── utils/
│   │   └── timeUtils.ts      # Time formatting utilities
│   ├── types/
│   │   └── alarm.types.ts    # TypeScript definitions
│   └── constants/
│       └── index.ts          # Theme, sounds, config
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml
├── ios/
│   └── AlarmClockApp/
│       └── Info.plist
├── App.tsx
├── index.js
└── package.json
```

## Installation

### Prerequisites

- Node.js >= 18
- React Native CLI
- Xcode (for iOS)
- Android Studio (for Android)

### Setup

1. **Clone and install dependencies:**
```bash
cd alarm-clock-app
npm install
```

2. **iOS Setup:**
```bash
cd ios
pod install
cd ..
```

3. **Run the app:**
```bash
# iOS
npm run ios

# Android
npm run android
```

## Key Implementation Details

### Performance Optimizations

1. **Memoization** - Components use `React.memo()` and `useMemo()` to prevent unnecessary re-renders
2. **Callback Stability** - `useCallback()` ensures stable function references
3. **FlatList Optimization** - Uses `removeClippedSubviews`, `maxToRenderPerBatch`, and `windowSize`
4. **Tree-shaking Icons** - Lucide icons are individually imported to reduce bundle size

### Time & Space Complexity

| Operation | Time Complexity | Notes |
|-----------|----------------|-------|
| Format time | O(1) | Constant string operations |
| Get next alarm date | O(7) | Max 7 days to check |
| Sort alarms | O(n log n) | Standard sort |
| Toggle alarm | O(n) | Find + update in array |
| Load alarms | O(n) | JSON parse |

### Notification System

The app uses **Notifee** for notifications with:
- `AlarmManager` API for exact timing on Android
- Critical alerts on iOS
- Full-screen intent for lock screen display
- Action buttons (Dismiss, Snooze)
- Loop sound until dismissed

### Lock Screen Support

**Android:**
- Uses `USE_FULL_SCREEN_INTENT` permission
- `showWhenLocked` and `turnScreenOn` activity flags
- High-priority notification channel with `bypassDnd`

**iOS:**
- Time-sensitive notifications
- Critical alerts (requires entitlement)

## Adding Custom Sounds

1. Add audio files to:
   - Android: `android/app/src/main/res/raw/`
   - iOS: Add to Xcode project

2. Update `DEFAULT_SOUNDS` in `src/constants/index.ts`:
```typescript
{
  id: 'my_sound',
  name: 'My Custom Sound',
  uri: 'my_sound', // filename without extension
  isCustom: false,
}
```

## Configuration

### Notification Channels (Android)

Edit `src/services/NotificationService.ts` to customize:
- Channel importance
- Vibration patterns
- Light colors
- Sound behavior

### Theme Customization

Edit `src/constants/index.ts`:
- `COLORS` - Color palette
- `TYPOGRAPHY` - Font styles
- `SPACING` - Layout spacing
- `BORDER_RADIUS` - Corner radius

## API Reference

### AlarmStore (Zustand)

```typescript
const {
  alarms,           // Alarm[]
  isLoading,        // boolean
  loadAlarms,       // () => Promise<void>
  addAlarm,         // (data: AlarmFormData) => Promise<Alarm>
  updateAlarm,      // (id: string, updates: Partial<AlarmFormData>) => Promise<void>
  deleteAlarm,      // (id: string) => Promise<void>
  toggleAlarm,      // (id: string) => Promise<void>
} = useAlarmStore();
```

### Alarm Type

```typescript
interface Alarm {
  id: string;
  time: { hour: number; minute: number };
  label: string;
  isActive: boolean;
  repeat: {
    type: 'once' | 'daily' | 'weekdays' | 'weekends' | 'custom';
    customDays?: (0 | 1 | 2 | 3 | 4 | 5 | 6)[];
  };
  sound: AlarmSound;
  vibrate: boolean;
  snoozeEnabled: boolean;
  snoozeDuration: number;
}
```

## Troubleshooting

### Notifications not showing on Android

1. Check notification permissions in device settings
2. Ensure "Alarms & Reminders" permission is granted
3. Disable battery optimization for the app

### Alarm not firing when app is killed

1. Ensure `SCHEDULE_EXACT_ALARM` permission is granted
2. Check if device has aggressive battery saving mode
3. Verify boot receiver is registered

### Sound not playing

1. Check device volume and Do Not Disturb settings
2. Verify sound file exists in both platforms
3. Check notification channel sound settings

## License

MIT

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request
