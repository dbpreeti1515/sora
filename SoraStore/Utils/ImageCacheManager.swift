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

/// Manages in-memory caching of UIImages using NSCache with dynamic limits and thread safety.
class ImageCacheManager {
    static let shared = ImageCacheManager() // Singleton instance

    // Using NSCache for UIImage with dynamic limits
    private let cache = NSCache<CacheKey, UIImage>()
    private let queue = DispatchQueue(label: "com.sorastore.imagecache", attributes: .concurrent) // Thread-safe queue

    private init() {
        // Dynamically set cache limits based on device memory
        let memoryInMB = ProcessInfo.processInfo.physicalMemory / (1024 * 1024)
        let totalCostLimit = min(max(50 * 1024 * 1024, Int(memoryInMB) * 1024 * 1024 / 10), 200 * 1024 * 1024) // 5-20% of physical memory, capped at 200 MB
        let countLimit = min(max(20, Int(memoryInMB) / 100), 100) // 20-100 images based on memory
        cache.totalCostLimit = totalCostLimit
        cache.countLimit = countLimit
        print("ImageCache initialized: totalCostLimit = \(totalCostLimit / (1024 * 1024)) MB, countLimit = \(countLimit)")
    }

    /// Stores an image in the cache with its estimated memory cost.
    /// - Parameters:
    ///   - image: The UIImage to store.
    ///   - forKey: The URL string to associate with the image.
    func setImage(_ image: UIImage?, forKey url: String) {
        guard let image = image, !url.isEmpty else {
            print("Attempted to set nil image or empty URL key in cache.")
            return
        }
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            let cost = self.calculateMemoryCost(for: image)
            self.cache.setObject(image, forKey: CacheKey(key: url), cost: cost)
            print("Image stored in cache for URL: \(url), cost: \(cost) bytes")
        }
    }

    /// Retrieves an image from the cache.
    /// - Parameter forKey: The URL string to retrieve the image for.
    /// - Returns: The UIImage if found in the cache, otherwise nil.
    func getImage(forKey url: String) -> UIImage? {
        var cachedImage: UIImage?
        queue.sync {
            cachedImage = cache.object(forKey: CacheKey(key: url))
        }
        if cachedImage != nil {
            print("Image retrieved from cache for URL: \(url)")
        } else {
            print("Image not found in cache for URL: \(url)")
        }
        return cachedImage
    }

    /// Removes a specific image from the cache.
    /// - Parameter forKey: The URL string to remove the image for.
    func removeImage(forKey url: String) {
        queue.async(flags: .barrier) {
            self.cache.removeObject(forKey: CacheKey(key: url))
            print("Image removed from cache for URL: \(url)")
        }
    }

    /// Clears the entire image cache.
    func clearCache() {
        queue.async(flags: .barrier) {
            self.cache.removeAllObjects()
            print("Image cache cleared at \(Date())")
        }
    }

    /// Calculates the approximate memory cost of an image in bytes.
    private func calculateMemoryCost(for image: UIImage) -> Int {
        guard let cgImage = image.cgImage else { return 0 }
        let bytesPerPixel = 4 // RGBA
        let cost = cgImage.width * cgImage.height * bytesPerPixel
        return min(cost, 10 * 1024 * 1024) // Cap at 10 MB per image to prevent outliers
    }
}
