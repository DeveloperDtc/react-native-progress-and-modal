import { NitroModules } from 'react-native-nitro-modules';
import type {
  PAM_ConfigParams,
  PAM_LottieLoadingParams,
  ProgressAndModal as ProgressAndModalType,
  PAM_ToastParams,
} from './ProgressAndModal.nitro';

const ProgressAndModal =
  NitroModules.createHybridObject<ProgressAndModalType>('ProgressAndModal');

export type { PAM_ConfigParams, PAM_LottieLoadingParams, PAM_ToastParams };

export const showLoading = (params?: PAM_LottieLoadingParams) => {
  if (params) {
    ProgressAndModal.showLottie(params);
  } else {
    ProgressAndModal.showLoading();
  }
};

export const hideLoading = (params?: PAM_LottieLoadingParams) => {
  if (params) {
    ProgressAndModal.hideLottie(params);
  } else {
    ProgressAndModal.hideLoading();
  }
};

export const forceHideLoading = () => {
  ProgressAndModal.forceHideLoading();
};

export const showToast = (params: PAM_ToastParams) => {
  ProgressAndModal.showToast(params);
};

export const configure = (params: PAM_ConfigParams) => {
  ProgressAndModal.configure(params);
};
