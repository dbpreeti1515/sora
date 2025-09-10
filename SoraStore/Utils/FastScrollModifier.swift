//
//  FastScrollModifier.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/09/25.
//

import SwiftUI

// MARK: - ScrollView Modifier for Fast Scrolling
struct FastScrollModifier: ViewModifier {
    let customRate: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(
                ScrollConfigurator(customRate: customRate)
            )
    }
}

struct ScrollConfigurator: UIViewRepresentable {
    let customRate: CGFloat
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        DispatchQueue.main.async {
            if let scrollView = view.closestViewController?.view.subviews.compactMap({ $0 as? UIScrollView }).first {
                scrollView.decelerationRate = UIScrollView.DecelerationRate(rawValue: customRate)
            }
        }
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
}

extension UIView {
    var closestViewController: UIViewController? {
        sequence(first: self) { $0.next as? UIView }
            .first { $0 is UIViewController } as? UIViewController
    }
}

extension View {
    func enableFastScroll(rate: CGFloat = 0.9) -> some View {
        self.modifier(FastScrollModifier(customRate: rate))
    }
}
