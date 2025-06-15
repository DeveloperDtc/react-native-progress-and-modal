import { NitroModules } from 'react-native-nitro-modules';
import type {
  LottieLoadingParams,
  ProgressAndModal as ProgressAndModalType,
  ToastParams,
} from './ProgressAndModal.nitro';

const ProgressAndModal =
  NitroModules.createHybridObject<ProgressAndModalType>('ProgressAndModal');

export type { LottieLoadingParams, ToastParams };

export const showLoading = (params?: LottieLoadingParams) => {
  if (params) {
    ProgressAndModal.showLottie(params);
  } else {
    ProgressAndModal.showLoading();
  }
};

export const hideLoading = (params?: LottieLoadingParams) => {
  if (params) {
    ProgressAndModal.hideLottie(params);
  } else {
    ProgressAndModal.hideLoading();
  }
};

export const forceHideLoading = () => {
  ProgressAndModal.forceHideLoading();
};

export const showToast = (params: ToastParams) => {
  ProgressAndModal.showToast(params);
};
