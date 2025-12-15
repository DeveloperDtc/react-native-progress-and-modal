import {
  configure,
  hideLoading,
  showLoading,
  showToast,
} from '@datacomvn/progress-and-modal';
// import { NavigationContainer, useNavigation } from '@react-navigation/native';
// import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { useState } from 'react';
import {
  Button,
  KeyboardAvoidingView,
  Platform,
  ScrollView,
  StyleSheet,
  TextInput,
  View,
} from 'react-native';

configure({
  backgroundAlpha: 0.25,
  indicatorColor: '#FFFFFF',
});

function HomeScreen() {
  // const { navigate } = useNavigation();
  const [inputText, setInputText] = useState('');

  const _showLoading = () => {
    showLoading();

    setTimeout(() => {
      hideLoading();
    }, 1200);
  };

  const _showLottie = () => {
    showLoading({
      lottie: 'loading',
      title: 'Loading...',
      subtitle: 'Please wait...',
    });

    setTimeout(() => {
      hideLoading({
        lottie: 'failed',
        title: 'Failed',
        subtitle: 'Please try again',
      });
    }, 3000);
  };

  const _showToast = () => {
    showToast({
      message: 'Hello',
      backgroundColor: '#FF00003B',
      textColor: '#FFFFFF',
    });
  };

  const _showToastWithKeyboard = () => {
    // Show toast when keyboard is open to test keyboard handling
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
      <ScrollView
        contentContainerStyle={styles.scrollContent}
        keyboardShouldPersistTaps="handled"
      >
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
          <Button
            title="Show Toast (Keyboard Test)"
            onPress={_showToastWithKeyboard}
          />
        </View>

        {/* <Button
          title="Nav to FormSheet"
          // @ts-ignore
          onPress={() => navigate('FormSheet')}
        /> */}
      </ScrollView>
    </KeyboardAvoidingView>
  );
}

// function FormSheetScreen() {
//   // const { goBack } = useNavigation();

//   const _showLoading = () => {
//     showLoading();

//     setTimeout(() => {
//       hideLoading();
//     }, 1200);
//   };

//   const _showLottie = () => {
//     showLoading({
//       lottie: 'loading',
//       title: 'Loading...',
//       subtitle: 'Please wait...',
//     });

//     setTimeout(() => {
//       hideLoading({
//         lottie: 'done',
//         title: 'Failed',
//         subtitle: 'Please try again',
//       });
//     }, 3000);
//   };

//   // const _showConfirmModal = () => {
//   //   showConfirmModal({
//   //     image: 'alert_circle',
//   //     title: 'Xuất vé lỗi',
//   //     subtitle: 'Kiểm tra lại thông tin dưới đây',
//   //     errorCode: '1234567890',
//   //     errorMessage: 'Lỗi khi xuất vé',
//   //     notice: 'Lưu ý: Vui lòng kiểm tra lại thông tin dưới đây',
//   //     moreInfo: 'Chi tiết lỗi: Vui lòng kiểm tra lại thông tin dưới đây',
//   //     cancelText: 'Đóng',
//   //   });
//   // };

//   const _showToast = () => {
//     showToast({
//       message: 'Hello',
//       backgroundColor: '#FF00003B',
//       textColor: '#FFFFFF',
//     });
//   };

//   return (
//     <View style={styles.container}>
//       <Button title="Show Loading" onPress={_showLoading} />
//       <Button title="Show Lottie" onPress={_showLottie} />
//       <Button title="Show Toast" onPress={_showToast} />
//       <Button title="Back" onPress={goBack} />
//     </View>
//   );
// }

// const Stack = createNativeStackNavigator();

// function RootStack() {
//   return (
//     <Stack.Navigator>
//       <Stack.Screen name="Home" component={HomeScreen} />
//       <Stack.Screen
//         name="FormSheet"
//         component={FormSheetScreen}
//         options={{ presentation: 'formSheet', sheetAllowedDetents: [1.0] }}
//       />
//     </Stack.Navigator>
//   );
// }

export default function App() {
  return (
    <HomeScreen />
    // <NavigationContainer>
    //   <RootStack />
    // </NavigationContainer>
  );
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
