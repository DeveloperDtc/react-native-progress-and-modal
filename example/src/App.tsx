import { configure, hideLoading, hideLottie, showLoading, showLottie, showToast } from '@datacomvn/progress-and-modal';
import { useState } from 'react';
import { Button, KeyboardAvoidingView, Platform, ScrollView, StyleSheet, TextInput, View } from 'react-native';

configure({
  backgroundAlpha: 0.25,
  indicatorColor: '#FFFFFF',
});

function HomeScreen() {
  const [inputText, setInputText] = useState('');

  const _showLoading = () => {
    showLoading();
    setTimeout(() => {
      hideLoading();
    }, 1200);
  };

  const _showLottie = () => {
    showLottie({
      lottie: require('./assets/loading.json'),
      title: 'Loading...',
      subtitle: 'Please wait...',
    });

    setTimeout(() => {
      hideLottie({
        lottie: require('./assets/done.json'),
        title: 'Done!',
        subtitle: 'Operation completed',
      });
    }, 3000);
  };

  const _showToast = () => {
    showToast({
      message: 'Hello',
      backgroundColor: '#FF00003B',
      textColor: '#FFFFFF',
      image: require('./assets/success.png'),
      imageSize: 24,
    });
  };

  const _showToastWithKeyboard = () => {
    showToast({
      message: 'Toast with keyboard open! 🎉',
      backgroundColor: '#4CAF50',
      textColor: '#FFFFFF',
      duration: 3000,
    });
  };

  return (
    <KeyboardAvoidingView
      style={styles.container}
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
      keyboardVerticalOffset={Platform.OS === 'ios' ? 0 : 20}
    >
      <ScrollView contentContainerStyle={styles.scrollContent} keyboardShouldPersistTaps="handled">
        <TextInput
          style={styles.input}
          placeholder="Type here to open keyboard..."
          value={inputText}
          onChangeText={setInputText}
          placeholderTextColor="#999"
        />
        <View style={styles.buttonContainer}>
          <Button title="Show Loading" onPress={_showLoading} />
        </View>
        <View style={styles.buttonContainer}>
          <Button title="Show Lottie" onPress={_showLottie} />
        </View>
        <View style={styles.buttonContainer}>
          <Button title="Show Toast" onPress={_showToast} />
        </View>
        <View style={styles.buttonContainer}>
          <Button title="Show Toast (Keyboard Test)" onPress={_showToastWithKeyboard} />
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}

export default function App() {
  return <HomeScreen />;
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  scrollContent: {
    flexGrow: 1,
    alignItems: 'center',
    justifyContent: 'center',
    padding: 20,
    gap: 20,
  },
  input: {
    width: '100%',
    maxWidth: 300,
    height: 50,
    borderWidth: 1,
    borderColor: '#ccc',
    borderRadius: 8,
    paddingHorizontal: 15,
    fontSize: 16,
    backgroundColor: '#fff',
    marginBottom: 10,
  },
  buttonContainer: {
    width: '100%',
    maxWidth: 300,
    marginVertical: 5,
  },
});
