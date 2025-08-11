//
//  ProductStore.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 11/08/25.
//

import Foundation

struct ProductItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var productId: String
    var productCount: Int
    var favouriteStatus: Bool
}


final class ProductStore: ObservableObject {
    static let shared = ProductStore()
    @Published var products: [ProductItem] = []
    
    // Add or update a product
    func addOrUpdateProduct(productId: String, count: Int, favourite: Bool) {
        if let index = products.firstIndex(where: { $0.productId == productId }) {
            products[index].productCount = count
            products[index].favouriteStatus = favourite
        } else {
            let newProduct = ProductItem(productId: productId, productCount: count, favouriteStatus: favourite)
            products.append(newProduct)
        }
    }
    
    // Remove product
    func removeProduct(productId: String) {
        products.removeAll { $0.productId == productId }
    }
    
    func removeProductAll() {
        products.removeAll()
    }
    
    
    // Get product count
    func getProductCount(productId: String) -> Int {
        products.first(where: { $0.productId == productId })?.productCount ?? 0
    }
    
    // Get favourite status
    func isFavourite(productId: String) -> Bool {
        products.first(where: { $0.productId == productId })?.favouriteStatus ?? false
    }
    
    func hasProduct(productId: String) -> Bool {
        return products.contains { $0.productId == productId }
    }
    
}
