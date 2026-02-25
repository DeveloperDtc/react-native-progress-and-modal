import { useCallback } from 'react';
import {
  hideLoading,
  hideLottie,
  showLoading,
  showLottie,
  showToast,
} from '@datacomvn/progress-and-modal';

export const useProgressActions = () => {
  const handleShowLoading = useCallback(() => {
    showLoading();
    setTimeout(hideLoading, 1500);
  }, []);

  const handleShowLottie = useCallback(() => {
    showLottie({
      lottie: require('../assets/loading.json'),
      title: 'Processing...',
      subtitle: 'Almost there',
    });

    setTimeout(() => {
      hideLottie({
        lottie: require('../assets/done.json'),
        title: 'Success!',
        subtitle: 'Everything is ready',
      });
    }, 2500);
  }, []);

  const handleShowToast = useCallback((message: string = 'Success!') => {
    showToast({
      message,
      backgroundColor: '#10B981', // Emerald 500
      textColor: '#FFFFFF',
      duration: 2000,
    });
  }, []);

  return { handleShowLoading, handleShowLottie, handleShowToast };
};
