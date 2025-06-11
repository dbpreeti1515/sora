//
//  homeResponseModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//

import Foundation

// Root model
struct BannerResponse: Codable {
    let status: Bool
    let message: String
    let data: [Banner1]
    let source: String
}

// Banner model
struct Banner1: Codable {
    let id: Int
    let title: String
    let subtitle: String
    let image: String
    let subcategoriesId: Int
    let type: String
    let status: String
    
    // Coding keys to match JSON keys
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case subtitle
        case image
        case subcategoriesId = "subcategories_id"
        case type
        case status
    }
}
