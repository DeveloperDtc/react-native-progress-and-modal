import { NitroModules } from 'react-native-nitro-modules';
import type { ProgressAndModal } from './ProgressAndModal.nitro';

const ProgressAndModalHybridObject =
  NitroModules.createHybridObject<ProgressAndModal>('ProgressAndModal');

export function multiply(a: number, b: number): number {
  return ProgressAndModalHybridObject.multiply(a, b);
}
