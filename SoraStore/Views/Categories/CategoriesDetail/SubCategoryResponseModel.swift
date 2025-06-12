//
//  Subcategory.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//


struct SubCategoryResponseModel: Codable {
    var status: Bool
    var message: String
    var data: [SubCategoryModel]?
}
struct SubCategoryModel: Codable, Identifiable {
    var id: Int
    var categoryId: Int
    var name: String
}
