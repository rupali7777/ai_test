# Alarm Voice App

A feature-rich Flutter alarm clock application with voice recording capabilities and advanced repeat options.

## Features

### Core Functionality
- **Multiple Alarms**: Create up to 25 simultaneous alarms
- **Custom Alarm Names**: Give each alarm a unique, descriptive name
- **Voice Recording**: Record custom voice messages to use as alarm sounds
- **Flexible Repeat Options**:
  - One-time alarms (specific date and time)
  - Daily repeats
  - Weekly repeats (select specific days)
  - Custom date repeats (choose multiple specific dates)

### Advanced Features
- **Independent Alarm Management**: Each alarm can have different repeat patterns
- **Voice Playback**: Play and preview recorded voice alarms before saving
- **Snooze Function**: 5-minute snooze option when alarm rings
- **Next Alarm Display**: See when each alarm will ring next
- **Alarm Toggle**: Quickly enable/disable alarms without deleting them
- **Persistent Storage**: Alarms are saved locally using Hive database
- **Automatic Rescheduling**: Alarms automatically reschedule on app restart

## Installation

### Prerequisites
- Flutter SDK 3.10.1 or higher
- Android Studio / Xcode for running on devices
- For Android: Minimum SDK version 21
- For iOS: Minimum iOS version 12.0

### Setup

1. **Clone or navigate to the project directory**:
   ```bash
   cd /opt/homebrew/var/www/alarm
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

## Usage Guide

### Creating an Alarm

1. Tap the **+** button on the home screen
2. Enter an **alarm name**
3. Select the **time** for the alarm
4. Choose a **repeat option**:
   - **One time**: Select a specific date
   - **Daily**: Alarm rings every day at the set time
   - **Weekly**: Select which days of the week
   - **Custom**: Choose multiple specific dates

5. (Optional) Record a **custom voice alarm**:
   - Tap "Record Voice"
   - Speak your custom alarm message
   - Tap "Stop Recording" when done
   - Preview your recording with the play button

6. Tap the **checkmark** to save

### Managing Alarms

- **Enable/Disable**: Use the switch on each alarm card
- **Edit**: Tap the alarm card or the Edit button
- **Delete**: Tap the Delete button (requires confirmation)
- **View Next Ring Time**: Shown on enabled alarms

### When an Alarm Rings

- **Dismiss**: Stop the alarm (repeating alarms will reschedule)
- **Snooze**: Delay the alarm by 5 minutes

## Project Structure

```
lib/
├── models/
│   └── alarm_model.dart          # Alarm data model with Hive annotations
├── screens/
│   ├── alarm_list_screen.dart    # Main screen showing all alarms
│   ├── add_edit_alarm_screen.dart # Add/edit alarm with all options
│   └── alarm_ring_screen.dart    # Screen shown when alarm rings
├── services/
│   ├── alarm_storage_service.dart    # Hive database operations
│   ├── alarm_scheduler_service.dart  # Alarm scheduling with notifications
│   └── voice_service.dart            # Voice recording and playback
└── main.dart                     # App entry point
```

## Key Technologies

- **Hive**: Local database for alarm storage
- **Flutter Local Notifications**: Alarm notifications
- **Record**: Voice recording functionality
- **Audioplayers**: Voice playback
- **Permission Handler**: Managing app permissions
- **Timezone**: Handling alarm scheduling across time zones

## Permissions

### Android
- Exact alarm scheduling
- Notifications
- Microphone (for voice recording)
- Storage (for saving voice files)
- Wake lock
- Boot completed (for rescheduling after device restart)

### iOS
- Microphone (for voice recording)
- Background audio
- Notifications

## Technical Details

### Maximum Alarms
The app supports a maximum of **25 simultaneous alarms** to ensure optimal performance and prevent resource exhaustion.

### Alarm Scheduling
- Uses `flutter_local_notifications` for precise alarm scheduling
- Supports exact alarm timing with `AndroidScheduleMode.exactAllowWhileIdle`
- Automatically reschedules repeating alarms after they ring
- Persists alarm schedules across app restarts

### Repeat Logic
- **Daily**: Rings every day at the specified time
- **Weekly**: Rings only on selected weekdays
- **Custom**: Rings on specific dates selected by the user
- **One-time**: Rings once at the specified date and time

### Voice Recording
- Records audio in AAC LC format
- Stores recordings in app documents directory
- Automatically manages file cleanup when alarms are deleted
- Supports playback preview before saving

## Building for Production

### Android
```bash
flutter build apk --release
# Or for App Bundle:
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Troubleshooting

### Alarms Not Ringing
1. Ensure the app has notification permissions
2. Check if the alarm is enabled (switch is on)
3. Verify the next alarm time is in the future
4. On Android: Check battery optimization settings
5. On iOS: Ensure the app has background processing enabled

### Voice Recording Issues
1. Grant microphone permission in device settings
2. Ensure sufficient storage space
3. Check device audio input is working

### Notification Issues on Android 13+
- Grant "Alarms & reminders" permission in app settings
- Enable "Exact alarm" permission

## Future Enhancements

Potential features for future versions:
- Multiple snooze duration options
- Alarm volume control
- Fade-in alarm sound
- Custom alarm tones (not just voice)
- Alarm statistics and history
- Backup and restore functionality
- Widget for quick alarm access

## License

This project is open source and available for educational and personal use.

## Support

For issues, questions, or contributions, please refer to the project repository.
