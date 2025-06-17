//
//  ImageViewLoad.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI

// MARK: - ImageView with Caching
struct ImageView: View {
    let urlString: String
    

    // the ImageView itself is constrained by its parent for the actual image,
    // but ShimmerView might need dimensions.
    var shimmerWidth: CGFloat? = nil
    var shimmerHeight: CGFloat? = nil

    var body: some View {
        // First, check if the image is in the NSCache
        if let cachedImage = ImageCacheManager.shared.getImage(forKey: urlString) {
            Image(uiImage: cachedImage)
                .resizable()
                .scaledToFill() // Keep your original scaling
        } else {
            // If not in cache, use AsyncImage to download
            AsyncImage(url: URL(string: urlString)) { phase in
                switch phase {
                case .empty:
                    // Show shimmer effect while loading, passing dimensions if needed
                    ShimmerView(height: shimmerHeight ?? .infinity, width: shimmerWidth ?? .infinity)
                        // .shimmerEffect() // ShimmerView should already have this
                case .success(let image):
                        image
                        .resizable()
                        .scaledToFill()
                    // Store the downloaded UIImage in the cache
                    // AsyncImage's `image` parameter in .success is a SwiftUI.Image.
                    // To cache it as UIImage, we need to convert it.
                    // This is a common pattern for caching network images.
                        .task(id: urlString) { // Re-run task if urlString changes
                                // Convert the SwiftUI.Image to UIImage and cache it
                              if let uiImage = image.toUIImage() {
                                  ImageCacheManager.shared.setImage(uiImage, forKey: urlString)
                              } else {
                                  print("Failed to convert SwiftUI.Image to UIImage for caching.")
                            }
                        }
          
                case .failure:
                    Color.gray.opacity(0.5) // Show a gray color if the image fails to load
                @unknown default:
                    EmptyView()
                }
            }
        }
    }
}


