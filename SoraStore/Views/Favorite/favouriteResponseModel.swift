//
//  favouriteResponseModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 17/06/25.
//
import Foundation

struct FavoriteProductsResponseModel: Decodable {
    let status: Bool
    let message: String
    let data: [ProductModel]? // The array of favorite products
    let pagination: Pagination? // The pagination object
}

struct Pagination: Codable {
    let page: Int
    let limit: Int
    let totalItems: Int // Using CodingKeys for `totalItems`
    let totalPages: Int // Using CodingKeys for `totalPages`

    // Define CodingKeys for snake_case to camelCase mapping.
    enum CodingKeys: String, CodingKey {
        case page, limit
        case totalItems = "totalItems"
        case totalPages = "totalPages"
    }
}
