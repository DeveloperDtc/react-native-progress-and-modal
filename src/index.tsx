import { NitroModules } from 'react-native-nitro-modules';
import type {
  LottieLoadingParams,
  ProgressAndModal as ProgressAndModalType,
} from './ProgressAndModal.nitro';

export const ProgressAndModal =
  NitroModules.createHybridObject<ProgressAndModalType>('ProgressAndModal');

export type { LottieLoadingParams };
