import {
  hideLoading,
  showLoading,
  showToast,
} from '@datacomvn/progress-and-modal';
// import { NavigationContainer, useNavigation } from '@react-navigation/native';
// import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { Button, StyleSheet, View } from 'react-native';

function HomeScreen() {
  // const { navigate } = useNavigation();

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

  return (
    <View style={styles.container}>
      <Button title="Show Loading" onPress={_showLoading} />
      <Button title="Show Lottie" onPress={_showLottie} />
      <Button title="Show Toast" onPress={_showToast} />

      {/* <Button
        title="Nav to FormSheet"
        // @ts-ignore
        onPress={() => navigate('FormSheet')}
      /> */}
    </View>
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
    alignItems: 'center',
    justifyContent: 'center',
    rowGap: 30,
  },
});
