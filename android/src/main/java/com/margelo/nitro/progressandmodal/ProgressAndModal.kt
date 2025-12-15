package com.margelo.nitro.progressandmodal

import android.app.Activity
import android.content.Context
import android.view.Gravity
import android.view.ViewGroup
import android.view.animation.AlphaAnimation
import android.view.animation.Animation
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.TextView
import androidx.core.graphics.toColorInt
import com.airbnb.lottie.LottieAnimationView
import com.airbnb.lottie.LottieDrawable
import com.facebook.proguard.annotations.DoNotStrip
import com.margelo.nitro.NitroModules
import android.util.TypedValue
import androidx.core.content.ContextCompat
import com.google.android.material.snackbar.Snackbar
import android.view.View
import android.content.res.ColorStateList
import android.view.WindowInsets
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import android.os.Handler
import android.os.Looper
import androidx.appcompat.widget.LinearLayoutCompat
import android.graphics.drawable.GradientDrawable
import android.widget.ImageView
import android.view.animation.AccelerateDecelerateInterpolator

@DoNotStrip
class ProgressAndModal : HybridProgressAndModalSpec() {
  private val loadingViewTag = 9999
  private val lottieViewTag = 9998
  private val toastContainerTag = 9997

  companion object {
    private var loadingCount: Int = 0
    private var backgroundColor: String = "#29000000"
    private var indicatorColor: String = "#666666"

    // Toast queue state
    private val toastQueue: MutableList<View> = mutableListOf()
    private val toastTimers: MutableMap<View, Runnable> = mutableMapOf()
    private val handler = Handler(Looper.getMainLooper())
    private var toastContainer: FrameLayout? = null

    // Utility to get navigation bar height (fallback)
    private fun getNavigationBarHeight(activity: Activity): Int {
      val resId = activity.resources.getIdentifier("navigation_bar_height", "dimen", "android")
      return if (resId > 0) activity.resources.getDimensionPixelSize(resId) else 0
    }
  }

  private fun getActivity(): Activity? {
    val context = NitroModules.applicationContext ?: return null
    return context.currentActivity
  }

  private fun showViewWithAnimation(view: android.view.View) {
    val fadeIn = AlphaAnimation(0f, 1f)
    fadeIn.duration = 250
    fadeIn.fillAfter = true
    view.startAnimation(fadeIn)
  }

  private fun hideViewWithAnimation(view: android.view.View, onComplete: () -> Unit) {
    val fadeOut = AlphaAnimation(1f, 0f)
    fadeOut.duration = 250
    fadeOut.fillAfter = true
    fadeOut.setAnimationListener(object : Animation.AnimationListener {
      override fun onAnimationStart(animation: Animation?) {}
      override fun onAnimationRepeat(animation: Animation?) {}
      override fun onAnimationEnd(animation: Animation?) {
        onComplete()
      }
    })
    view.startAnimation(fadeOut)
  }

  fun pxToDp(context: Context, px: Float): Float {
    return TypedValue.applyDimension(
      TypedValue.COMPLEX_UNIT_DIP,
      px,
      context.resources.displayMetrics
    )
  }

  override fun configure(params: PAM_ConfigParams) {
    params.backgroundAlpha?.let { alpha ->
      val alphaValue = (alpha * 255).toInt()
      backgroundColor = "#${String.format("%02X", alphaValue)}000000"
    }

    params.indicatorColor?.let { color ->
      indicatorColor = color
    }

    // Khởi tạo container và listener insets sớm khi app start (nếu có activity)
    getActivity()?.let { activity ->
      activity.runOnUiThread {
        ensureToastContainer(activity)
      }
    }
  }

