# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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
