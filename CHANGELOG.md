# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
