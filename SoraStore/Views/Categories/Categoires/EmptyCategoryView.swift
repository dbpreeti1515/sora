//
//  EmptyCategoryView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 01/08/25.
//

import SwiftUI


#Preview {
    EmptyCategoryViewNew()
}



struct EmptyCategoryViewNew: View {
    @State private var iconScale: CGFloat = 0.3
    @State private var ringOpacity: Double = 0.0
    @State private var textFadeIn = false

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                // Glowing Ring Effect
                Circle()
                    .stroke(AppColors.primary.opacity(ringOpacity), lineWidth: 10)
                    .frame(width: 140, height: 140)
                    .blur(radius: 10)
                    .scaleEffect(iconScale)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: ringOpacity)

                // Main Icon Circle
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 120, height: 120)

                // Category Icon
                Image(systemName: "square.grid.2x2.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .foregroundColor(AppColors.primary)
                    .scaleEffect(iconScale)
                    .animation(.spring(response: 0.6, dampingFraction: 0.6), value: iconScale)
            }

            // Animated Text
            VStack(spacing: 8) {
                
                Text("No Categories Found")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .opacity(textFadeIn ? 1 : 0)
                    .offset(y: textFadeIn ? 0 : 10)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: textFadeIn)

                Text("There are no categories to display right now. Please check back later.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .opacity(textFadeIn ? 1 : 0)
                    .offset(y: textFadeIn ? 0 : 10)
                    .animation(.easeOut(duration: 0.6).delay(0.45), value: textFadeIn)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
        .onAppear {
            iconScale = 1.0
            ringOpacity = 0.3
            textFadeIn = true
        }
    }
}
