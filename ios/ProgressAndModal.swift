import Foundation
import Lottie
import Toast_Swift
import UIKit

class ProgressAndModal: HybridProgressAndModalSpec {

  private static let loadingViewTag = 9999
  private static let lottieViewTag = 9998
  private static let toastViewTag = 9997

  private static var loadingCount: Int = 0
  private static var loadingView: UIView?

  // Keyboard handling for toast
  private static var keyboardObservers: [NSObjectProtocol] = []
  private static var keyboardHeight: CGFloat = 0
  private static var currentToastView: UIView?
  private static var isKeyboardHandlingSetup = false
  private static var pendingFindToastWorkItems: [DispatchWorkItem] = []

  private var indicatorColor = UIColor.darkGray
  private var backgroundAlpha = 0.2

  public func configure(params: PAM_ConfigParams) throws {
    if let alpha = params.backgroundAlpha {
      self.backgroundAlpha = alpha
    }

    if let hexColor = params.indicatorColor {
      self.indicatorColor = UIColor(hex: hexColor)
    }

  }

  // duy nhất một loading view instance
  public func showLoading() throws {
    DispatchQueue.main.async {
      // tăng counter, chỉ show lần đầu (count == 1)
      ProgressAndModal.loadingCount += 1
      guard ProgressAndModal.loadingCount == 1,
        let window = self.getKeyWindow()
      else { return }

      let view = UIView(frame: window.bounds)
      view.backgroundColor = UIColor.black.withAlphaComponent(
        self.backgroundAlpha
      )
      view.alpha = 0.0

      let indicator = UIActivityIndicatorView(style: .large)
      indicator.color = self.indicatorColor
      indicator.center = view.center
      indicator.startAnimating()
      view.addSubview(indicator)

      // giữ reference và show
      ProgressAndModal.loadingView = view
      window.addSubview(view)
      view.fadeIn()
    }
  }

  public func hideLoading() throws {
    DispatchQueue.main.async {
      guard ProgressAndModal.loadingCount > 0 else { return }
      ProgressAndModal.loadingCount -= 1

      // chỉ hide khi count về 0
      guard ProgressAndModal.loadingCount == 0,
        let view = ProgressAndModal.loadingView
      else { return }

      // fade out và clear reference ngay sau đó
      view.fadeOutAndRemove()
      ProgressAndModal.loadingView = nil
    }
  }

  public func forceHideLoading() throws {
    DispatchQueue.main.async {
      if let view = ProgressAndModal.loadingView {
        view.fadeOutAndRemove()
        ProgressAndModal.loadingView = nil
      }
      ProgressAndModal.loadingCount = 0
    }
  }

