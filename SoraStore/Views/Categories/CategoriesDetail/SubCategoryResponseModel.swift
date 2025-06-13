//
//  Subcategory.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

// MARK: - Top-level Response
struct SubCategoryResponseModel: Decodable {
    let status: Bool
    let message: String
    let data: [SubCategoryModel]?
}

// MARK: - Subcategory Data Model
struct SubCategoryModel: Identifiable, Decodable {
    let id: Int
    let categoryID: Int // Mapped from "category_id"
    let name: String

    enum CodingKeys: String, CodingKey {
        case id
        case categoryID = "category_id" // Custom mapping for snake_case to camelCase
        case name
    }
}
