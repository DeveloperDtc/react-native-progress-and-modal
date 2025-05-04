import { hideLoading, showLoading } from '@datacomvn/progress-and-modal';
import { Button, StyleSheet, View } from 'react-native';

function HomeScreen() {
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

  return (
    <View style={styles.container}>
      <Button title="Show Loading" onPress={_showLoading} />
      <Button title="Show Lottie" onPress={_showLottie} />

      {/* <Button
        title="Nav to FormSheet"
        // @ts-ignore
        onPress={() => navigation.navigate('FormSheet')}
      /> */}
    </View>
  );
}

// function FormSheetScreen() {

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

//   const _showConfirmModal = () => {
//     showConfirmModal({
//       image: 'alert_circle',
//       title: 'Xuất vé lỗi',
//       subtitle: 'Kiểm tra lại thông tin dưới đây',
//       errorCode: '1234567890',
//       errorMessage: 'Lỗi khi xuất vé',
//       notice: 'Lưu ý: Vui lòng kiểm tra lại thông tin dưới đây',
//       moreInfo: 'Chi tiết lỗi: Vui lòng kiểm tra lại thông tin dưới đây',
//       cancelText: 'Đóng',
//     });
//   };

//   return (
//     <View style={styles.container}>
//       <Button title="Show Loading" onPress={_showLoading} />
//       <Button title="Show Lottie" onPress={_showLottie} />
//       <Button title="Show Confirm Modal" onPress={_showConfirmModal} />
//       <Button title="Back" onPress={() => navigation.goBack()} />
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
//         options={{presentation: 'formSheet', sheetAllowedDetents: [1.0]}}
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
