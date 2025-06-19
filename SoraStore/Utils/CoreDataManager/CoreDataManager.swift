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
        container = NSPersistentContainer(name: "Model") // ⚠️ Replace with your .xcdatamodeld filename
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
    func addCartItem(productId: String, quantity: Int) {
        let item = CartItemEntity(context: context)
        item.productId = productId
        item.quantity = Int32(quantity)
        saveContext()
    }
    


    // Update quantity for existing item
    func updateCartItemQuantity(productId: String, quantity: Int) {
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)

        do {
            if let item = try context.fetch(request).first {
                item.quantity = Int32(quantity)
                saveContext()
                debugPrint("✅ Quantity updated for \(productId)")
            } else {
                debugPrint("⚠️ Item not found for \(productId)")
            }
        } catch {
            debugPrint("❌ Update failed: \(error)")
        }
    }

    // Add if not exists, update if exists
    func addOrUpdateCartItem(productId: String, quantity: Int) {
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)

        do {
            let items = try context.fetch(request)
            if let item = items.first {
                item.quantity = Int32(quantity)
            } else {
                let newItem = CartItemEntity(context: context)
                newItem.productId = productId
                newItem.quantity = Int32(quantity)
            }
            saveContext()
        } catch {
            debugPrint("❌ Add/Update failed: \(error)")
        }
    }

    // Check if product already added, return quantity if exists
    func getCartItemQuantity(productId: String) -> Int? {
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)

        do {
            let results = try context.fetch(request)
            return results.first.map { Int($0.quantity) }
        } catch {
            debugPrint("❌ Fetch failed: \(error)")
            return nil
        }
    }
    
    func deleteCardProduct(productId: String) -> Bool {
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")
        request.predicate = NSPredicate(format: "productId == %@", productId)
        
        do {
            let results = try context.fetch(request)
            
            if let itemToDelete = results.first {
                context.delete(itemToDelete) // Delete the fetched item
                saveContext() // Save the context to persist the deletion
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

    // Get all cart items as array of CartItem structs (for API)
    func getAllCartItems() -> [CartItem] {
        let request = NSFetchRequest<CartItemEntity>(entityName: "CartItemEntity")

        do {
            let entities = try context.fetch(request)
            return entities.map {
                CartItem(productId: $0.productId, quantity: Int($0.quantity))
            }
        } catch {
            debugPrint("❌ Fetch all failed: \(error)")
            return []
        }
    }

    // Clear the cart completely
    func clearCart() {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "CartItemEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        do {
            try context.execute(deleteRequest)
            saveContext()
            print("🗑️ Cart cleared")
        } catch {
            print("❌ Failed to clear cart: \(error)")
        }
    }
}



class CartItemEntity: NSManagedObject {
    @NSManaged var productId: String
    @NSManaged var quantity: Int32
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