  override fun showLoading() {
    val activity = getActivity() ?: return
    activity.runOnUiThread {
      loadingCount++
      if (loadingCount == 1) {
        val rootView = activity.window.decorView as ViewGroup

        // Remove existing loading view if present
        rootView.findViewWithTag<FrameLayout>(loadingViewTag)?.let {
          rootView.removeView(it)
        }

        val loadingView = FrameLayout(activity).apply {
          tag = loadingViewTag
          setBackgroundColor(backgroundColor.toColorInt())
          isClickable = true
          isFocusable = true
          layoutParams = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
          ).apply {
            gravity = Gravity.CENTER  // Canh giữa loadingView
          }
        }

        val progressBar = ProgressBar(activity).apply {
          layoutParams = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.WRAP_CONTENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
          ).apply {
            gravity = Gravity.CENTER
          }
          indeterminateTintList = ColorStateList.valueOf(indicatorColor.toColorInt())
        }

        loadingView.addView(progressBar)
        rootView.addView(loadingView)
        showViewWithAnimation(loadingView)
      }
    }
  }

  override fun hideLoading() {
    val activity = getActivity() ?: return
    activity.runOnUiThread {
      if (loadingCount > 0) {
        loadingCount--
        if (loadingCount == 0) {
          val rootView = activity.window.decorView as ViewGroup
          rootView.findViewWithTag<FrameLayout>(loadingViewTag)?.let { loadingView ->
            hideViewWithAnimation(loadingView) {
              rootView.removeView(loadingView)
            }
          }
        }
      }
    }
  }

  override fun forceHideLoading() {
    val activity = getActivity() ?: return
    activity.runOnUiThread {
      loadingCount = 0
      val rootView = activity.window.decorView as ViewGroup
      rootView.findViewWithTag<FrameLayout>(loadingViewTag)?.let { loadingView ->
        hideViewWithAnimation(loadingView) {
          rootView.removeView(loadingView)
        }
      }
    }
  }

  override fun showLottie(params: PAM_LottieLoadingParams) {
    val activity = getActivity() ?: return
    activity.runOnUiThread {
      val rootView = activity.window.decorView as ViewGroup

      // Remove existing lottie view if present
      rootView.findViewWithTag<FrameLayout>(lottieViewTag)?.let {
        rootView.removeView(it)
      }

      val lottieView = FrameLayout(activity).apply {
        tag = lottieViewTag
        setBackgroundColor(backgroundColor.toColorInt())
        isClickable = true
        isFocusable = true
        layoutParams = FrameLayout.LayoutParams(
          ViewGroup.LayoutParams.MATCH_PARENT,
          ViewGroup.LayoutParams.MATCH_PARENT
        ).apply {
          gravity = Gravity.CENTER  // Canh giữa lottieView
        }
      }

      val containerView = LinearLayout(activity).apply {
        orientation = LinearLayout.VERTICAL
        background = android.graphics.drawable.GradientDrawable().apply {
          cornerRadius = pxToDp(activity, 12f)
          setColor("#F3F4F6".toColorInt())
        }
        layoutParams = FrameLayout.LayoutParams(
          ViewGroup.LayoutParams.WRAP_CONTENT,
          ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply {
          gravity = Gravity.CENTER  // Canh giữa containerView
        }
        setPadding(pxToDp(activity, 16f).toInt(), pxToDp(activity, 16f).toInt(), pxToDp(activity, 16f).toInt(), pxToDp(activity, 16f).toInt())
      }

      // Add Lottie animation
      val lottieFileName = if (params.lottie.endsWith(".json")) "lotties/${params.lottie}" else "lotties/${params.lottie}.json"
      val animationView = LottieAnimationView(activity).apply {
        tag = "animation"
        setAnimation(lottieFileName)
        repeatCount = LottieDrawable.INFINITE
        speed = 2f
        layoutParams = LinearLayout.LayoutParams(728, 288).apply {
          gravity = Gravity.CENTER_HORIZONTAL
          topMargin = pxToDp(activity, 8f).toInt()
        }
        playAnimation()
      }
      containerView.addView(animationView)

      // Add title if present
      if (params.title != null) {
        val titleView = TextView(activity).apply {
          tag = "title"
          text = params.title
          textSize = 20f
          setTextColor("#030712".toColorInt())
          gravity = Gravity.CENTER
          layoutParams = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.WRAP_CONTENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
          ).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            topMargin = 32
          }
        }
        containerView.addView(titleView)
      }

      // Add subtitle if present
      if (params.subtitle != null) {
        val subtitleView = TextView(activity).apply {
          tag = "subtitle"
          text = params.subtitle
          textSize = 14f
          setTextColor("#6B7280".toColorInt())
          gravity = Gravity.CENTER
          layoutParams = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.WRAP_CONTENT,
            ViewGroup.LayoutParams.WRAP_CONTENT
          ).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            topMargin = 32
          }
        }
        containerView.addView(subtitleView)
      }

      lottieView.addView(containerView)
      rootView.addView(lottieView)
      showViewWithAnimation(lottieView)
    }
  }

  override fun hideLottie(params: PAM_LottieLoadingParams) {
    val activity = getActivity() ?: return
    activity.runOnUiThread {
      val rootView = activity.window.decorView as ViewGroup
      rootView.findViewWithTag<FrameLayout>(lottieViewTag)?.let { lottieView ->

        val containerView = lottieView.getChildAt(0) as? LinearLayout ?: return@let

        // Update title if present
        if (params.title != null) {
          containerView.findViewWithTag<TextView>("title")?.text = params.title
        }

        // Update subtitle if present
        if (params.subtitle != null) {
          containerView.findViewWithTag<TextView>("subtitle")?.text = params.subtitle
        }

        val animationFileName = if (params.lottie.endsWith(".json")) "lotties/${params.lottie}" else "lotties/${params.lottie}.json"

        // Update animation
        containerView.findViewWithTag<LottieAnimationView>("animation")?.apply {
          setAnimation(animationFileName)
          repeatCount = 0
          speed = 1f
          playAnimation()
          addAnimatorListener(object : android.animation.Animator.AnimatorListener {
            override fun onAnimationStart(animation: android.animation.Animator) {}
            override fun onAnimationEnd(animation: android.animation.Animator) {
              hideViewWithAnimation(lottieView) {
                rootView.removeView(lottieView)
              }
            }
            override fun onAnimationCancel(animation: android.animation.Animator) {}
            override fun onAnimationRepeat(animation: android.animation.Animator) {}
          })
        }
      }
    }
  }

  override fun showToast(params: PAM_ToastParams) {
    val activity = getActivity() ?: return
    activity.runOnUiThread {
      ensureToastContainer(activity)

      val durationMs = params.duration?.toInt() ?: 2000
      val toastView = buildToastView(activity, params)

      // Base stacking offset (container already accounts for keyboard via insets)
      val stackOffset = pxToDp(activity, 8f) * toastQueue.size
      toastView.alpha = 0f
      toastView.translationY = -stackOffset

      toastContainer?.addView(
        toastView,
        FrameLayout.LayoutParams(
          ViewGroup.LayoutParams.MATCH_PARENT,
          ViewGroup.LayoutParams.WRAP_CONTENT
        ).apply {
          gravity = Gravity.BOTTOM
          setMargins(
            pxToDp(activity, 16f).toInt(),
            pxToDp(activity, 8f).toInt(),
            pxToDp(activity, 16f).toInt(),
            pxToDp(activity, 8f).toInt()
          )
        }
      )

      toastQueue.add(toastView)
      updateToastPositions(activity)

      // Fade in only
      toastView.animate()
        .alpha(1f)
        .setDuration(250)
        .setInterpolator(AccelerateDecelerateInterpolator())
        .start()

      // Auto dismiss
      val hideRunnable = Runnable { hideToast(toastView, activity) }
      toastTimers[toastView] = hideRunnable
      handler.postDelayed(hideRunnable, durationMs.toLong())
    }
  }

  private fun hideToast(toast: View, activity: Activity) {
    if (!toastQueue.contains(toast)) return
    toastTimers.remove(toast)?.let { handler.removeCallbacks(it) }

    toast.animate()
      .alpha(0f)
      .setDuration(200)
      .withEndAction {
        toastContainer?.removeView(toast)
        toastQueue.remove(toast)
        updateToastPositions(activity)
      }
      .start()
  }

  private fun ensureToastContainer(activity: Activity) {
    if (toastContainer != null && toastContainer?.parent != null) {
      // Refresh padding with current insets even when container already exists
      applyCurrentInsetsPadding(activity, toastContainer!!)
      return
    }
    val decor = activity.window.decorView as ViewGroup
    val existing = decor.findViewWithTag<FrameLayout>(toastContainerTag)
    if (existing != null) {
      toastContainer = existing
      applyCurrentInsetsPadding(activity, existing)
      return
    }
    val container = FrameLayout(activity).apply {
      tag = toastContainerTag
      layoutParams = FrameLayout.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.MATCH_PARENT
      )
      isClickable = false
      isFocusable = false
      clipToPadding = false
      clipChildren = false
    }

    ViewCompat.setOnApplyWindowInsetsListener(container) { v, insets ->
      val imeBottom = insets.getInsets(WindowInsetsCompat.Type.ime()).bottom
      val sysBottom = insets.getInsets(WindowInsetsCompat.Type.systemBars()).bottom
      val bottomInset = maxOf(imeBottom, sysBottom)
      v.setPadding(
        v.paddingLeft,
        v.paddingTop,
        v.paddingRight,
        bottomInset + pxToDp(activity, 24f).toInt() // keep toast above keyboard/nav with padding
      )
      updateToastPositions(activity)
      insets
    }

    // Áp dụng padding ngay lần đầu dựa trên insets hiện tại (hoặc nav bar fallback)
    applyCurrentInsetsPadding(activity, container)

    decor.addView(container)
    toastContainer = container
  }

  private fun applyCurrentInsetsPadding(activity: Activity, container: FrameLayout) {
    val rootInsets = ViewCompat.getRootWindowInsets(container)
    val imeBottom = rootInsets?.getInsets(WindowInsetsCompat.Type.ime())?.bottom ?: 0
    val sysBottom = rootInsets?.getInsets(WindowInsetsCompat.Type.systemBars())?.bottom ?: getNavigationBarHeight(activity)
    val bottomInset = maxOf(imeBottom, sysBottom)
    container.setPadding(
      container.paddingLeft,
      container.paddingTop,
      container.paddingRight,
      bottomInset + pxToDp(activity, 24f).toInt()
    )
  }

  private fun updateToastPositions(activity: Activity) {
    // Keep only latest 3 toasts visible (remove immediately to avoid animation recursion)
    while (toastQueue.size > 3) {
      toastQueue.firstOrNull()?.let { oldest ->
        toastTimers.remove(oldest)?.let { handler.removeCallbacks(it) }
        toastContainer?.removeView(oldest)
        toastQueue.remove(oldest)
      }
    }

    // Newest at end of queue; displayIndex = 0 for newest
    toastQueue.forEachIndexed { index, view ->
      val displayIndex = toastQueue.size - 1 - index // 0 = newest
      val stackOffset = pxToDp(activity, 8f) * displayIndex
      val scale = maxOf(0.94f, 1.0f - 0.03f * displayIndex)
      view.translationY = -stackOffset
      view.scaleX = scale
      view.scaleY = scale
      // Newest (displayIndex = 0) must be on top -> larger Z
      view.translationZ = pxToDp(activity, 6f) + (toastQueue.size - 1 - displayIndex) * 0.1f
    }
    // Bring newest (last added) to front
    toastQueue.lastOrNull()?.bringToFront()
  }

  private fun buildToastView(activity: Activity, params: PAM_ToastParams): View {
    val container = LinearLayoutCompat(activity).apply {
      orientation = LinearLayoutCompat.HORIZONTAL
      gravity = Gravity.CENTER_VERTICAL
      background = GradientDrawable().apply {
        cornerRadius = pxToDp(activity, 12f)
        setColor(params.backgroundColor.toColorInt())
      }
      elevation = pxToDp(activity, 8f)
      setPadding(
        pxToDp(activity, 14f).toInt(),
        pxToDp(activity, 12f).toInt(),
        pxToDp(activity, 14f).toInt(),
        pxToDp(activity, 12f).toInt()
      )
      layoutParams = LinearLayoutCompat.LayoutParams(
        ViewGroup.LayoutParams.MATCH_PARENT,
        ViewGroup.LayoutParams.WRAP_CONTENT
      )
    }

    params.image?.let { name ->
      val resId = activity.resources.getIdentifier(name, "drawable", activity.packageName)
      if (resId != 0) {
        val iv = ImageView(activity)
        val size = pxToDp(activity, params.imageSize?.toFloat() ?: 24f).toInt()
        iv.setImageDrawable(ContextCompat.getDrawable(activity, resId))
        val lp = LinearLayoutCompat.LayoutParams(size, size)
        lp.marginEnd = pxToDp(activity, 8f).toInt()
        iv.layoutParams = lp
        container.addView(iv)
      }
    }

    val tv = TextView(activity).apply {
      text = params.message
      setTextColor(params.textColor.toColorInt())
      setTextSize(TypedValue.COMPLEX_UNIT_SP, (params.fontSize ?: 14).toFloat())
      gravity = Gravity.CENTER_VERTICAL
      layoutParams = LinearLayoutCompat.LayoutParams(
        0,
        ViewGroup.LayoutParams.WRAP_CONTENT,
        1f
      )
    }
    container.addView(tv)

    return container
  }
}
