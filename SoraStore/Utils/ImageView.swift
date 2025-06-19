//
//  ImageViewLoad.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI
///// and displays a shimmer effect while loading.
struct ImageView: View {
    let urlString: String

    // Optional: Pass specific dimensions for the shimmer effect.
    // If nil, ShimmerView will try to fill the available space.
    var shimmerWidth: CGFloat? = nil
    var shimmerHeight: CGFloat? = nil

    @State private var loadedImage: UIImage? = nil
    @State private var isLoading: Bool = true
    @State private var hasError: Bool = false

    var body: some View {
        Group {
            if let uiImage = loadedImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else if hasError {
                Color.gray.opacity(0.5) // Show a gray color if the image fails to load
            } else {
                // Show shimmer effect while loading.
                // ShimmerView will inherit the frame from its parent (e.g., Circle().overlay).
                ShimmerView().frame(width: shimmerWidth ?? .infinity, height: shimmerHeight ?? .infinity)
            }
        }
        // .task(id:) is ideal for asynchronous operations tied to view lifecycle
        // and automatically cancels/restarts if `urlString` changes.
        .task(id: urlString) {
            // Reset states before starting a new load
            isLoading = true
            hasError = false
            loadedImage = nil

            // Attempt to load the image (from cache or network)
            await loadImage()
        }
    }

    /// Loads the image from cache or network.
    private func loadImage() async {
        // 1. Check Cache First
        if let cached = ImageCacheManager.shared.getImage(forKey: urlString) {
            loadedImage = cached
            isLoading = false
            return // Image found in cache, no need to download
        }

        // 2. Not in cache, download it
        guard let url = URL(string: urlString) else {
            hasError = true
            isLoading = false
            print("ImageView Error: Invalid URL provided: \(urlString)")
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            // Basic HTTP status code check
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("ImageView Error: Bad HTTP response (\((response as? HTTPURLResponse)?.statusCode ?? 0)) for URL: \(urlString)")
                hasError = true
                isLoading = false
                return
            }

            // Convert raw data to UIImage
            if let uiImage = UIImage(data: data)?.jpegData(compressionQuality: 0.5) {
                loadedImage = UIImage(data: uiImage)
                // Store the UIImage in the cache
                ImageCacheManager.shared.setImage(loadedImage, forKey: urlString)
            } else {
                hasError = true
                print("ImageView Error: Failed to convert data to UIImage for URL: \(urlString)")
            }
        } catch {
            hasError = true
            print("ImageView Error: Failed to download image for URL: \(urlString), Error: \(error.localizedDescription)")
        }

        isLoading = false // Loading process is complete (success or failure)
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