  public func showLottie(params: PAM_LottieLoadingParams) throws {
    DispatchQueue.main.async {
      guard let window = self.getKeyWindow() else {
        print("No active window found")
        return
      }

      // Remove existing lottieView if present
      if let existing = window.viewWithTag(ProgressAndModal.lottieViewTag) {
        existing.removeFromSuperview()
      }

      let lottieView = UIView(frame: window.bounds)
      lottieView.backgroundColor = UIColor.black.withAlphaComponent(
        self.backgroundAlpha
      )
      lottieView.tag = ProgressAndModal.lottieViewTag
      lottieView.alpha = 0.0

      let containerView = UIView()
      containerView.translatesAutoresizingMaskIntoConstraints = false
      containerView.backgroundColor = UIColor(hex: "#F3F4F6")
      containerView.layer.cornerRadius = 12
      containerView.clipsToBounds = true
      containerView.layoutMargins = UIEdgeInsets(
        top: 16,
        left: 16,
        bottom: 16,
        right: 16
      )
      lottieView.addSubview(containerView)
      NSLayoutConstraint.activate([
        containerView.centerXAnchor.constraint(
          equalTo: lottieView.centerXAnchor
        ),
        containerView.centerYAnchor.constraint(
          equalTo: lottieView.centerYAnchor
        ),
        containerView.widthAnchor.constraint(
          equalTo: lottieView.widthAnchor,
          multiplier: 0.8
        ),
      ])

      // 1. Add animationView (Lottie)
      var animationView: LottieAnimationView?
      if let animView = self.preloadLottieAnimation(named: params.lottie) {
        animationView = animView
        animView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(animView)
        NSLayoutConstraint.activate([
          animView.topAnchor.constraint(
            equalTo: containerView.topAnchor,
            constant: 16
          ),
          animView.centerXAnchor.constraint(
            equalTo: containerView.centerXAnchor
          ),
          animView.widthAnchor.constraint(equalToConstant: 182),
          animView.heightAnchor.constraint(equalToConstant: 72),
        ])
        animView.loopMode = .loop
        animView.animationSpeed = 2.0
        animView.play()
      }

      // 2. Title label
      var lastAnchor = animationView?.bottomAnchor ?? containerView.topAnchor
      if let title = params.title {
        let titleLabel = self.makeLabel(
          text: title,
          fontSize: 20,
          weight: .semibold,
          colorHex: "#030712"
        )
        containerView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
          titleLabel.topAnchor.constraint(equalTo: lastAnchor, constant: 8),
          titleLabel.centerXAnchor.constraint(
            equalTo: containerView.centerXAnchor
          ),
          titleLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 250),
        ])
        lastAnchor = titleLabel.bottomAnchor
      }

      // 3. Subtitle label
      if let subtitle = params.subtitle {
        let subtitleLabel = self.makeLabel(
          text: subtitle,
          fontSize: 14,
          weight: .medium,
          colorHex: "#6B7280"
        )
        subtitleLabel.numberOfLines = 0
        containerView.addSubview(subtitleLabel)
        NSLayoutConstraint.activate([
          subtitleLabel.topAnchor.constraint(equalTo: lastAnchor, constant: 8),
          subtitleLabel.centerXAnchor.constraint(
            equalTo: containerView.centerXAnchor
          ),
          subtitleLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 250),
        ])
        lastAnchor = subtitleLabel.bottomAnchor
      }

      // Container bottom constraint
      NSLayoutConstraint.activate([
        containerView.bottomAnchor.constraint(equalTo: lastAnchor, constant: 16)
      ])

      window.addSubview(lottieView)

      lottieView.fadeIn()
    }
  }

  public func hideLottie(params: PAM_LottieLoadingParams) throws {
    DispatchQueue.main.async {
      guard let window = self.getKeyWindow() else { return }
      guard let loadingView = window.viewWithTag(ProgressAndModal.lottieViewTag)
      else { return }
      guard
        let containerView = loadingView.subviews.first(where: {
          $0.backgroundColor == UIColor(hex: "#F3F4F6")
        })
      else {
        loadingView.fadeOutAndRemove()
        return
      }

      // Update title label text if exists
      if let titleLabel = containerView.subviews.first(where: {
        $0 is UILabel && ($0 as! UILabel).font.pointSize == 20
      }) as? UILabel, let title = params.title {
        titleLabel.text = title
      }

      // Update subtitle label text if exists
      if let subtitleLabel = containerView.subviews.first(where: {
        $0 is UILabel && ($0 as! UILabel).font.pointSize == 14
      }) as? UILabel, let subtitle = params.subtitle {
        subtitleLabel.text = subtitle
      }

      if let animationView = containerView.subviews.first(where: {
        $0 is LottieAnimationView
      }) as? LottieAnimationView {
        if let newAnimation = LottieAnimation.named(params.lottie) {
          animationView.animation = newAnimation
          animationView.loopMode = .playOnce
          animationView.animationSpeed = 1.0
          animationView.play { finished in
            if finished {
              loadingView.fadeOutAndRemove()
            }
          }
        } else {
          print("⚠️ preload Lottie thất bại: \(params.lottie)")
          loadingView.fadeOutAndRemove()
        }
      }
    }
  }

  public func showToast(params: PAM_ToastParams) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self,
            let window = self.getKeyWindow() else { return }
      
      // Setup keyboard observers if needed
      ProgressAndModal.setupKeyboardObserversIfNeeded()
      
      let ms = Double(params.duration ?? 2000)
      let duration: TimeInterval = ms / 1000.0
      var style = ToastStyle()
      style.backgroundColor = UIColor(hex: params.backgroundColor)
      style.messageColor = UIColor(hex: params.textColor)
      if let fontSize = params.fontSize {
        style.messageFont = .systemFont(ofSize: CGFloat(fontSize))
      }
      var imageToShow: UIImage? = nil
      if let imageName = params.image, let img = UIImage(named: imageName) {
        imageToShow = img
        if let imageSize = params.imageSize {
          style.imageSize = CGSize(
            width: CGFloat(imageSize),
            height: CGFloat(imageSize)
          )
        }
      }
      ToastManager.shared.isTapToDismissEnabled = true
      ToastManager.shared.isQueueEnabled = true
      
      // Cancel any pending findToast operations
      ProgressAndModal.pendingFindToastWorkItems.forEach { $0.cancel() }
      ProgressAndModal.pendingFindToastWorkItems.removeAll()
      
      // Clear previous toast view reference to avoid conflicts
      if let previousToast = ProgressAndModal.currentToastView {
        // Only reset if toast is still in window
        if previousToast.superview != nil && previousToast.window != nil {
          // Reset transform of previous toast if still exists
          // Use UIView.animate with beginFromCurrentState to smoothly transition
          UIView.animate(
            withDuration: 0.2,
            delay: 0,
            options: [.beginFromCurrentState, .curveEaseOut],
            animations: {
              previousToast.transform = .identity
            }
          )
        }
        ProgressAndModal.currentToastView = nil
      }
      
      // Show toast with completion handler to track and update position
      window.makeToast(
        params.message,
        duration: duration,
        position: .bottom,
        title: nil,
        image: imageToShow,
        style: style
      ) { [weak self] _ in
        // Cleanup toast view reference and reset transform when dismissed
        if let toastView = ProgressAndModal.currentToastView,
           toastView.superview != nil,
           toastView.window != nil {
          // Only reset transform if toast view is still in view hierarchy
          UIView.animate(withDuration: 0.2) {
            toastView.transform = .identity
          }
        }
        ProgressAndModal.currentToastView = nil
      }
      
      // Find and track toast view after a short delay to ensure it's added to window
      // Use multiple attempts with increasing delay to handle different timing scenarios
      var attemptCount = 0
      let maxAttempts = 3
      let delays: [TimeInterval] = [0.05, 0.15, 0.3]
      
      // Use weak reference to window to avoid retain cycle
      weak var weakWindow = window
      
      func findToast() {
        guard attemptCount < maxAttempts,
              let window = weakWindow else {
          return
        }
        
        let currentAttempt = attemptCount
        attemptCount += 1
        
        let workItem = DispatchWorkItem {
          // Cleanup function to remove this work item
          defer {
            // Remove this work item from pending list when done
            if let index = ProgressAndModal.pendingFindToastWorkItems.firstIndex(where: { $0 === workItem }) {
              ProgressAndModal.pendingFindToastWorkItems.remove(at: index)
            }
          }
          
          // Verify window is still valid
          guard let window = weakWindow else {
            return
          }
          
          // Check if work item was cancelled
          guard !workItem.isCancelled else {
            return
          }
          
          // Check if toast was already found by previous attempt
          if let existingToast = ProgressAndModal.currentToastView,
             existingToast.superview == window,
             !existingToast.isHidden,
             existingToast.alpha > 0 {
            ProgressAndModal.updateToastPositionIfNeeded()
            return
          }
          
          // Try to find toast view
          ProgressAndModal.findAndTrackToastView(in: window)
          
          // If found, update position; otherwise try again
          if ProgressAndModal.currentToastView != nil {
            ProgressAndModal.updateToastPositionIfNeeded()
          } else if currentAttempt < maxAttempts - 1 {
            // Only retry if we haven't reached max attempts
            // Cleanup current work item before creating new one to avoid accumulation
            findToast()
          }
          // If max attempts reached, defer will cleanup automatically
        }
        
        // Store work item so we can cancel it if needed
        ProgressAndModal.pendingFindToastWorkItems.append(workItem)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delays[currentAttempt], execute: workItem)
      }
      
      findToast()
    }
  }
  
  // MARK: - Keyboard Handling
  
  /// Setup keyboard observers to track keyboard show/hide events
  private static func setupKeyboardObserversIfNeeded() {
    guard !isKeyboardHandlingSetup else { return }
    isKeyboardHandlingSetup = true
    
    // Observer for keyboard will show
    let willShowObserver = NotificationCenter.default.addObserver(
      forName: UIResponder.keyboardWillShowNotification,
      object: nil,
      queue: .main
    ) { notification in
      guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
        return
      }
      
      // Get keyboard animation duration to sync our animation
      let animationDuration = (notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
      
      // keyboardFrame is in screen coordinates (UIScreen.main.bounds)
      // Calculate keyboard height from screen bottom
      let screenHeight = UIScreen.main.bounds.height
      let keyboardHeight = max(0, screenHeight - keyboardFrame.origin.y)
      
      // However, we need keyboard height relative to the window where toast is displayed
      // Get the window where toast is currently showing
      if let toastView = ProgressAndModal.currentToastView,
         let toastWindow = toastView.window,
         toastView.superview == toastWindow {
        // keyboardFrame is in screen coordinates
        // Convert to window coordinates to get accurate height
        // The keyboard frame's origin.y represents the top of keyboard in screen coordinates
        // We need to find how much of the window is covered by keyboard
        
        // Get window's frame in screen coordinates
        // Convert window bounds to screen coordinate space
        let windowFrameInScreen = toastWindow.convert(toastWindow.bounds, to: UIScreen.main.coordinateSpace)
        
        // Calculate how much keyboard overlaps with window
        // keyboardFrame.origin.y is the top of keyboard in screen coordinates
        // windowFrameInScreen.maxY is the bottom of window in screen coordinates
        let keyboardTopInScreen = keyboardFrame.origin.y
        let windowBottomInScreen = windowFrameInScreen.maxY
        
        // Keyboard height relative to window = distance from window bottom to keyboard top
        // Ensure we don't get negative values
        let keyboardHeightInWindow = max(0, windowBottomInScreen - keyboardTopInScreen)
        
        ProgressAndModal.keyboardHeight = keyboardHeightInWindow
        ProgressAndModal.updateToastPositionIfNeeded(animationDuration: animationDuration)
      } else {
        // Fallback: use screen-based calculation
        ProgressAndModal.keyboardHeight = keyboardHeight
        ProgressAndModal.updateToastPositionIfNeeded(animationDuration: animationDuration)
      }
    }
    
    // Observer for keyboard will hide
    let willHideObserver = NotificationCenter.default.addObserver(
      forName: UIResponder.keyboardWillHideNotification,
      object: nil,
      queue: .main
    ) { notification in
      // Get keyboard animation duration to sync our animation
      let animationDuration = (notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
      
      ProgressAndModal.keyboardHeight = 0
      ProgressAndModal.updateToastPositionIfNeeded(animationDuration: animationDuration)
    }
    
    keyboardObservers = [willShowObserver, willHideObserver]
  }
  
  /// Find toast view in window and track it for position updates
  private static func findAndTrackToastView(in window: UIWindow) {
    // Don't overwrite if we already have a valid toast view
    if let existingToast = currentToastView,
       existingToast.superview == window,
       !existingToast.isHidden,
       existingToast.alpha > 0 {
      return
    }
    
    // Toast-Swift adds toast views to window, find the most recent one
    // Toast views are typically added as subviews with specific characteristics
    // We look for views that:
    // 1. Are not our tagged views (loading, lottie, or previous toast)
    // 2. Are positioned near bottom of screen
    // 3. Contain a UILabel (toast message)
    // 4. Have reasonable size (not full screen)
    
    let candidateViews = window.subviews.filter { view in
      // Skip our own tagged views
      guard view.tag != loadingViewTag &&
            view.tag != lottieViewTag &&
            view.tag != toastViewTag else {
        return false
      }
      
      // Must be visible
      guard view.alpha > 0 && !view.isHidden else {
        return false
      }
      
      // Must be in lower portion of screen (where toast typically appears)
      guard view.frame.minY > window.bounds.height * 0.3 else {
        return false
      }
      
      // Must not be too tall (toast is small)
      guard view.frame.height < window.bounds.height * 0.3 else {
        return false
      }
      
      // Must contain a UILabel with text (toast message)
      func containsLabel(in view: UIView) -> Bool {
        if let label = view as? UILabel, !(label.text?.isEmpty ?? true) {
          return true
        }
        return view.subviews.contains { containsLabel(in: $0) }
      }
      
      return containsLabel(in: view)
    }
    
    // Get the most recently added view (likely the toast)
    // Views are typically added in order, so last one is most recent
    // But also check by checking which one is closest to bottom
    let sortedViews = candidateViews.sorted { view1, view2 in
      // Prefer view closer to bottom of screen
      return view1.frame.maxY > view2.frame.maxY
    }
    
    if let toast = sortedViews.first {
      toast.tag = toastViewTag
      currentToastView = toast
    }
  }
  
  /// Update toast position based on current keyboard height
  private static func updateToastPositionIfNeeded(animationDuration: TimeInterval = 0.25) {
    guard let toastView = currentToastView,
          let window = toastView.window,
          toastView.superview == window else {
      // Toast view is no longer valid, clear reference
      currentToastView = nil
      return
    }
    
    // Calculate offset: move toast up by keyboard height + some padding
    let offset = keyboardHeight > 0 ? -(keyboardHeight + 16) : 0
    
    // Animate position change with keyboard animation duration
    UIView.animate(
      withDuration: animationDuration,
      delay: 0,
      options: [.curveEaseOut, .beginFromCurrentState, .allowUserInteraction],
      animations: {
        toastView.transform = CGAffineTransform(translationX: 0, y: offset)
      }
    )
  }
  
  /// Cleanup keyboard observers (can be called when needed)
  private static func removeKeyboardObservers() {
    keyboardObservers.forEach {
      NotificationCenter.default.removeObserver($0)
    }
    keyboardObservers.removeAll()
    isKeyboardHandlingSetup = false
  }

  private func makeLabel(
    text: String,
    fontSize: CGFloat,
    weight: UIFont.Weight,
    colorHex: String
  ) -> UILabel {
    let label = UILabel()
    label.text = text
    label.font = .systemFont(ofSize: fontSize, weight: weight)
    label.textColor = UIColor(hex: colorHex)
    label.textAlignment = .center
    label.translatesAutoresizingMaskIntoConstraints = false
    return label
  }

  private func getKeyWindow() -> UIWindow? {
    return UIApplication.shared.connectedScenes
      .filter { $0.activationState == .foregroundActive }
      .compactMap {
        ($0 as? UIWindowScene)?.windows.first(where: { $0.isKeyWindow })
      }
      .first
  }

  private func preloadLottieAnimation(named name: String)
    -> LottieAnimationView?
  {
    if let animation = LottieAnimation.named(name) {
      let animationView = LottieAnimationView(animation: animation)
      return animationView
    } else {
      print("⚠️ Lottie file '\(name)' not found.")
      return nil
    }
  }
}

