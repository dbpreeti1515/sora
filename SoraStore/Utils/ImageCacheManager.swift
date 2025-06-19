//
//  ImageCacheManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 17/06/25.
//


import UIKit
import Foundation

// MARK: - CacheKey for NSCache

/// A simple key for the cache, using NSObject & NSCopying for NSCache compatibility.
fileprivate class CacheKey: NSObject, NSCopying {
    let key: String

    init(key: String) {
        self.key = key
    }

    func copy(with zone: NSZone? = nil) -> Any {
        return CacheKey(key: key)
    }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CacheKey else { return false }
        return key == other.key
    }

    override var hash: Int {
        return key.hashValue
    }
}

// MARK: - ImageCacheManager

/// Manages in-memory caching of UIImages using NSCache.
class ImageCacheManager {
    static let shared = ImageCacheManager() // Singleton instance

    // Using NSCache for UIImage
    private let cache = NSCache<CacheKey, UIImage>()

    private init() {
        // Optional: Configure cache limits
        // cache.totalCostLimit = 1024 * 1024 * 100 // 100 MB
          cache.countLimit = 50 // Max 50 images
    }

    /// Stores an image in the cache.
    /// - Parameters:
    ///   - image: The UIImage to store.
    ///   - forKey: The URL string to associate with the image.
    func setImage(_ image: UIImage?, forKey url: String) {
        guard let image = image, !url.isEmpty else {
            // print("Attempted to set nil image or empty URL key in cache.")
            return
        }
        cache.setObject(image, forKey: CacheKey(key: url))
        // print("Image stored in cache for URL: \(url)") // Uncomment for debugging
    }

    /// Retrieves an image from the cache.
    /// - Parameter forKey: The URL string to retrieve the image for.
    /// - Returns: The UIImage if found in the cache, otherwise nil.
    func getImage(forKey url: String) -> UIImage? {
        let cachedImage = cache.object(forKey: CacheKey(key: url))
        if cachedImage != nil {
            // print("Image retrieved from cache for URL: \(url)") // Uncomment for debugging
        } else {
            // print("Image not found in cache for URL: \(url)") // Uncomment for debugging
        }
        return cachedImage
    }
    
    func removeImage(forKey url: String) {
       cache.removeObject(forKey:  CacheKey(key: url))
    }

    /// Clears the entire image cache.
    func clearCache() {
        cache.removeAllObjects()
        print("Image cache cleared.")
    }
}
//import UIKit // Required for UIImage
//import Foundation // Required for URL and basic types
//import SwiftUI
//
//
//// A simple key for the cache, using NSString for NSCache compatibility
//    fileprivate class CacheKey: NSObject, NSCopying {
//        let key: String
//
//        init(key: String) {
//            self.key = key
//        }
//
//        func copy(with zone: NSZone? = nil) -> Any {
//            return CacheKey(key: key)
//        }
//
//        override func isEqual(_ object: Any?) -> Bool {
//            guard let other = object as? CacheKey else { return false }
//            return key == other.key
//        }
//
//        override var hash: Int {
//            return key.hashValue
//        }
//    }
//
//    // Our ImageCache manager
//    class ImageCacheManager {
//        static let shared = ImageCacheManager() // Singleton instance
//
//        // Using NSCache for UIImage
//        private let cache = NSCache<CacheKey, UIImage>()
//
//        private init() {
//         
//        }
//
//
//        func setImage(_ image: UIImage?, forKey url: String?) {
//            cache.setObject(image ?? UIImage(), forKey: CacheKey(key: url ?? ""))
//    //        print("Image stored in cache for URL: \(url)")
//        }
//
//        /// Retrieves an image from the cache.
//        /// - Parameter url: The URL string to retrieve the image for.
//        /// - Returns: The UIImage if found in the cache, otherwise nil.
//        func getImage(forKey url: String) -> UIImage? {
//            let cachedImage = cache.object(forKey: CacheKey(key: url))
//            if cachedImage != nil {
//                print("Image retrieved from cache for URL: \(url)")
//            } else {
//                print("Image not found in cache for URL: \(url)")
//            }
//            return cachedImage
//        }
//        
//        /// Clears the entire image cache.
//        func clearCache() {
//            cache.removeAllObjects()
//            print("Image cache cleared.")
//        }
//    }
//
//    // --- End ImageCacheManager and CacheKey ---
//
//    extension Image {
//        func toUIImage() -> UIImage? {
//            let controller = UIHostingController(rootView: self)
//            controller.view.backgroundColor = .clear
//            let size = controller.sizeThatFits(in: UIScreen.main.bounds.size)
//            controller.view.bounds = CGRect(origin: .zero, size: size)
//            
//            let renderer = UIGraphicsImageRenderer(size: size)
//            return renderer.image { _ in
//                controller.view.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
//            }
//        }
//    }
