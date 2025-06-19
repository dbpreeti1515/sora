//
//  ImageStore.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 19/06/25.
//

import CoreData
import UIKit


// Make sure your SoraStoreModel entity in your .xcdatamodeld has attributes:
// - url: String
// - imageData: Data

class SoraStoreModel: NSManagedObject {
    @NSManaged public var imageData: Data?
    @NSManaged public var url: String?
}


extension SoraStoreModel {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<SoraStoreModel> {
        return NSFetchRequest<SoraStoreModel>(entityName: "SoraStoreModel")
    }
}

class ImageManager {
    static let shared = ImageManager()
    private let context = CoreDataManager.shared.container.viewContext

    /// Saves a UIImage as PNG data to Core Data, using a key for identification.
    /// If an image with the given key already exists, its data will be updated.
    /// - Parameters:
    ///   - image: The UIImage to save.
    ///   - key: A unique string identifier for the image (e.g., a URL or UUID).
    func save(image: UIImage, for key: String) {
        guard let data = image.pngData() else {
            print("❌ ImageManager: Failed to convert UIImage to PNG data for key: \(key)")
            return
        }

        let request = SoraStoreModel.fetchRequest()
        request.predicate = NSPredicate(format: "url == %@", key)

        do {
            if let existingImage = try context.fetch(request).first {
                existingImage.imageData = data
                print("✅ ImageManager: Updated existing image for key: \(key)")
            } else {
                let newImage = SoraStoreModel(context: context)
                newImage.url = key
                newImage.imageData = data
                print("✅ ImageManager: Created new image entry for key: \(key)")
            }
            try context.save()
            print("✅ ImageManager: Successfully saved image to Core Data for key: \(key)")
        } catch {
            print("❌ ImageManager: Failed to save image for key \(key). Error: \(error.localizedDescription)")
        }
    }

    /// Loads a UIImage from Core Data using a given key.
    /// - Parameter key: The unique string identifier for the image.
    /// - Returns: The loaded UIImage if found, otherwise nil.
    func loadImage(for key: String) -> UIImage? {
        let request = SoraStoreModel.fetchRequest()
        request.predicate = NSPredicate(format: "url == %@", key)

        do {
            if let result = try context.fetch(request).first,
               let imageData = result.imageData {
                print("✅ ImageManager: Successfully loaded image from Core Data for key: \(key)")
                return UIImage(data: imageData)
            } else {
                print("ℹ️ ImageManager: No image found for key: \(key)")
            }
        } catch {
            print("❌ ImageManager: Failed to load image for key \(key). Error: \(error.localizedDescription)")
        }
        return nil
    }
}