extension UIView {
  private func animateFade(
    toAlpha: CGFloat,
    transform: CGAffineTransform,
    duration: TimeInterval,
    options: UIView.AnimationOptions,
    completion: ((Bool) -> Void)? = nil
  ) {
    UIView.animate(
      withDuration: duration,
      delay: 0,
      options: options,
      animations: {
        self.alpha = toAlpha
        self.transform = transform
      },
      completion: completion
    )
  }

  func fadeIn(duration: TimeInterval = 0.25) {
    self.alpha = 0.0
    self.transform = CGAffineTransform(translationX: 0, y: 10)
    animateFade(
      toAlpha: 1.0,
      transform: .identity,
      duration: duration,
      options: [.curveEaseOut]
    )
  }

  func fadeOutAndRemove(duration: TimeInterval = 0.25) {
    animateFade(
      toAlpha: 0.0,
      transform: CGAffineTransform(translationX: 0, y: 10),
      duration: duration,
      options: [.curveEaseIn]
    ) { _ in
      self.removeFromSuperview()
    }
  }
}

// MARK: - UIColor hex initializer
extension UIColor {
  convenience init(hex: String) {
    var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
    hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

    // Add support for 8-digit hex (RRGGBBAA)
    if hexSanitized.count == 8 {
      var rgba: UInt64 = 0
      Scanner(string: hexSanitized).scanHexInt64(&rgba)
      let r = CGFloat((rgba & 0xFF00_0000) >> 24) / 255.0
      let g = CGFloat((rgba & 0x00FF_0000) >> 16) / 255.0
      let b = CGFloat((rgba & 0x0000_FF00) >> 8) / 255.0
      let a = CGFloat(rgba & 0x0000_00FF) / 255.0
      self.init(red: r, green: g, blue: b, alpha: a)
      return
    }

    var rgb: UInt64 = 0
    Scanner(string: hexSanitized).scanHexInt64(&rgb)

    let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
    let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
    let b = CGFloat(rgb & 0x0000FF) / 255.0

    self.init(red: r, green: g, blue: b, alpha: 1.0)
  }
}
