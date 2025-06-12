//
//  CartCategoryResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation

// Top-level response model
// Top-level response model
struct CategoryResponseModel: Codable {
    let status: Bool
    let message: String
    let data: [CartCategory]?
}

// Individual category item
struct CartCategory: Codable, Identifiable {
    let id: Int
    let icon: String
    let name: String
    let backgroundImage: String

    enum CodingKeys: String, CodingKey {
        case id
        case icon
        case name
        case backgroundImage = "background_image"
    }
}

