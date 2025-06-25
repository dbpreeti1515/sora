//
//  CartResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//


import Foundation

// MARK: - Top-level Cart API Response
struct CartResponseModel: Decodable {
    let status: Bool?
    let message: String?
    var data: CartDataModel? // This will hold the main cart details
    // Custom coding keys
        private enum CodingKeys: String, CodingKey {
            case status, message, data
        }

//        // Custom decoding to handle data as either CartData or empty array
//        init(from decoder: Decoder) throws {
//            let container = try decoder.container(keyedBy: CodingKeys.self)
//            status = try container.decodeIfPresent(Bool.self, forKey: .status)
//            message = try container.decodeIfPresent(String.self, forKey: .message)
//
//            // Try decoding data as CartData or set to nil if empty array
//            if container.contains(.data) {
//                do {
//                    let dataContainer = try container.nestedUnkeyedContainer(forKey: .data)
//                    if dataContainer.isAtEnd { // Empty array
//                        data = nil
//                    } else {
//                        throw DecodingError.dataCorruptedError(
//                            forKey: .data,
//                            in: container,
//                            debugDescription: "Non-empty array not supported for data"
//                        )
//                    }
//                } catch {
//                    // Try decoding as CartData
//                    data = try container.decodeIfPresent(CartDataModel.self, forKey: .data)
//                }
//            } else {
//                data = nil
//            }
//        }

        // Custom encoding to match JSON structure
    // Custom encoding to match JSON structure
//        func encode(to encoder: Encoder) throws {
//            var container = encoder.container(keyedBy: CodingKeys.self)
//            try container.encodeIfPresent(status, forKey: .status)
//            try container.encodeIfPresent(message, forKey: .message)
//            
//            if data == nil {
//                // Encode empty array for nil data
//                var arrayContainer = container.nestedUnkeyedContainer(forKey: .data)
//                // No elements to encode for empty array
//            } else {
//                // Encode CartData if present
//                try container.encodeIfPresent(data, forKey: .data)
//            }
      //  }
    
}

// MARK: - Cart Data Container
struct CartDataModel: Decodable {
    let cartId: String? // Mapped from "cartId"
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
    var attributesChoosen: String?
    

    enum CodingKeys: String, CodingKey {
        case id = "productId" // Map "productId" from JSON to "id" for Identifiable
        case name
        case price
        case discountedPrice = "discounted_price" // Map snake_case to camelCase
        case images
        case quantity
        case backgroundImage = "background_image"
        case discountPercentage = "discount_percentage"
        case attributesChoosen = "attributes_choosen"
    }
}

// MARK: - Cart Calculations Summary
struct CartCalculationsModel: Decodable {
    let subTotal: String // Mapped from "subTotal"
    var tempsubTotal: Double?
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
        case tempsubTotal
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
