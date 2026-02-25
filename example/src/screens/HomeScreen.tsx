import type { NativeStackScreenProps } from '@react-navigation/native-stack';
import { useState } from 'react';
import {
    ScrollView,
    StatusBar,
    StyleSheet,
    Text,
    TextInput,
    View
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { ActionButton } from '../components/ActionButton';
import { Section } from '../components/Section';
import { useProgressActions } from '../hooks/useProgressActions';
import type { RootStackParamList } from '../navigation/types';

type Props = NativeStackScreenProps<RootStackParamList, 'Home'>;

export function HomeScreen({ navigation }: Props) {
  const [text, setText] = useState('');
  const { handleShowLoading, handleShowLottie, handleShowToast } = useProgressActions();

  return (
    <SafeAreaView style={styles.safeArea}>
      <StatusBar barStyle="dark-content" />
        <ScrollView contentContainerStyle={styles.scrollContent} keyboardShouldPersistTaps="handled">
          <View style={styles.header}>
            <Text style={styles.title}>Progress & Modal</Text>
            <Text style={styles.subtitle}>Native indicators for React Native</Text>
          </View>

          <Section title="Input Test">
            <TextInput
              style={styles.input}
              placeholder="Type to test keyboard..."
              value={text}
              onChangeText={setText}
              placeholderTextColor="#94A3B8"
            />
          </Section>

          <Section title="Components">
            <ActionButton title="Native Loading" onPress={handleShowLoading} />
            <ActionButton
              title="Lottie Animation"
              onPress={handleShowLottie}
              color="#F59E0B"
            />
            <ActionButton
              title="Toast Notification"
              onPress={() => handleShowToast()}
              color="#10B981"
            />
          </Section>

          <Section title="Navigation">
            <ActionButton
              title="Open FormSheet Modal"
              onPress={() => navigation.navigate('Modal')}
              color="#8B5CF6"
            />
          </Section>
        </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: '#F8FAFC',
  },
  scrollContent: {
    padding: 24,
  },
  header: {
    marginBottom: 32,
    marginTop: 16,
  },
  title: {
    fontSize: 32,
    fontWeight: '800',
    color: '#0F172A',
    letterSpacing: -0.5,
  },
  subtitle: {
    fontSize: 16,
    color: '#64748B',
    marginTop: 4,
  },
  input: {
    backgroundColor: '#FFFFFF',
    borderWidth: 1,
    borderColor: '#E2E8F0',
    borderRadius: 12,
    padding: 16,
    fontSize: 16,
    color: '#0F172A',
  },
});
