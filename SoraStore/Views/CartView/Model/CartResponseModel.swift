//
//  CartResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//


import Foundation

// MARK: - Top-level Cart API Response
struct CartResponseModel: Decodable {
    let status: Bool
    let message: String
    var data: CartDataModel? // This will hold the main cart details
}

// MARK: - Cart Data Container
struct CartDataModel: Decodable {
    let cartId: String // Mapped from "cartId"
    var products: [CartProductModel]? // Array of products in the cart
    var calculations: CartCalculationsModel? // Summary of calculations

    // No CodingKeys needed if JSON keys directly match property names,
    // or if `convertFromSnakeCase` strategy is used on `JSONDecoder`.
    // Assuming a direct match for `cartId`, otherwise specify:
     enum CodingKeys: String, CodingKey {
         case cartId
         case products
         case calculations
     }
}

// MARK: - Individual Product in Cart
struct CartProductModel: Identifiable, Decodable {
    let id: Int // Conforming to Identifiable, mapping productId to id
    let name: String
    let price: String
    let discountedPrice: String // Mapped from "discounted_price"
    let images: String // Assuming 'images' is a single URL string
    var quantity: String
    var backgroundImage: String
    let discountPercentage:String?
    

    enum CodingKeys: String, CodingKey {
        case id = "productId" // Map "productId" from JSON to "id" for Identifiable
        case name
        case price
        case discountedPrice = "discounted_price" // Map snake_case to camelCase
        case images
        case quantity
        case backgroundImage = "background_image"
        case discountPercentage = "discount_percentage"
    }
}

// MARK: - Cart Calculations Summary
struct CartCalculationsModel: Decodable {
    let subTotal: String // Mapped from "subTotal"
    let totalItems: String // Mapped from "totalItems"
    let discount: String
    let deliveryCharges: String // Mapped from "deliveryCharges"
    let totalAmount: String // Mapped from "totalAmount"
    let couponCode: String? // Optional as it might not always be present
    let discountMessage: String? // Optional as it might not always be present
    let couponDiscountPercent :String?
   // let averageProductDiscount:String?

    enum CodingKeys: String, CodingKey {
        case subTotal
        case totalItems
        case discount
        case deliveryCharges
        case totalAmount
        case couponCode
        case discountMessage
        case couponDiscountPercent
      //  case averageProductDiscount
    }
}
