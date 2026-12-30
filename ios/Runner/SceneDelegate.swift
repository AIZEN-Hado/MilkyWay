import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  private var privacyCover: UIView?

  override init() {
    super.init()
    let center = NotificationCenter.default
    center.addObserver(self, selector: #selector(conceal(_:)),
                       name: UIScene.willDeactivateNotification, object: nil)
    center.addObserver(self, selector: #selector(reveal(_:)),
                       name: UIScene.didActivateNotification, object: nil)
  }

  @objc private func conceal(_ notification: Notification) {
    guard let window = self.window, let scene = notification.object as? UIWindowScene,
          window.windowScene === scene, privacyCover == nil else { return }
    let cover = UIView(frame: window.bounds)
    cover.backgroundColor = UIColor(red: 22/255, green: 61/255, blue: 50/255, alpha: 1)
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(cover)
    privacyCover = cover
  }

  @objc private func reveal(_ notification: Notification) {
    guard let scene = notification.object as? UIWindowScene,
          window?.windowScene === scene else { return }
    privacyCover?.removeFromSuperview()
    privacyCover = nil
  }
}
