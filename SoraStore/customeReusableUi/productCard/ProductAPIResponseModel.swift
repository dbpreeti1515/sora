//
//  ProductAPIResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import Foundation

// MARK: - Top-level API Response for Products
struct ProductAPIResponseModel: Decodable {
    let status: Bool
    let message: String
    let data: [ProductModel]?
}

// MARK: - Product Data Model
struct ProductModel: Identifiable, Decodable {
    let id: Int
    let name: String
    let price: String
    let discountedPrice: String
    let image: String
    let backgroundImage: String

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case price
        case discountedPrice = "discounted_price"
        case image
        case backgroundImage = "background_image"
    }
}





