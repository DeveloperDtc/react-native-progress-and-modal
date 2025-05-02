import type { HybridObject } from 'react-native-nitro-modules';

export type LottieLoadingParams = {
  /**
   * truyền tên của file lottie
   *
   * này là file ở phía native, muốn thêm 1 lottie thì phải thêm ở native. Đọc README
   */
  lottie: string;
  title?: string;
  subtitle?: string;
};

export interface ProgressAndModal
  extends HybridObject<{ ios: 'swift'; android: 'kotlin' }> {
  /**
   * hiện 1 cái xoay ở giữa màn hình, nền trong suốt, hơi mờ
   */
  showLoading(): void;
  /**
   * ẩn cái xoay ở giữa màn hình
   */
  hideLoading(): void;
  /**
   * hiện 1 cái lottie
   */
  showLottie(params: LottieLoadingParams): void;
  /**
   * ẩn cái lottie
   */
  hideLottie(params: LottieLoadingParams): void;
}
