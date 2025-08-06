//
//  ProductDetailResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import ObjectMapper
import Foundation

struct ProductDetailResponse : Mappable {
    var status : Bool?
    var message : String?
    var data : ProductDetail?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

struct ProductDetail : Mappable {
    var id : Int?
    var name : String?
    var description : String?
    var features : [String]?
    var images : [String]?
    var available_colors : [ColorOption]?
    var background_image : String?
    var price : String?
    var discounted_price : String?
    var discount_percentage : String?
    var brandname : String?
    var material : String?
    var shape : String?
    var usage : String?
    var available_stock : Int?
    var cartCount : Int?
    var isfavourite : Bool?
    var added_to_cart : String?

    
    var attributes : [ProductAttribute]?
    var similarProducts : [ProductModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {
        available_stock <- map["available_stock"]
        isfavourite <- map["isfavourite"]
        cartCount <- map["cartCount"]
        added_to_cart <- map["added_to_cart"]
        
        id <- map["id"]
        name <- map["name"]
        description <- map["description"]
        features <- map["features"]
        images <- map["images"]
        available_colors <- map["available_colors"]
        background_image <- map["background_image"]
        price <- map["price"]
        discounted_price <- map["discounted_price"]
        discount_percentage <- map["discount_percentage"]
        brandname <- map["brandname"]
        material <- map["material"]
        shape <- map["shape"]
        usage <- map["usage"]
        attributes <- map["attributes"]
        similarProducts <- map["similarProducts"]
    }

}


struct ColorOption : Mappable, Identifiable {
    let id = UUID()
    
    var color : String?
    var image_url : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        color <- map["color"]
        image_url <- map["image_url"]
    }

}

struct ProductAttribute : Mappable, Identifiable {
    let id = UUID()
    var name : String?
    var selectedValues : [String]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        name <- map["name"]
        selectedValues <- map["selectedValues"]
    }

}
