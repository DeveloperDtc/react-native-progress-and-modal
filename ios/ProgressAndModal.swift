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

  // Toast queue handling
  private static var toastQueue: [UIView] = [] // Queue các toast đang hiển thị
  private static var toastDurationTimers: [UIView: Timer] = [:] // Track duration timers
  private static weak var toastContainer: UIView?
  private static weak var toastContainerWindow: UIWindow?
  private static var toastContainerBottomConstraint: NSLayoutConstraint?

  // Track keyboard state via NotificationCenter (ổn định hơn)
  private static var lastKeyboardHeight: CGFloat = 0
  private static var isKeyboardVisibleState: Bool = false
  private static var keyboardObserverSetup = false

  override init() {
    super.init()
    // Khởi tạo observer sớm; container sẽ được tạo trong configure/showToast
    ProgressAndModal.setupKeyboardObserversIfNeeded()
  }

  private static func setupKeyboardObserversIfNeeded() {
    guard !keyboardObserverSetup else { return }
    keyboardObserverSetup = true

    let handleKeyboardFrame: (Notification) -> Void = { notification in
      guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
        return
      }
      let height = frame.height
      lastKeyboardHeight = height
      isKeyboardVisibleState = height > 0
      if let window = toastContainerWindow {
        ProgressAndModal.updateToastContainerPosition(for: window, animated: true)
      }
    }

    NotificationCenter.default.addObserver(
      forName: UIResponder.keyboardWillShowNotification,
      object: nil,
      queue: .main,
      using: handleKeyboardFrame
    )

    NotificationCenter.default.addObserver(
      forName: UIResponder.keyboardWillChangeFrameNotification,
      object: nil,
      queue: .main,
      using: handleKeyboardFrame
    )

    NotificationCenter.default.addObserver(
      forName: UIResponder.keyboardWillHideNotification,
      object: nil,
      queue: .main
    ) { _ in
      isKeyboardVisibleState = false
      lastKeyboardHeight = 0
      // Move container down when keyboard hides
      if let window = toastContainerWindow {
        ProgressAndModal.updateToastContainerPosition(for: window, animated: true)
      }
    }
  }

  private var indicatorColor = UIColor.darkGray
  private var backgroundAlpha = 0.2

  public func configure(params: PAM_ConfigParams) throws {
    if let alpha = params.backgroundAlpha {
      self.backgroundAlpha = alpha
    }

    if let hexColor = params.indicatorColor {
      self.indicatorColor = UIColor(hex: hexColor)
    }

    // Chủ động setup container và vị trí theo keyboard nếu window đã sẵn có
    DispatchQueue.main.async {
      if let window = self.getKeyWindow() {
        let kb = ProgressAndModal.checkKeyboardState(for: window)
        let container = ProgressAndModal.ensureToastContainer(in: window)
        ProgressAndModal.updateToastContainerPosition(for: window, animated: false, overrideState: kb)
        ProgressAndModal.updateToastQueuePositions()
        ProgressAndModal.toastContainer = container
        ProgressAndModal.toastContainerWindow = window
      }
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
      
      // Đảm bảo đã setup observer để nắm bắt state keyboard sớm
      ProgressAndModal.setupKeyboardObserversIfNeeded()
      // Đảm bảo container tồn tại và gắn vào window
      let container = ProgressAndModal.ensureToastContainer(in: window)
      // Cập nhật vị trí container theo keyboard hiện tại (dùng state mới nhất)
      let keyboardState = ProgressAndModal.checkKeyboardState(for: window)
      ProgressAndModal.updateToastContainerPosition(for: window, animated: false, overrideState: keyboardState)

      let ms = Double(params.duration ?? 2000)
      let duration: TimeInterval = ms / 1000.0
      var style = ToastStyle()
      style.backgroundColor = UIColor(hex: params.backgroundColor)
      style.messageColor = UIColor(hex: params.textColor)
      // Tắt fade mặc định của Toast-Swift để tránh chớp khi ta tự animate
      style.fadeDuration = 0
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
      ToastManager.shared.isQueueEnabled = false // Tắt queue của Toast-Swift, tự implement
      
      // Show toast trên container thay vì window
      container.makeToast(
        params.message,
        duration: duration,
        position: .bottom,
        title: nil,
        image: imageToShow,
        style: style
      ) { [weak self] _ in
        // Completion handler - toast dismissed by Toast-Swift
        // Our queue system will handle cleanup
      }
      
      // Find toast view và add vào queue ngay (tránh nháy vị trí ban đầu)
      ProgressAndModal.findAndAddToastToQueue(
        in: container,
        duration: duration
      )
      // Re-check shortly để bắt kịp trường hợp keyboard đã mở sẵn lần đầu
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
        let kb = ProgressAndModal.checkKeyboardState(for: window)
        ProgressAndModal.updateToastContainerPosition(for: window, animated: false, overrideState: kb)
        ProgressAndModal.updateToastQueuePositions()
      }
    }
  }
  
  // MARK: - Toast Queue System
  
  /// Check keyboard state combining observer data and keyboard window
  private static func checkKeyboardState(for window: UIWindow) -> (isVisible: Bool, height: CGFloat) {
    // Ưu tiên dữ liệu từ observer (ổn định)
    if isKeyboardVisibleState, lastKeyboardHeight > 0 {
      return (true, lastKeyboardHeight)
    }

    let screenHeight = UIScreen.main.bounds.height

    // Tìm keyboard window trong tất cả scenes
    let keyboardWindow = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first(where: { wind in
        String(describing: type(of: wind)).contains("UIRemoteKeyboardWindow")
      })

    if let kWindow = keyboardWindow {
      let frame = kWindow.frame
      let height = max(0, screenHeight - frame.origin.y)
      lastKeyboardHeight = height
      isKeyboardVisibleState = height > 0
      return (height > 0, height)
    }

    // Fallback: thử dùng safeAreaInsets.bottom để ước lượng keyboard (khi keyboard che)
    let bottomInset = window.safeAreaInsets.bottom
    if bottomInset > 0 {
      lastKeyboardHeight = bottomInset
      isKeyboardVisibleState = true
      return (true, bottomInset)
    }

    // Fallback: không phát hiện được keyboard
    isKeyboardVisibleState = false
    lastKeyboardHeight = 0
    return (false, 0)
  }
  
  /// Đảm bảo tạo container chứa toast và gắn vào window
  @discardableResult
  private static func ensureToastContainer(in window: UIWindow) -> UIView {
    // Nếu đã tồn tại trên đúng window, cập nhật position một lần rồi trả về
    if let existing = toastContainer, existing.superview === window {
      toastContainerWindow = window
      // Đảm bảo container luôn ở trên cùng (kể cả khi có modal mới xuất hiện)
      existing.layer.zPosition = CGFloat.greatestFiniteMagnitude
      window.bringSubviewToFront(existing)
      // đảm bảo constraint có giá trị đúng ngay cả khi keyboard đã mở sẵn
      let kb = checkKeyboardState(for: window)
      updateToastContainerPosition(for: window, animated: false, overrideState: kb)
      return existing
    }

    let container = UIView()
    container.translatesAutoresizingMaskIntoConstraints = false
    container.backgroundColor = .clear
    container.isUserInteractionEnabled = false
    // Đảm bảo container đè lên tất cả các view khác (kể cả modal/formsheet)
    container.layer.zPosition = CGFloat.greatestFiniteMagnitude
    window.addSubview(container)
    window.bringSubviewToFront(container)
    NSLayoutConstraint.activate([
      container.leadingAnchor.constraint(equalTo: window.leadingAnchor),
      container.trailingAnchor.constraint(equalTo: window.trailingAnchor),
      container.topAnchor.constraint(equalTo: window.topAnchor),
    ])
    let bottom = container.bottomAnchor.constraint(equalTo: window.bottomAnchor)
    bottom.isActive = true
    toastContainerBottomConstraint = bottom
    toastContainer = container
    toastContainerWindow = window

    // Thiết lập constraint ban đầu dựa trên state keyboard hiện tại (kể cả khi keyboard đã mở sẵn)
    let kb = checkKeyboardState(for: window)
    updateToastContainerPosition(for: window, animated: false, overrideState: kb)

    return container
  }

  /// Cập nhật vị trí container theo chiều cao keyboard (dịch lên)
  private static func updateToastContainerPosition(
    for window: UIWindow,
    animated: Bool,
    overrideState: (isVisible: Bool, height: CGFloat)? = nil
  ) {
    guard let bottomConstraint = toastContainerBottomConstraint else { return }
    // lấy state mới nhất
    let kb = overrideState ?? checkKeyboardState(for: window)
    let keyboardPadding: CGFloat = 12 // đẩy toast cao hơn tránh phần extend của keyboard
    let targetConstant = kb.isVisible ? -(max(0, kb.height + keyboardPadding)) : 0

    if bottomConstraint.constant == targetConstant {
      return
    }

    bottomConstraint.constant = targetConstant
    let animations = {
      window.layoutIfNeeded()
    }
    if animated {
      UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseOut], animations: animations)
    } else {
      animations()
    }
  }

  /// Find toast view and add to queue with proper positioning
  private static func findAndAddToastToQueue(
    in container: UIView,
    duration: TimeInterval
  ) {
    // Kiểm tra window; container đã tự dịch theo keyboard
    guard let window = container.window else { return }

    // Find the most recent toast view
    let candidateViews = container.subviews.filter { view in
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
      
      // Must be in lower portion of screen
      guard view.frame.minY > window.bounds.height * 0.3 else {
        return false
      }
      
      // Must not be too tall
      guard view.frame.height < window.bounds.height * 0.3 else {
        return false
      }
      
      // Must contain a UILabel with text
      func containsLabel(in view: UIView) -> Bool {
        if let label = view as? UILabel, !(label.text?.isEmpty ?? true) {
          return true
        }
        return view.subviews.contains { containsLabel(in: $0) }
      }
      
      return containsLabel(in: view)
    }
    
    // Get the most recently added toast (closest to bottom)
    guard let newToast = candidateViews.sorted(by: { $0.frame.maxY > $1.frame.maxY }).first else {
      return
    }
    
    // Tag it so we don't find it again
    newToast.tag = toastViewTag
    // Add subtle shadow to distinguish layers
    newToast.layer.masksToBounds = false
    newToast.layer.shadowColor = UIColor.black.withAlphaComponent(0.15).cgColor
    newToast.layer.shadowOpacity = 1.0
    newToast.layer.shadowRadius = 6
    newToast.layer.shadowOffset = CGSize(width: 0, height: 2)
    
    // Calculate offset for stacking (sẽ giới hạn hiển thị tối đa 3 lớp)
    let stackOffset = CGFloat(toastQueue.count) * 8
    // Container đã dịch theo keyboard, nên chỉ cần padding nhỏ
    let baseOffset: CGFloat = 8
    let totalOffset = baseOffset - stackOffset
    
    // Add to queue
    toastQueue.append(newToast)
    // Đảm bảo toast mới nhất có zIndex cao nhất
    newToast.layer.zPosition = 1000 + CGFloat(toastQueue.count)
    
    // Clear any default animations from Toast-Swift to avoid double-anim flicker
    newToast.layer.removeAllAnimations()

    // Simple fade-in only, no movement
    UIView.performWithoutAnimation {
      newToast.alpha = 0
      newToast.transform = CGAffineTransform(translationX: 0, y: totalOffset)
    }
    UIView.animate(
      withDuration: 0.25,
      delay: 0,
      options: [.curveEaseOut, .beginFromCurrentState, .allowUserInteraction],
      animations: {
        newToast.alpha = 1.0
      },
      completion: nil
    )
    
    // Update existing toasts in queue (push them up)
    updateToastQueuePositions()
    
    // Schedule fade out after duration
    let timer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { _ in
      DispatchQueue.main.async {
        ProgressAndModal.fadeOutToast(newToast)
      }
    }
    toastDurationTimers[newToast] = timer
  }
  
  /// Update positions of all toasts in queue
  private static func updateToastQueuePositions() {
    // Container đã dịch theo keyboard; chỉ cần padding nhỏ 8px cho các toast
    let baseOffset: CGFloat = 8
    
    for (index, toast) in toastQueue.enumerated() {
      guard toast.superview != nil else {
        // Toast was removed, clean it up
        toastQueue.removeAll { $0 == toast }
        toastDurationTimers[toast]?.invalidate()
        toastDurationTimers.removeValue(forKey: toast)
        continue
      }
      
      // Giới hạn hiển thị tối đa 3 toast mới nhất
      let visibleCount = 3
      let oldestVisibleIndex = max(0, toastQueue.count - visibleCount)
      if index < oldestVisibleIndex {
        // Fade out và remove các toast quá cũ vượt quá 3 lớp
        fadeOutToast(toast)
        continue
      }

      // Tính chỉ số hiển thị (0 = mới nhất, 1 = cũ hơn, ...)
      let displayIndex = toastQueue.count - 1 - index

      // Đẩy toast cũ lên trên (giảm Y) và làm mờ dần nhẹ
      let stackOffset = CGFloat(displayIndex) * 8
      let totalOffset = baseOffset - stackOffset
      // Scale nhỏ dần nhẹ
      let scale = max(0.94, 1.0 - 0.03 * CGFloat(displayIndex))
      // Z-index: toast mới nhất cao nhất
      toast.layer.zPosition = 1000 + CGFloat(visibleCount - displayIndex)
      
    UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseOut]) {
      toast.transform = CGAffineTransform(translationX: 0, y: totalOffset)
        .scaledBy(x: scale, y: scale)
      toast.alpha = 1.0
    }
    }
  }
  
  /// Fade out toast and remove from queue
  private static func fadeOutToast(_ toast: UIView) {
    // Cancel timer if exists
    toastDurationTimers[toast]?.invalidate()
    toastDurationTimers.removeValue(forKey: toast)
    
    UIView.animate(
      withDuration: 0.3,
      animations: {
        toast.alpha = 0
        toast.transform = toast.transform.translatedBy(x: 0, y: -20) // Slide up while fading
      },
      completion: { _ in
        toast.removeFromSuperview()
        if let index = toastQueue.firstIndex(of: toast) {
          toastQueue.remove(at: index)
        }
        // Update remaining toasts positions
        updateToastQueuePositions()
      }
    )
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
