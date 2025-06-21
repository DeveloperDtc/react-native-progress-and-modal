# @datacomvn/progress-and-modal

Thư viện hiển thị Progress Loading, Lottie Loading và Toast dành cho React Native (ứng dụng B2C Datacom Vietnam), sử dụng Nitro Modules.

## 🔧 Cài đặt

1. Cài đặt package chính và Nitro Modules:

```bash
npm install @datacomvn/progress-and-modal react-native-nitro-modules
# hoặc
yarn add @datacomvn/progress-and-modal react-native-nitro-modules
```

2. (iOS) Cài pods:

```bash
cd ios && pod install
```

> Chú ý: `react-native-nitro-modules` là bắt buộc vì thư viện này dựa trên Nitro Modules. Xem chi tiết tại: https://nitro.margelo.com/.

## 🚀 Sử dụng

### Import

```js
import {
  configure,
  showLoading,
  hideLoading,
  showToast,
} from '@datacomvn/progress-and-modal';
```

### 0. Cấu hình (Tùy chọn)

Sử dụng `configure` để tùy chỉnh giao diện loading:

```js
configure({
  backgroundAlpha: 0.3,        // độ trong suốt của background (0.0 - 1.0), mặc định 0.16
  indicatorColor: '#FF5722',   // màu của loading indicator, mặc định '#666666'
});
```

#### ConfigParams

- `backgroundAlpha` (number, tùy chọn): độ trong suốt của background overlay (0.0 - 1.0), mặc định 0.16
- `indicatorColor` (string, tùy chọn): mã màu hex cho loading indicator, mặc định '#666666'

> **Lưu ý**: Cấu hình này sẽ áp dụng cho tất cả các loading view được hiển thị sau khi gọi `configure()`.

### 1. Hiển thị Loading mặc định

- `showLoading()`: hiển thị spinner ở giữa màn hình với nền mờ.
- `hideLoading()`: ẩn spinner.

```js
showLoading();
// Thực hiện công việc...
hideLoading();
```

### 2. Hiển thị và ẩn Lottie Loading

Nếu muốn dùng animation Lottie (native), truyền tham số `LottieLoadingParams`:

```js
// showLoading với Lottie
showLoading({
  lottie: 'my_lottie_file',  // tên file Lottie trong native
  title: 'Đang tải',         // (tùy chọn) tiêu đề
  subtitle: 'Vui lòng chờ',   // (tùy chọn) phụ đề
});

// hideLoading với Lottie (chỉ cần tên file)
hideLoading({ lottie: 'my_lottie_file' });
```

#### LottieLoadingParams

- `lottie` (string, bắt buộc): tên file Lottie phía native.
- `title` (string, tùy chọn): tiêu đề hiển thị dưới animation.
- `subtitle` (string, tùy chọn): phụ đề hiển thị bên dưới tiêu đề.

### 3. Hiển thị Toast

Sử dụng `showToast` với tham số `ToastParams`:

```js
showToast({
  message: 'Đã lưu thành công',      // nội dung toast
  backgroundColor: '#4CAF50',        // màu nền
  textColor: '#FFFFFF',              // màu chữ
  fontSize: 16,                      // kích thước chữ (dp), tùy chọn
  image: 'my_image_name',            // tên file ảnh trong native (png, jpg), tùy chọn
  imageSize: 32,                     // kích thước ảnh (dp), mặc định 24
  duration: 3000,                    // thời gian hiển thị (ms), mặc định 2000
});
```

#### ToastParams

- `message` (string, bắt buộc): nội dung toast.
- `backgroundColor` (string, bắt buộc): mã màu nền (hex hoặc tên màu).
- `textColor` (string, bắt buộc): mã màu chữ.
- `fontSize` (number, tùy chọn): kích thước chữ (dp), mặc định theo style.
- `image` (string, tùy chọn): tên file ảnh trong native (png, jpg). Nếu không truyền, không hiển thị ảnh.
- `imageSize` (number, tùy chọn): kích thước ảnh (dp), mặc định 24.
- `duration` (number, tùy chọn): thời gian hiển thị (ms), mặc định 2000.

#### Cấu hình ảnh cho Toast

Để sử dụng tham số `image`, bạn cần thêm file ảnh vào native project:

##### Android

1. Tạo các thư mục cho từng density trong `res` (nếu chưa có):
   ```bash
   mkdir -p android/app/src/main/res/drawable-mdpi \
            android/app/src/main/res/drawable-hdpi \
            android/app/src/main/res/drawable-xhdpi \
            android/app/src/main/res/drawable-xxhdpi \
            android/app/src/main/res/drawable-xxxhdpi
   ```
2. Sao chép các file ảnh (`.png`, `.jpg`, ...) với cùng tên vào từng thư mục tương ứng (ví dụ: `ic_my_icon.png`).
3. Chạy lại ứng dụng:
   ```bash
   npm run android
   # hoặc
   yarn android
   ```

##### iOS

1. Mở Xcode và chọn project của bạn.
2. Mở `Assets.xcassets`, chuột phải chọn `New Image Set`.
3. Đặt tên Image Set trùng với giá trị `image` (không cần extension).
4. Kéo thả các file ảnh (`.png`, `.jpg`) vào Image Set.
5. Chạy lại ứng dụng:
   ```bash
   npx pod-install ios
   npm run ios
   # hoặc
   yarn ios
   ```

## 📋 Ví dụ đầy đủ

```js
import React from 'react';
import { View, Button } from 'react-native';
import { 
  configure, 
  showLoading, 
  hideLoading, 
  showToast 
} from '@datacomvn/progress-and-modal';

export default function App() {
  // Cấu hình tùy chỉnh (tùy chọn)
  React.useEffect(() => {
    configure({
      backgroundAlpha: 0.3,
      indicatorColor: '#FF5722',
    });
  }, []);

  const handlePress = () => {
    showLoading();
    setTimeout(() => {
      hideLoading();
      showToast({
        message: 'Xong rồi!',
        backgroundColor: '#2196F3',
        textColor: '#FFFFFF',
      });
    }, 2000);
  };

  return (
    <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
      <Button title="Bắt đầu" onPress={handlePress} />
    </View>
  );
}
```

## 🤝 Contributing

Xem hướng dẫn chi tiết trong [CONTRIBUTING.md](CONTRIBUTING.md).

## 📝 License

MIT

---

Made with [create-react-native-library](https://github.com/callstack/react-native-builder-bob)

## ⚙️ Cấu hình Lottie

Để sử dụng `showLoading` và `hideLoading` với Lottie animation, bạn cần thêm file JSON Lottie vào native project:

### Android

1. Tạo thư mục `assets/lotties` trong `android/app/src/main/` (nếu chưa có):
   ```bash
   mkdir -p android/app/src/main/assets/lotties
   ```
2. Sao chép các file `.json` Lottie vào thư mục trên.
3. Chạy lại ứng dụng:
   ```bash
   npm run android
   # hoặc
   yarn android
   ```

### iOS

1. Mở Xcode và chọn project của bạn.
2. Chuột phải vào thư mục `Resources`, chọn `New Group` và đặt tên `lotties`.
3. Chuột phải vào nhóm `lotties`, chọn `Add Files to "YourProject"...`.
4. Chọn các file `.json` Lottie, bật `Copy items if needed`, nhấn `Add`.
5. Chạy lại ứng dụng:
   ```bash
   npx pod-install ios
   npm run ios
   # hoặc
   yarn ios
   ```
