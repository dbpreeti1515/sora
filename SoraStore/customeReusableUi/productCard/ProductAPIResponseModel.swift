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
struct ProductModel: Identifiable,  Codable {
    let id : Int?
    let name : String?
    let images : String?
    let background_image : String?
    let price : String?
    let discounted_price : String?
    let discount_percentage : String?
    let quantity : Int?

    enum CodingKeys: String, CodingKey {

        case id = "id"
        case name = "name"
        case images = "images"
        case background_image = "background_image"
        case price = "price"
        case discounted_price = "discounted_price"
        case discount_percentage = "discount_percentage"
        case quantity = "quantity"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(Int.self, forKey: .id)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        images = try values.decodeIfPresent(String.self, forKey: .images)
        background_image = try values.decodeIfPresent(String.self, forKey: .background_image)
        price = try values.decodeIfPresent(String.self, forKey: .price)
        discounted_price = try values.decodeIfPresent(String.self, forKey: .discounted_price)
        discount_percentage = try values.decodeIfPresent(String.self, forKey: .discount_percentage)
        quantity = try values.decodeIfPresent(Int.self, forKey: .quantity)
    }
}





