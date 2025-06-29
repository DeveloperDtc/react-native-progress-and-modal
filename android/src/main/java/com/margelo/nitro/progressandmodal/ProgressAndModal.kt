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

@DoNotStrip
class ProgressAndModal : HybridProgressAndModalSpec() {
  private val loadingViewTag = 9999
  private val lottieViewTag = 9998

  companion object {
    private var loadingCount: Int = 0
    private var backgroundColor: String = "#29000000"
    private var indicatorColor: String = "#666666"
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
      val rootView = activity.findViewById<View>(android.R.id.content)
      val message = params.message
      val durationMs = params.duration?.toInt() ?: 2000
      val length = if (durationMs <= 2000) Snackbar.LENGTH_SHORT else Snackbar.LENGTH_LONG

      val snackbar = Snackbar.make(rootView, message, length)
      val snackView = snackbar.view
      snackView.setBackgroundColor(params.backgroundColor.toColorInt())
      val textView = snackView.findViewById<TextView>(com.google.android.material.R.id.snackbar_text)
      textView.setTextColor(params.textColor.toColorInt())
      // Apply custom font size if provided (dp from JS, convert to px)
      params.fontSize?.let { sizeDp ->
        textView.setTextSize(TypedValue.COMPLEX_UNIT_DIP, sizeDp.toFloat())
      }

      params.image?.let { name ->
        val resId = activity.resources.getIdentifier(name, "drawable", activity.packageName)
        if (resId != 0) {
          ContextCompat.getDrawable(activity, resId)?.mutate()?.let { icon ->
            // Convert imageSize from dp (as measured in Figma) to actual pixels, default 24dp
            val dpSize = params.imageSize?.toFloat() ?: 24f
            val pxSize = pxToDp(activity, dpSize).toInt()
            icon.setBounds(0, 0, pxSize, pxSize)
            // Apply as compound drawable
            textView.setCompoundDrawables(icon, null, null, null)
            textView.compoundDrawablePadding = pxToDp(activity, 8f).toInt()
            // Center icon and text vertically on same row
            textView.gravity = Gravity.CENTER_VERTICAL
          }
        }
      }

      snackbar.show()
    }
  }
}
