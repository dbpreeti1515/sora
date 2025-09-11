import SwiftUI
import UIKit

extension UINavigationController: UIGestureRecognizerDelegate {
    open override func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return viewControllers.count > 1 // Only allow if there’s something to pop
    }
}

extension View {
    func enableSwipeBack() -> some View {
        self.onAppear {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first,
               let nav = window.rootViewController as? UINavigationController {
                
                if let gesture = nav.interactivePopGestureRecognizer {
                    gesture.isEnabled = true
                    gesture.delegate = nil
                }
            }
        }
    }
}
