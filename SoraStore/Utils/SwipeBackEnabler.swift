import SwiftUI
import UIKit

struct SwipeBackEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        EnableSwipeBackController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // No repeated logic here — prevents re-trigger on every SwiftUI update
    }
}

/// A controller that enables swipe-back gesture only once in its lifecycle
final class EnableSwipeBackController: UIViewController {
    private var didEnableSwipe = false
    
    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        
        guard let nav = parent?.navigationController, !didEnableSwipe else { return }
        
        if let gesture = nav.interactivePopGestureRecognizer {
            gesture.isEnabled = true
            gesture.delegate = nil
        }
        
        didEnableSwipe = true
    }
}

extension View {
    func enableSwipeBack() -> some View {
        self.background(
            SwipeBackEnabler()
                .allowsHitTesting(false) // Prevents blocking touches
        )
    }
}
