//
//  FavoriteEmptyStateView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 02/07/25.
//

import SwiftUI

// MARK: - Main FavoriteEmptyStateView
struct FavoriteEmptyStateView: View {
    @State private var scale: CGFloat = 0.4 // Start small for bounce-in
    @State private var opacity: Double = 0.0
    @State private var shadowRadius: CGFloat = 0
    @State private var rotation: Double = 0

    var w = UIScreen.main.bounds.size.width

    var body: some View {
        VStack {
            VStack(spacing: 16) {
                Spacer()
                ZStack {
                    Circle()
                        .fill(AppColors.buttonBgLightColor)
                        .frame(width: w * 0.271, height: w * 0.271)
                        .shadow(color: .gray.opacity(0.3), radius: shadowRadius)

                    Image("imgFavorite")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.094, height: w * 0.094)
                        .scaleEffect(scale)
                        .opacity(opacity)
                        .rotationEffect(.degrees(rotation))
                        .onAppear {
                            // Bounce-in entrance
                            withAnimation(.interpolatingSpring(stiffness: 120, damping: 10).delay(0.1)) {
                                scale = 1.3
                                opacity = 1.0
                                shadowRadius = 4
                            }

                            // Settle into heartbeat loop
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                withAnimation(Animation.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                                    scale = 1.15
                                    opacity = 0.85
                                    shadowRadius = 8
                                }

                                // Optional wiggle
                                withAnimation(Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                                    rotation = 3
                                }
                            }
                        }
                }

                VStack(spacing: 6) {
                    MyMontserratText(
                        text: "favoriteEmpty",
                        fontSize: w * 0.043,
                        color: .black,
                        fontWeight: .medium,
                        textAlign: .center
                    )

                    MyMontserratText(
                        text: "msgFavoriteEmpty",
                        fontSize: w * 0.0376,
                        color: AppColors.secondaryText,
                        fontWeight: .regular,
                        textAlign: .center
                    )
                }
                .padding(.horizontal, 20)
                Spacer()
            }

            Spacer()
        }
    }
}


#Preview {
    FavoriteEmptyStateView()
}
