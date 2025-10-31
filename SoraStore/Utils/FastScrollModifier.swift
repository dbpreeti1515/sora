//
//  FastScrollModifier.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/09/25.
//

import SwiftUI

// MARK: - ScrollView Modifier for Fast Scrolling
struct SmoothScrollModifier: UIViewRepresentable {
    let decelerationRate: UIScrollView.DecelerationRate

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false

        // Configure scroll once UI is attached
        DispatchQueue.main.async {
            if let scrollView = findScrollView(from: view) {
                scrollView.decelerationRate = decelerationRate
                scrollView.alwaysBounceVertical = true
                scrollView.showsVerticalScrollIndicator = false
            }
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    // MARK: - Helper to find the nearest UIScrollView
    private func findScrollView(from view: UIView) -> UIScrollView? {
        var responder: UIResponder? = view
        while let next = responder?.next {
            if let scrollView = next as? UIScrollView {
                return scrollView
            }
            responder = next
        }
        return nil
    }
}




extension View {
    /// Adds smooth scrolling with system-optimized deceleration rate
    func smoothScroll(_ rate: UIScrollView.DecelerationRate = .fast) -> some View {
        self.background(SmoothScrollModifier(decelerationRate: rate))
    }
}
