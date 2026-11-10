# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.4.0] - 2026-11-10

### Changed

- **Dependencies**: Nâng cấp `react-native` lên `0.88.1`, `react-native-nitro-modules` và `nitrogen` lên `0.37.2`.
- **Dependencies**: Cập nhật `@react-native/babel-preset`, `@react-native/eslint-config`, `@react-native/jest-preset` lên `0.88.1`, `react` lên `19.3.0`, `typescript` lên `6.0.3`.
- **Example App (Android)**: Nâng cấp Gradle Wrapper lên `9.0.0`, Android Gradle Plugin (AGP) lên `8.8.0`, cập nhật JNI adapter.
- **Example App (iOS)**: Hỗ trợ iOS scene lifecycle, cấu hình `post_install` ép deployment target tối thiểu `15.1` cho toàn bộ Pod targets (bao gồm cả resource bundles) và thiết lập C++17 cho `fmt`.


## [0.3.0] - 2026-03-23

### Changed

- **Dependencies**: Nâng cấp `react-native-nitro-modules` và `nitrogen` từ `0.33.9` lên `0.35.2`.
- **Dependencies**: Nâng cấp `react-native` từ `0.83.0` lên `0.83.2`.
- **Dependencies**: Cập nhật `@react-native/babel-preset`, `@react-native/eslint-config`, `@react-native/metro-config`, `@react-native/typescript-config` lên `0.83.2`.
- **Example App**: Cập nhật `@react-navigation/native` lên `7.1.34`, `@react-navigation/native-stack` lên `7.14.6`, `react-native-safe-area-context` lên `5.7.0`.

### Fixed

- **Config**: Cập nhật cú pháp `autolinking` trong `nitro.json` từ deprecated `"swift"/"kotlin"` sang syntax mới `"ios"/"android"` với `{ language, implementationClassName }` (yêu cầu của nitrogen ≥ 0.35.x).

## [0.2.1] - 2026-02-25

### Fixed

- Các bản vá nhỏ sau release 0.2.0.

## [0.2.0] - 2026-02-25

### Changed (Breaking Changes)
- **API Split**: Tách `showLottie` và `hideLottie` thành API riêng biệt thay vì dùng chung `showLoading`/`hideLoading`. Điều này giúp API tường minh hơn và tránh nhầm lẫn giữa spinner loading và lottie loading.

### Added
- **Major Refactor (Platform Architecture)**: Tách mã nguồn Native (Android/iOS) thành các Manager tập trung (`LoadingManager`, `LottieManager`, `ToastManager`, `ViewUtils`). Giảm kích thước file chính từ 800+ dòng xuống còn <100 dòng.

### Fixed
- **Android**: Sửa lỗi không hiển thị Done Lottie do việc load animation bất đồng bộ.
- **Android**: Khắc phục hiện tượng memory leak và state collision bằng cách chuyển state từ static (companion object) sang instance-level.
- **Android**: Đổi tên hàm `pxToDp` thành `dpToPx` để phản ánh đúng logic chuyển đổi.
- **iOS**: Sửa lỗi build scope window trong quá trình refactor.

### Improved
- Cải thiện quản lý render và logic animation trên cả hai nền tảng.
- Loại bỏ các mã nguồn không sử dụng và tối ưu hóa hiệu suất bridge.

## [0.1.19] - 2025-01-02

### Fixed
- iOS: Đảm bảo toast container luôn đè lên tất cả các loại screen (formsheet, modal, card, ...) bằng cách set `zPosition` và `bringSubviewToFront` để đồng bộ với behavior của `showLoading`.

## [0.1.18] - 2025-12-15

### Added
- Toast overlay container cho iOS & Android, tự động dịch theo keyboard/navigation bar ngay cả khi keyboard đã mở sẵn.
- Toast queue mới (tối đa 3 toast) với stacking, scale, shadow, z-index để toast mới nhất luôn nằm trên cùng.

### Changed
- iOS: Toast chuyển sang fade-in đơn giản, bỏ animation chồng chéo của Toast-Swift.
- Android: Thay Snackbar bằng view tùy chỉnh, bảo đảm đồng bộ UX với iOS và tránh bị nav/keyboard che.
- Cập nhật `react-native-nitro-modules` lên bản 0.29.6 và đồng bộ lại native bridge.

## [0.1.17] - 2025-09-26

### Changed
- Cập nhật phiên bản Nitro Modules 0.29.6.

### Added
- Android: Hỗ trợ 16 KB page size cho native libraries [Support 16 KB page sizes](https://developer.android.com/guide/practices/page-sizes).

---

## Version Links

[Unreleased]: https://github.com/DeveloperDtc/react-native-progress-and-modal/compare/v0.3.0...HEAD
[0.3.0]: https://github.com/DeveloperDtc/react-native-progress-and-modal/compare/v0.2.1...v0.3.0
[0.2.1]: https://github.com/DeveloperDtc/react-native-progress-and-modal/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/DeveloperDtc/react-native-progress-and-modal/releases/tag/v0.2.0
[0.1.19]: https://github.com/DeveloperDtc/react-native-progress-and-modal/releases/tag/v0.1.19
[0.1.18]: https://github.com/DeveloperDtc/react-native-progress-and-modal/releases/tag/v0.1.18
[0.1.17]: https://github.com/DeveloperDtc/react-native-progress-and-modal/releases/tag/v0.1.17
