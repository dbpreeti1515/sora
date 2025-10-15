//
//  ProductAPIResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import Foundation
import ObjectMapper

// MARK: - Top-level API Response for Products
struct ProductAPIResponseModel: Mappable {
    var status: Bool?
    var message: String?
    var data: [ProductModel]?
    var meta: PaginationModel?
   
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {
        
        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
        meta <- map["meta"]
    }
}

struct PaginationModel : Mappable {
    var currentPage : Int?
    var perPage : Int?
    var totalProducts : Int?
    var totalPages : Int?

    

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {
        currentPage <- map["currentPage"]
        perPage <- map["perPage"]
        totalProducts <- map["totalItems"]
        totalPages <- map["totalPages"]
    }

}



// MARK: - Product Data Model
struct ProductModel: Mappable ,  Identifiable {
    let uuid = UUID()
    var id : Int?
    var name : String?
    var price : String?
    var discounted_price : String?
    var discount_percentage : String?
    var image : String?
    var background_image : String?
    var isfavourite : Bool?
    var quantity :Int?
    var stock_quantity :Int?
    var variants:[AttributesChoosenModel]?
    

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        name <- map["name"]
        price <- map["price"]
        discounted_price <- map["discounted_price"]
        discount_percentage <- map["discount_percentage"]
        image <- map["image"]
        background_image <- map["background_image"]
        isfavourite <- map["isfavourite"]
        if map.JSON["cartCount"] != nil {
            quantity <- map["cartCount"]
        } else {
            quantity <- map["quantity"]
        }
        stock_quantity <- map["stock_quantity"]
        variants <- map["variants"]
    }
}





