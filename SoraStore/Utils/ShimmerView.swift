//
//  ShimmerView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI

struct ShimmerView: View {
    var cornerRadius: CGFloat = 12
//    var height: CGFloat = 100
//    var width: CGFloat? = nil

    @State private var isAnimating = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.gray.opacity(0.3))

            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.4),
                            Color.white.opacity(0)
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .rotationEffect(.degrees(20))
                .offset(x: isAnimating ? 300 : -300)
        }
       // .frame(width: width, height: height)
        .clipped()
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                isAnimating = true
            }
        }
    }
}











struct HomeCategoryCardShimmerView: View {
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height // Needed for consistent height calculation

    var body: some View {
        VStack(spacing: 5) { // Matches the spacing in CategoryItem
            // Shimmering Circle placeholder for the image
            Circle()
                .fill(Color.gray.opacity(0.3)) // Placeholder color
                .frame(width: w * 0.17, height: w * 0.17)
                .shimmer() // Apply the shimmer effect

            // Shimmering Rectangle placeholder for the text
            Rectangle()
                .fill(Color.gray.opacity(0.3)) // Placeholder color
                .frame(width: w * 0.1, height: w * 0.0242) // Approximate size of one line of text
                .cornerRadius(4) // Slightly rounded corners for text placeholder
                .shimmer() // Apply the shimmer effect

            // Another rectangle for a potential second line of text
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: w * 0.15, height: w * 0.022) // Longer to imply more text
                .cornerRadius(4)
                .shimmer() // Apply the shimmer effect

            Spacer() // Pushes content to the top, matching HomeCategoryCardView
        }
        .frame(width: w * 0.17) // Consistent overall card size
    }
}


struct BannerShimmerView: View {
    let height: CGFloat
    let width: CGFloat

    var body: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3)) // Placeholder color
            .frame(width: width * 0.98, height: height * 0.25) // Match your banner frame
            .cornerRadius(10)
            .redacted(reason: .placeholder) // Apply the shimmer effect
            .shimmer() // Assuming you have a .shimmering() modifier (e.g., from a library or custom)
    }
}





struct ProductSectionShimmerView: View {
    let screenWidth: CGFloat
    let screenHeight: CGFloat // If needed for height calculation

    var body: some View {
        VStack(alignment: .leading) {
            // Placeholder for HeadingWithSeeAll title
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: screenWidth * 0.4, height: 20)
                .cornerRadius(4)
                .padding(.horizontal, screenWidth * 0.05)
                .padding(.bottom, 8)
                .shimmer() // Apply shimmer effect

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(0..<3) { _ in // Show a few shimmer product cards
                        VStack(alignment: .leading) {
                            Rectangle() // Image placeholder
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: screenWidth * 0.35, height: screenWidth * 0.35)
                                .cornerRadius(8)
                                .shimmer()

                            Rectangle() // Title placeholder
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: screenWidth * 0.25, height: 15)
                                .cornerRadius(4)
                                .shimmer()

                            Rectangle() // Price placeholder
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: screenWidth * 0.15, height: 12)
                                .cornerRadius(4)
                                .shimmer()
                        }
                        .frame(width: screenWidth * 0.35) // Approximate card width
                    }
                }
                .padding(.horizontal, screenWidth * 0.05)
            }
        }
        .padding(.vertical, 10) // Add some vertical padding for separation
    }
}

// Ensure you have a .shimmering() ViewModifier,
// e.g., from a library or a custom implementation like the one provided previously.
