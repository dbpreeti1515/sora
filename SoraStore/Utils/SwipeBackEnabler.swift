//
//  SwipeBackEnabler.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 28/07/25.
//

import SwiftUI

struct SwipeBackEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        let controller = EnableSwipeBackController()
        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

/// Custom view controller that enables swipe back when added to a UINavigationController
final class EnableSwipeBackController: UIViewController {
    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        
        // Enable swipe back gesture if inside a UINavigationController
        if let nav = parent?.navigationController {
            nav.interactivePopGestureRecognizer?.isEnabled = true
            nav.interactivePopGestureRecognizer?.delegate = nil
        }
    }
}

extension View {
    func enableSwipeBack() -> some View {
        background(SwipeBackEnabler()) // more predictable than ZStack
    }
}
