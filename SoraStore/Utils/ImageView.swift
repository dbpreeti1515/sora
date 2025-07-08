//
//  ImageViewLoad.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI
import SDWebImageSwiftUI

/// A custom image view that loads images from a URL, caches them, and displays a shimmer effect while loading.
struct ImageView: View {
    let urlString: String
    var shimmerWidth: CGFloat? = nil
    var shimmerHeight: CGFloat? = nil
    var targetSize: CGSize? = nil // Optional target size for downscaling

    @State private var loadedImage: UIImage? = nil
    @State private var isLoading: Bool = true
    @State private var hasError: Bool = false
    @State private var retryCount: Int = 0
    private let maxRetries: Int = 2

    var body: some View {
        Group {
//            WebImage(url: URL(string: urlString)) { image in
//                   image.resizable()
//                scaledToFill()
//                .frame(width: targetSize?.width, height: targetSize?.height)// Control layout like SwiftUI.AsyncImage, you must use this modifier or the view will use the image bitmap size
//               } placeholder: {
//                   ShimmerView()
//                       .frame(width: shimmerWidth ?? targetSize?.width ?? .infinity,
//                              height: shimmerHeight ?? targetSize?.height ?? .infinity)
//               }
//               // Supports options and context, like `.delayPlaceholder` to show placeholder only when error
//               .onSuccess { image, data, cacheType in
//                   // Success
//                   // Note: Data exist only when queried from disk cache or network. Use `.queryMemoryData` if you really need data
//               }
//               .indicator(.activity) // Activity Indicator
//               .transition(.fade(duration: 0.5)) // Fade Transition with duration
//               .scaledToFit()
//               .frame(width: shimmerWidth ?? targetSize?.width ?? .infinity, height: shimmerHeight ?? targetSize?.height ?? .infinity, alignment: .center)
            
            if let uiImage = loadedImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: targetSize?.width, height: targetSize?.height)
            } else if hasError {
                Color.gray.opacity(0.5) // Fallback for errors
                    .overlay(Text("Error").foregroundColor(.white).font(.caption))
            } else {
                ShimmerView()
                    .frame(width: shimmerWidth ?? targetSize?.width ?? .infinity,
                           height: shimmerHeight ?? targetSize?.height ?? .infinity)
            }
        }
        .task(id: urlString) {
            await loadImage()
        }
    }
    

    /// Loads the image from cache or network with retry logic.
    private func loadImage() async {
        // Reset states
        isLoading = true
        hasError = false
        loadedImage = nil

        // Check cache first
        if let cached = ImageCacheManager.shared.getImage(forKey: urlString) {
            loadedImage = cached
            isLoading = false
            return
        }

        // Validate URL
        guard let url = URL(string: urlString), !urlString.isEmpty else {
            hasError = true
            isLoading = false
            print("ImageView Error: Invalid URL - \(urlString) at \(Date())")
            return
        }

        // Retry loop
        while retryCount <= maxRetries {
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                guard let httpResponse = response as? HTTPURLResponse, 200...299 ~= httpResponse.statusCode else {
                    print("ImageView Error: Bad HTTP response (\((response as? HTTPURLResponse)?.statusCode ?? 0)) for \(urlString) at \(Date())")
                    throw URLError(.badServerResponse)
                }

                if let uiImage = await resizeImage(data: data) {
                    loadedImage = uiImage
                //let targetSize = CGSize(width: 400, height: 400) // Adjust target size based on display needs
                  //     ,,  let uiImages = uiImage.downsample(to: targetSize)
                    ImageCacheManager.shared.setImage(uiImage, forKey: urlString)
                } else {
                    throw URLError(.cannotDecodeContentData)
                }
                break // Success, exit loop
            } catch {
                retryCount += 1
                if retryCount > maxRetries {
                    hasError = true
                    print("ImageView Error: Failed to load \(urlString) after \(maxRetries) retries, Error: \(error.localizedDescription) at \(Date())")
                    break
                }
                print("ImageView Retry \(retryCount) for \(urlString) due to \(error.localizedDescription) at \(Date())")
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1-second delay before retry
            }
        }

        isLoading = false
    }

    /// Resizes the image to the target size or a default size if specified.
    private func resizeImage(data: Data) async -> UIImage? {
        guard let image = UIImage(data: data) else { return nil }
        guard let targetSize = targetSize else { return image } // Return original if no target size

        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}


extension UIImage {
    func downsample(to size: CGSize, scale: CGFloat = UIScreen.main.scale) -> UIImage? {
        let imageRatio = self.size.width / self.size.height
        let viewRatio = size.width / size.height

        var newSize = size
        if imageRatio > viewRatio {
            newSize.height = size.width / imageRatio
        } else {
            newSize.width = size.height * imageRatio
        }

        let renderer = UIGraphicsImageRenderer(size: newSize, format: self.imageRendererFormat)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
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
