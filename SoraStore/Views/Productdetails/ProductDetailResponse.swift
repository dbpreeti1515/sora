//
//  ProductDetailResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

struct ProductDetailResponse: Codable {
    let status: Bool
    let message: String
    let data: ProductDetail?
}

struct ProductDetail: Codable {
    let id: Int
    let name: String
    let description: String
    let features: [String]?
    let images: [String]?
    let availableColors: [ColorOption]?
    let backgroundImage: String
    let price: String
    let discountedPrice: String
    let discountPercentage: String
    let brandname: String
    let material: String
    let shape: String
    let usage: String
    let attributes: [ProductAttribute]?
    var similarProducts: [ProductModel]?

    enum CodingKeys: String, CodingKey {
        case id, name, description, features, images
        case availableColors = "available_colors"
        case backgroundImage = "background_image"
        case price, discountedPrice = "discounted_price", discountPercentage = "discount_percentage"
        case brandname, material, shape, usage, attributes
        case similarProducts = "similarProducts"
    }
}

struct ColorOption: Codable {
    let color: String
    let imageUrl: String

    enum CodingKeys: String, CodingKey {
        case color
        case imageUrl = "image_url"
    }
}

struct ProductAttribute: Codable {
    let name: String?
    let selectedValues: [String]?
}
