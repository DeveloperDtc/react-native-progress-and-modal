import { StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { ActionButton } from '../components/ActionButton';
import { useProgressActions } from '../hooks/useProgressActions';

export function ModalScreen() {
  const { handleShowLoading, handleShowToast } = useProgressActions();
  const insets = useSafeAreaInsets();

  return (
    <View style={[styles.modalContent, { paddingBottom: Math.max(insets.bottom, 24) }]}>
      <Text style={styles.modalTitle}>FormSheet Modal</Text>
      <Text style={styles.modalDescription}>
        Test if loading and toasts display correctly on top of this sheet.
      </Text>

      <View style={styles.modalActions}>
        <ActionButton title="Show Loading" onPress={handleShowLoading} />
        <ActionButton
          title="Show Toast"
          onPress={() => handleShowToast('Toast from Modal!')}
          color="#10B981"
        />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  modalContent: {
    padding: 24,
    paddingTop: 40,
    alignItems: 'center',
  },
  modalTitle: {
    fontSize: 24,
    fontWeight: '800',
    color: '#0F172A',
    marginBottom: 8,
  },
  modalDescription: {
    fontSize: 16,
    color: '#64748B',
    textAlign: 'center',
    marginBottom: 32,
    lineHeight: 24,
  },
  modalActions: {
    width: '100%',
    gap: 12,
  },
});
