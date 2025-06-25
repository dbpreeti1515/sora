//
//  SearchResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//

import Foundation

// Response model

struct SearchResponseModel: Decodable {
    let status: Bool
    let message: String
    let data: [SearchModel]
}

// Product model
struct SearchModel: Identifiable ,Decodable {
       let id: Int
       let name: String
       let price: String // Keeping as String as per JSON, convert to Double when needed
       let discountedPrice: String? // Keeping as String as per JSON, convert to Double when needed
       let discountPercentage: String?
       let image: String
       let backgroundImage: String // Can be an empty string in JSON, so it's a String

       // Custom CodingKeys to map JSON keys (snake_case) to Swift property names (camelCase).
       enum CodingKeys: String, CodingKey {
           case id
           case name
           case price
           case discountedPrice = "discounted_price"
           case discountPercentage = "discount_percentage"
           case image
           case backgroundImage = "background_image"
       }

       // Optional: Helper to convert price strings to Double
       var priceDouble: Double? {
           Double(price)
       }

       var discountedPriceDouble: Double? {
           Double(discountedPrice ?? "0.0")
       }

       // Optional: Helper to convert discount percentage string to Int
       var discountPercentageInt: Int? {
           Int(discountPercentage?.replacingOccurrences(of: "%", with: "") ?? "0")
       }
    
  
}
