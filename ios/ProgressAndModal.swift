import Foundation
import Lottie
import Toast_Swift
import UIKit

class ProgressAndModal: HybridProgressAndModalSpec {

  private static let loadingViewTag = 9999
  private static let lottieViewTag = 9998

  private static var loadingCount: Int = 0
  private static var loadingView: UIView?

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
    DispatchQueue.main.async {
      guard let window = self.getKeyWindow() else { return }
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
      window.makeToast(
        params.message,
        duration: duration,
        position: .bottom,
        title: nil,
        image: imageToShow,
        style: style,
        completion: nil
      )
    }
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
