import { Image, type ImageSourcePropType } from 'react-native';
import { NitroModules } from 'react-native-nitro-modules';
import type {
  PAM_ConfigParams,
  PAM_LottieLoadingParams,
  PAM_NativeAssetSource,
  PAM_ToastParams,
  ProgressAndModal as ProgressAndModalType,
} from './ProgressAndModal.nitro';

const ProgressAndModal = NitroModules.createHybridObject<ProgressAndModalType>('ProgressAndModal');

export type { PAM_ConfigParams, PAM_LottieLoadingParams, PAM_NativeAssetSource, PAM_ToastParams };

export type PAM_LottieParams = Omit<PAM_LottieLoadingParams, 'lottie'> & {
  lottie: ImageSourcePropType | any;
};

// For JSON require, react-native Metro might not resolve it properly through Image.resolveAssetSource
// We need to handle when `require('lottie.json')` returns a number (resource id) or an object
const resolveAsset = (source: ImageSourcePropType | any): PAM_NativeAssetSource | undefined => {
  if (!source) return undefined;

  // 1. Fallback for Raw Lottie JSON objects from require('./animation.json')
  if (typeof source === 'object' && !source.uri && source.v && source.layers) {
    // This is clearly a raw Lottie JSON object, stringify it
    return { uri: JSON.stringify(source) } as PAM_NativeAssetSource;
  }

  // 2. Normal resolve via React Native Image
  const resolved = Image.resolveAssetSource(source);
  if (resolved) {
    return resolved as PAM_NativeAssetSource;
  }

  // 3. Fallback for custom objects with URI
  if (typeof source === 'object' && source.uri) {
    return source as PAM_NativeAssetSource;
  }

  // 4. Fallback for raw internal string bundle names
  if (typeof source === 'string') {
    return { uri: source } as PAM_NativeAssetSource;
  }

  return undefined;
};

/** Hiện spinner loading ở giữa màn hình */
export const showLoading = () => {
  ProgressAndModal.showLoading();
};

/** Ẩn spinner loading */
export const hideLoading = () => {
  ProgressAndModal.hideLoading();
};

/** Ẩn spinner loading, bất kể có bao nhiêu lần showLoading được gọi */
export const forceHideLoading = () => {
  ProgressAndModal.forceHideLoading();
};

/** Hiện Lottie animation ở giữa màn hình */
export const showLottie = (params: PAM_LottieParams) => {
  const lottieAsset = resolveAsset(params.lottie)!;
  ProgressAndModal.showLottie({
    ...params,
    lottie: lottieAsset,
  });
};

/** Ẩn Lottie animation với done animation rồi tự động đóng */
export const hideLottie = (params: PAM_LottieParams) => {
  const lottieAsset = resolveAsset(params.lottie)!;
  ProgressAndModal.hideLottie({
    ...params,
    lottie: lottieAsset,
  });
};

export const showToast = (params: Omit<PAM_ToastParams, 'image'> & { image?: ImageSourcePropType | any }) => {
  let imageAsset: PAM_NativeAssetSource | undefined;
  if (params.image) {
    imageAsset = resolveAsset(params.image);
  }

  ProgressAndModal.showToast({
    ...params,
    image: imageAsset,
  });
};

export const configure = (params: PAM_ConfigParams) => {
  ProgressAndModal.configure(params);
};
