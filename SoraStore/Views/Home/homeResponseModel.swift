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







// MARK: - HomeCategoryModel
struct HomeCategoryModel: Identifiable, Decodable {
    let id: Int
    let type: String
    let products: [ProductModel]

    enum CodingKeys: String, CodingKey {
        case id = "Homecategoryid"
        case type
        case products
    }
}

// MARK: - HomeCategoriesResponse
struct HomeCategoriesResponse: Decodable {
    let status: Bool
    let message: String
    let data: [HomeCategoryModel]
}



//BrandModel


import Foundation

// MARK: - Brands Response
struct BrandsResponse: Decodable {
    let status: Bool
    let message: String
    let data: [Brand1]
}

// MARK: - Brand Model
struct Brand1: Identifiable, Decodable {
    let id: Int
    let name: String
    let logo: String

    enum CodingKeys: String, CodingKey {
        case id = "brandId"
        case name
        case logo
    }
}

