//
//  EmptyCartView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import SwiftUI

// MARK: - ShimmerEffect (Assuming this is defined elsewhere in your project)
// (Keeping it for context, although not directly used in EmptyCartView)
struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0

    let duration: Double
    let blendMode: BlendMode

    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(gradient: Gradient(colors: [.clear, Color.white.opacity(0.4), .clear]),
                               startPoint: .leading,
                               endPoint: .trailing)
                    .mask(content)
                    .offset(x: phase * 200)
                    .animation(
                        Animation.linear(duration: duration)
                            .repeatForever(autoreverses: false),
                        value: phase
                    )
            )
            .onAppear {
                phase = 1
            }
    }
}

extension View {
    func shimmer(duration: Double = 1.5, blendMode: BlendMode = .normal) -> some View {
        self.modifier(ShimmerEffect(duration: duration, blendMode: blendMode))
    }
}



// MARK: - EmptyCartView: More Effective Animations
struct EmptyCartView: View {
    // Assuming you have an AppRouter or similar for navigation

    var w = UIScreen.main.bounds.size.width
    var body: some View {

                VStack {
                    
                    VStack(spacing: 16) {
                        
                        ZStack {
                            Circle()
                                .fill(AppColors.buttonBgLightColor)
                                .frame(width: w * 0.171, height: w * 0.171)
                            Image("imgCart")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.094, height: w * 0.094)
                                .background(AppColors.buttonBgLightColor)
                            //.clipShape(Circle())
                        }
                        
                        VStack(spacing: 2) {
                            MyMontserratText(text: "Your cart is empty",fontSize: w *  0.043, color: .black, fontWeight: .medium, textAlign: .center)
                            
                            MyMontserratText(text: "Start filling your cart now",fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
                        }.padding(.horizontal, 20)
                        
                    }
                    
                    Spacer() // Pushes content to the center vertically
                    
                }
         
    }

}


// MARK: - Preview Provider (for Xcode Canvas)
struct EmptyCartView_Previews: PreviewProvider {
    static var previews: some View {
        EmptyCartView()
    }
}
