//
//  CoreDataManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 10/06/25.
//

import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()
    
    let container: NSPersistentContainer
    
    private init() {
        container = NSPersistentContainer(name: "SoraStoreModel") // ⚠️ Replace with your .xcdatamodeld filename
        container.loadPersistentStores { desc, error in
            if let error = error {
                fatalError("Failed to load store: \(error)")
            }
        }
    }
    
    var context: NSManagedObjectContext {
        container.viewContext
    }
    
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                debugPrint("Error saving context: \(error)")
            }
        }
    }
}



extension CoreDataManager {
    
    // Add new cart item
    func addCartItem(productId: String, quantity: Int, price: String, attribute: String) {
        let item = CartItemEntity(context: context)
        item.productId = Int32(productId) ?? 0
        item.quantity = Int16(quantity)
        item.price = price
        item.attributes_choosen = attribute
        saveContext()
    }
    
    // Update quantity for existing item
    func updateCartItemQuantity(productId: String, quantity: Int) {
        // Change "SoraStoreModel" to "CartItemEntity" here
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)
        
        do {
            if let item = try context.fetch(request).first {
                item.quantity = Int16(quantity)
                saveContext()
                debugPrint("✅ Quantity updated for \(productId)")
            } else {
                debugPrint("⚠️ Item not found for \(productId)")
            }
        } catch {
            debugPrint("❌ Update failed: \(error)")
        }
    }
    
    func addOrUpdateCartItem(productId: String, quantity: Int,price :String , attribute:String?) {
        // Change "SoraStoreModel" to "CartItemEntity" here
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)
        
        do {
            let items = try context.fetch(request)
            if let item = items.first {
                item.quantity = Int16(quantity)
                item.price = price
                if attribute != nil {
                    item.attributes_choosen = attribute
                }
            } else {
                let newItem = CartItemEntity(context: context)
                newItem.productId = Int32(productId) ?? 0
                newItem.quantity = Int16(quantity)
                newItem.price = price
                if attribute != nil {
                    newItem.attributes_choosen = attribute
                }
            }
            saveContext()
        } catch {
            debugPrint("❌ Add/Update failed: \(error)")
        }
    }
    
    func getCartItemQuantity(productId: String) -> Int? {
        // ⚠️ CORRECT ALTERNATIVE: Explicitly specify the Entity Name
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity") // <- Make sure "CartItemEntity" is the exact name of your Entity in the model
        request.predicate = NSPredicate(format: "productId == %@", productId)
        
        do {
            let results = try context.fetch(request)
            return results.first.map { Int($0.quantity) }
            
        } catch {
            debugPrint("❌ Fetch failed: \(error)")
            return nil
        }
    }
    func isProductAvailableLocally(productId: String) -> Bool {
        let request = NSFetchRequest<NSNumber>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)
        request.resultType = .countResultType
        
        do {
            let count = try context.count(for: request)
            return count > 0
        } catch {
            debugPrint("❌ Count check failed: \(error)")
            return false
        }
    }
    
    func getTotalCartQuantity() -> Int {
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        
        do {
            let results = try context.fetch(request)
            let totalQuantity = results.reduce(0) { $0 + Int($1.quantity) }
            return totalQuantity
        } catch {
            debugPrint("❌ Fetch failed: \(error)")
            return 0
        }
    }
    
    func deleteCardProduct(productId: String) -> Bool {
        // Change "SoraStoreModel" to "CartItemEntity" here
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)
        
        do {
            let results = try context.fetch(request)
            
            if let itemToDelete = results.first {
                context.delete(itemToDelete)
                saveContext()
                debugPrint("✅ Product deleted: \(productId)")
                return true
            } else {
                debugPrint("⚠️ Product not found: \(productId)")
                return false
            }
        } catch {
            debugPrint("❌ Delete failed: \(error)")
            return false
        }
    }
    
    func getAllCartItemsAsJSON() -> String? {
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        
        do {
            let entities = try context.fetch(request)
            
            let cartItems: [CartItems] = entities.map { entity in
                CartItems(
                    productId: Int(entity.productId),
                    quantity: Int(entity.quantity),
                    price: entity.price ?? "0.0",
                    attributes_choosen: entity.attributes_choosen ?? ""
                )
            }
            
            let jsonData = try JSONEncoder().encode(cartItems)
            return String(data: jsonData, encoding: .utf8)
        } catch {
            debugPrint("❌ Fetch or encode failed: \(error)")
            return nil
        }
    }
    
    
    
    func clearCart() {
        // Change "SoraStoreModel" to "CartItemEntity" here
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "CartItemEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        do {
            try context.execute(deleteRequest)
            // It's crucial to reset the context after a batch delete
            try context.save() // Save changes from any other objects *before* reset
            context.reset() // This discards all unsaved changes and reloads objects
            
            // Or better, merge the changes from the batch delete if you want to keep existing objects in memory consistent
            // container.viewContext.performAndWait {
            //    let changes = [NSDeletedObjectsKey: deleteRequest.result as! Set<NSManagedObjectID>]
            //    NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [context])
            // }
            
            print("🗑️ Cart cleared")
        } catch {
            print("❌ Failed to clear cart: \(error)")
        }
    }
    
    
}

struct CartItems: Codable {
    let productId: Int
    let quantity: Int
    let price: String
    let attributes_choosen: String
}



//// ✅ Check if item exists
//if let quantity = CoreDataManager.shared.getCartItemQuantity(productId: "1") {
//    print("Already in cart: quantity = \(quantity)")
//    CoreDataManager.shared.updateCartItemQuantity(productId: "1", quantity: quantity + 1)
//} else {
//    print("First time adding")
//    CoreDataManager.shared.addCartItem(productId: "1", quantity: 1)
//}
//
//// ✅ Get all items for API
//let cartItems = CoreDataManager.shared.getAllCartItems()
//
//// ✅ Clear cart
//CoreDataManager.shared.clearCart()
