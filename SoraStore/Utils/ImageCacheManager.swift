//
//  ImageCacheManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 17/06/25.
//

import UIKit // Required for UIImage
import Foundation // Required for URL and basic types
import SwiftUI


// A simple key for the cache, using NSString for NSCache compatibility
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

// Our ImageCache manager
class ImageCacheManager {
    static let shared = ImageCacheManager() // Singleton instance

    // Using NSCache for UIImage
    private let cache = NSCache<CacheKey, UIImage>()

    private init() {
        // You can configure cache limits if needed (optional)
        // cache.countLimit = 100 // Maximum number of objects
        // cache.totalCostLimit = 1024 * 1024 * 50 // 50 MB total cost
    }

    /// Stores an image in the cache.
    /// - Parameters:
    ///   - image: The UIImage to store.
    ///   - url: The URL string to use as the key for the image.
    func setImage(_ image: UIImage?, forKey url: String?) {
        cache.setObject(image ?? UIImage(), forKey: CacheKey(key: url ?? ""))
        print("Image stored in cache for URL: \(url)")
    }

    /// Retrieves an image from the cache.
    /// - Parameter url: The URL string to retrieve the image for.
    /// - Returns: The UIImage if found in the cache, otherwise nil.
    func getImage(forKey url: String) -> UIImage? {
        let cachedImage = cache.object(forKey: CacheKey(key: url))
        if cachedImage != nil {
            print("Image retrieved from cache for URL: \(url)")
        } else {
            print("Image not found in cache for URL: \(url)")
        }
        return cachedImage
    }
    
    /// Clears the entire image cache.
    func clearCache() {
        cache.removeAllObjects()
        print("Image cache cleared.")
    }
}

// --- End ImageCacheManager and CacheKey ---

extension Image {
    func toUIImage() -> UIImage? {
        let controller = UIHostingController(rootView: self)
        controller.view.backgroundColor = .clear
        let size = controller.sizeThatFits(in: UIScreen.main.bounds.size)
        controller.view.bounds = CGRect(origin: .zero, size: size)
        
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            controller.view.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
        }
    }
}
