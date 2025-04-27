import { ProgressAndModal } from '@datacomvn/progress-and-modal';
import { NavigationContainer, useNavigation } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { Button, StyleSheet, View } from 'react-native';

function HomeScreen() {
  const navigation = useNavigation();

  const showLoading = () => {
    ProgressAndModal.showLoading();

    setTimeout(() => {
      ProgressAndModal.hideLoading();
    }, 1200);
  };

  const showLottie = () => {
    ProgressAndModal.showLottie({
      lottie: 'loading',
      title: 'Loading...',
      subtitle: 'Please wait...',
    });

    setTimeout(() => {
      ProgressAndModal.hideLottie({
        lottie: 'failed',
        title: 'Failed',
        subtitle: 'Please try again',
      });
    }, 3000);
  };

  return (
    <View style={styles.container}>
      <Button title="Show Loading" onPress={showLoading} />
      <Button title="Show Lottie" onPress={showLottie} />
      <Button
        title="Nav to FormSheet"
        // @ts-ignore
        onPress={() => navigation.navigate('FormSheet')}
      />
    </View>
  );
}

function FormSheetScreen() {
  const navigation = useNavigation();

  const showLoading = () => {
    ProgressAndModal.showLoading();

    setTimeout(() => {
      ProgressAndModal.hideLoading();
    }, 1200);
  };

  const showLottie = () => {
    ProgressAndModal.showLottie({
      lottie: 'loading',
      title: 'Loading...',
      subtitle: 'Please wait...',
    });

    setTimeout(() => {
      ProgressAndModal.hideLottie({
        lottie: 'done',
        title: 'Failed',
        subtitle: 'Please try again',
      });
    }, 3000);
  };

  return (
    <View style={styles.container}>
      <Button title="Show Loading" onPress={showLoading} />
      <Button title="Show Lottie" onPress={showLottie} />
      <Button title="Back" onPress={() => navigation.goBack()} />
    </View>
  );
}

const Stack = createNativeStackNavigator();

function RootStack() {
  return (
    <Stack.Navigator>
      <Stack.Screen name="Home" component={HomeScreen} />
      <Stack.Screen
        name="FormSheet"
        component={FormSheetScreen}
        options={{ presentation: 'formSheet', sheetAllowedDetents: [1.0] }}
      />
    </Stack.Navigator>
  );
}

export default function App() {
  return (
    <NavigationContainer>
      <RootStack />
    </NavigationContainer>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    rowGap: 30,
  },
});
