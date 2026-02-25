import { configure } from '@datacomvn/progress-and-modal';
import { NavigationContainer } from '@react-navigation/native';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { RootNavigator } from './navigation/RootNavigator';

// --- Configuration ---
configure({
  backgroundAlpha: 0.3,
  indicatorColor: '#3B82F6', // Modern blue
});

export default function App() {
  return (
    <SafeAreaProvider>
      <NavigationContainer>
        <RootNavigator />
      </NavigationContainer>
    </SafeAreaProvider>
  );
}
