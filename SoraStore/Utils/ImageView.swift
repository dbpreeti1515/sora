//
//  ImageViewLoad.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI
import SDWebImageSwiftUI
import SDWebImage

/// A custom image view that loads images from a URL, caches them, and displays a shimmer effect while loading.
struct ImageView: View {
    let urlString: String
    var placeholderImage: String? = "placeholder_image"
    var shimmerWidth: CGFloat? = nil
    var shimmerHeight: CGFloat? = nil
    var targetSize: CGSize? = nil // Optional target size for downscaling
    

    
    let imageLoadingContext: [SDWebImageContextOption: Any] = [
        .imageScaleFactor: UIScreen.main.scale,
        .storeCacheType: SDImageCacheType.all.rawValue,
        .imageThumbnailPixelSize : CGSize(width: 200, height: 200)
    ]
    @State private var aspectRatio: CGFloat? = nil
    @State private var imageOpacity: Double = 0.0
    
    var body: some View {
        WebImage(url: URL(string: urlString),
                 options: [.highPriority, .retryFailed, .scaleDownLargeImages],
                 context: imageLoadingContext) { image in
            image
                .resizable()
                .scaledToFit()
                .opacity(imageOpacity)
                .onAppear {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        imageOpacity = 1.0
                    }
                }
            
        } placeholder: {
            //if urlString.isEmpty {
            Image("placeholder_image")
                .resizable()
                .scaledToFit()
                .padding(10)
            
//            } else {
//                ProgressView().tint(AppColors.primary)
//            }
        }
      //  .indicator(.activity)
        
        .transition(.opacity)
        .scaledToFill()
    }
    
    

}


//
//struct ImageView: View {
//    let urlString: String
//    @State private var image: UIImage?
//    var shimmerWidth: CGFloat? = nil
//    var shimmerHeight: CGFloat? = nil
//
//    var body: some View {
//        Group {
//            if let image = image {
//                Image(uiImage: image)
//                    .resizable()
//                    .scaledToFill()
//            } else {
//                ShimmerView(
//                    height: shimmerHeight ?? .infinity,
//                    width: shimmerWidth ?? .infinity
//                )
//                    .onAppear {
//                        loadImage()
//                    }
//            }
//        }
//    }
//
//    func loadImage() {
//        // 1. Check Core Data
//        if let saved = ImageManager.shared.loadImage(for: urlString) {
//            self.image = saved
//            return
//        }
//
//        // 2. Download from network
//        guard let url = URL(string: urlString) else { return }
//        URLSession.shared.dataTask(with: url) { data, _, _ in
//            guard let data = data,
//                  let downloaded = UIImage(data: data) else { return }
//
//            DispatchQueue.main.async {
//                self.image = downloaded
//                ImageManager.shared.save(image: downloaded, for: urlString)
//            }
//        }.resume()
//    }
//}




// MARK: - ImageView with Caching
//struct ImageView: View {
//    let urlString: String
//
//
//    // the ImageView itself is constrained by its parent for the actual image,
//    // but ShimmerView might need dimensions.
//    var shimmerWidth: CGFloat? = nil
//    var shimmerHeight: CGFloat? = nil
//
//    var body: some View {
//        // First, check if the image is in the NSCache
//        if let cachedImage = ImageCacheManager.shared.getImage(forKey: urlString) {
//            Image(uiImage: cachedImage)
//                .resizable()
//                .scaledToFill() // Keep your original scaling
//        } else {
//            // If not in cache, use AsyncImage to download
//            AsyncImage(url: URL(string: urlString)) { phase in
//                switch phase {
//                case .empty:
//                    // Show shimmer effect while loading, passing dimensions if needed
//                    ShimmerView(height: shimmerHeight ?? .infinity, width: shimmerWidth ?? .infinity)
//                        // .shimmerEffect() // ShimmerView should already have this
//                case .success(let image):
//                        image
//                        .resizable()
//                        .scaledToFill()
//
//                        .task(id: urlString) { // Re-run task if urlString changes
//                              if let uiImage = image.toUIImage() {
//                                  ImageCacheManager.shared.setImage(uiImage, forKey: urlString)
//                              } else {
//                                  print("Failed to convert SwiftUI.Image to UIImage for caching.")
//                            }
//                        }
//
//                case .failure:
//                    Color.gray.opacity(0.5) // Show a gray color if the image fails to load
//                @unknown default:
//                    EmptyView()
//                }
//            }
//        }
//    }
//}



extension Array where Element == [String: Any] {
    // Method to convert the array to JSON string
    func toJSON() -> String? {
        do {
            // Serialize the array to JSON
            let jsonData = try JSONSerialization.data(withJSONObject: self, options: .prettyPrinted)
            
            // Convert JSON data to a readable string
            if let jsonString = String(data: jsonData, encoding: .utf8) {
                return jsonString
            }
        } catch {
            print("Error encoding JSON: \(error)")
            return nil
        }
        return nil
    }
}
