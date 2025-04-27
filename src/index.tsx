import { NitroModules } from 'react-native-nitro-modules';
import type { ProgressAndModal as ProgressAndModalType } from './ProgressAndModal.nitro';

export const ProgressAndModal =
  NitroModules.createHybridObject<ProgressAndModalType>('ProgressAndModal');

export * from './type.d';
