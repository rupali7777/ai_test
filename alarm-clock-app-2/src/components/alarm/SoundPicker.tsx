import React, { memo, useCallback, useState, useRef } from 'react';
import {
  View,
  Text,
  StyleSheet,
  Pressable,
  Modal,
  FlatList,
  ListRenderItem,
} from 'react-native';
import Sound from 'react-native-sound';
import { AlarmSound } from '../../types/alarm.types';
import { DEFAULT_SOUNDS, COLORS, SPACING, TYPOGRAPHY, BORDER_RADIUS } from '../../constants';
import { Card, Icon, Button } from '../common';

interface SoundPickerProps {
  value: AlarmSound;
  onChange: (sound: AlarmSound) => void;
  customSounds?: AlarmSound[];
}

// Enable sound playback in silence mode
Sound.setCategory('Playback');

// Sound item component - memoized for list performance
const SoundItem = memo<{
  sound: AlarmSound;
  selected: boolean;
  isPlaying: boolean;
  onSelect: (sound: AlarmSound) => void;
  onPreview: (sound: AlarmSound) => void;
}>(({ sound, selected, isPlaying, onSelect, onPreview }) => {
  const handleSelect = useCallback(() => {
    onSelect(sound);
  }, [sound, onSelect]);

  const handlePreview = useCallback(() => {
    onPreview(sound);
  }, [sound, onPreview]);

  return (
    <Pressable
      onPress={handleSelect}
      style={[styles.soundItem, selected && styles.soundItemSelected]}
      accessibilityRole="radio"
      accessibilityState={{ checked: selected }}
    >
      <View style={styles.soundInfo}>
        <Text style={[styles.soundName, selected && styles.soundNameSelected]}>
          {sound.name}
        </Text>
        {sound.isCustom && (
          <Text style={styles.customBadge}>Custom</Text>
        )}
      </View>
      <View style={styles.soundActions}>
        <Pressable
          onPress={handlePreview}
          hitSlop={8}
          style={styles.previewButton}
          accessibilityLabel={isPlaying ? 'Stop preview' : 'Preview sound'}
        >
          <Icon
            name={isPlaying ? 'pause' : 'play'}
            size={20}
            color={COLORS.primary}
          />
        </Pressable>
        {selected && (
          <Icon name="check" size={20} color={COLORS.primary} />
        )}
      </View>
    </Pressable>
  );
});

const SoundPicker: React.FC<SoundPickerProps> = ({
  value,
  onChange,
  customSounds = [],
}) => {
  const [modalVisible, setModalVisible] = useState(false);
  const [playingId, setPlayingId] = useState<string | null>(null);
  const soundRef = useRef<Sound | null>(null);

  // Combine default and custom sounds
  const allSounds = [...DEFAULT_SOUNDS, ...customSounds];

  const stopSound = useCallback(() => {
    if (soundRef.current) {
      soundRef.current.stop();
      soundRef.current.release();
      soundRef.current = null;
    }
    setPlayingId(null);
  }, []);

  const handlePreview = useCallback(
    (sound: AlarmSound) => {
      // If same sound is playing, stop it
      if (playingId === sound.id) {
        stopSound();
        return;
      }

      // Stop any current playback
      stopSound();

      // Play new sound
      const newSound = new Sound(sound.uri, Sound.MAIN_BUNDLE, (error) => {
        if (error) {
          console.warn('Failed to load sound:', error);
          return;
        }

        newSound.play((success) => {
          if (!success) {
            console.warn('Sound playback failed');
          }
          stopSound();
        });
      });

      soundRef.current = newSound;
      setPlayingId(sound.id);
    },
    [playingId, stopSound]
  );

  const handleSelect = useCallback(
    (sound: AlarmSound) => {
      onChange(sound);
    },
    [onChange]
  );

  const openModal = useCallback(() => {
    setModalVisible(true);
  }, []);

  const closeModal = useCallback(() => {
    stopSound();
    setModalVisible(false);
  }, [stopSound]);

  const renderSoundItem: ListRenderItem<AlarmSound> = useCallback(
    ({ item }) => (
      <SoundItem
        sound={item}
        selected={value.id === item.id}
        isPlaying={playingId === item.id}
        onSelect={handleSelect}
        onPreview={handlePreview}
      />
    ),
    [value.id, playingId, handleSelect, handlePreview]
  );

  const keyExtractor = useCallback((item: AlarmSound) => item.id, []);

  return (
    <>
      {/* Sound Selection Button */}
      <Card onPress={openModal} padding="medium">
        <View style={styles.selector}>
          <View style={styles.selectorLeft}>
            <Icon name="music" size={20} color={COLORS.textSecondary} />
            <View style={styles.selectorInfo}>
              <Text style={styles.selectorLabel}>Sound</Text>
              <Text style={styles.selectorValue}>{value.name}</Text>
            </View>
          </View>
          <Icon name="chevron-right" size={20} color={COLORS.textTertiary} />
        </View>
      </Card>

      {/* Sound Selection Modal */}
      <Modal
        visible={modalVisible}
        animationType="slide"
        presentationStyle="pageSheet"
        onRequestClose={closeModal}
      >
        <View style={styles.modalContainer}>
          <View style={styles.modalHeader}>
            <Text style={styles.modalTitle}>Alarm Sound</Text>
            <Button
              title="Done"
              variant="ghost"
              size="small"
              onPress={closeModal}
            />
          </View>

          <FlatList
            data={allSounds}
            renderItem={renderSoundItem}
            keyExtractor={keyExtractor}
            contentContainerStyle={styles.soundList}
            showsVerticalScrollIndicator={false}
            // Performance optimizations
            removeClippedSubviews={true}
            maxToRenderPerBatch={10}
            windowSize={5}
            initialNumToRender={10}
          />
        </View>
      </Modal>
    </>
  );
};

const styles = StyleSheet.create({
  selector: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  selectorLeft: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: SPACING.md,
  },
  selectorInfo: {
    gap: 2,
  },
  selectorLabel: {
    ...TYPOGRAPHY.caption,
    color: COLORS.textSecondary,
  },
  selectorValue: {
    ...TYPOGRAPHY.body,
    color: COLORS.textPrimary,
  },
  modalContainer: {
    flex: 1,
    backgroundColor: COLORS.background,
  },
  modalHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: SPACING.md,
    paddingVertical: SPACING.md,
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: COLORS.separator,
  },
  modalTitle: {
    ...TYPOGRAPHY.title,
    color: COLORS.textPrimary,
  },
  soundList: {
    paddingVertical: SPACING.sm,
  },
  soundItem: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingVertical: SPACING.md,
    paddingHorizontal: SPACING.md,
    marginHorizontal: SPACING.md,
    marginVertical: SPACING.xs,
    borderRadius: BORDER_RADIUS.md,
    backgroundColor: COLORS.card,
  },
  soundItemSelected: {
    backgroundColor: COLORS.cardElevated,
    borderWidth: 1,
    borderColor: COLORS.primary,
  },
  soundInfo: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: SPACING.sm,
  },
  soundName: {
    ...TYPOGRAPHY.body,
    color: COLORS.textPrimary,
  },
  soundNameSelected: {
    color: COLORS.primary,
    fontWeight: '600',
  },
  customBadge: {
    ...TYPOGRAPHY.label,
    color: COLORS.primary,
    backgroundColor: COLORS.backgroundTertiary,
    paddingHorizontal: SPACING.sm,
    paddingVertical: 2,
    borderRadius: BORDER_RADIUS.sm,
  },
  soundActions: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: SPACING.md,
  },
  previewButton: {
    padding: SPACING.xs,
  },
});

export default memo(SoundPicker);
