//
//  CartCategoryResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation
import ObjectMapper

// Top-level response model
struct ImageAllResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [String]?
 

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
     
    }

}


struct CategoryResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [CategoryModel]?
    var meta : MetaModel?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
        meta <- map["pagination"]
    }

}

struct MetaModel : Mappable {
    var currentPage : Int?
    var perPage : Int?
    var totalItems : Int?
    var totalPages : Int?
    var limit : Int?

    

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {
        currentPage <- map["currentPage"]
        perPage <- map["perPage"]
        limit <- map["limit"]
        totalItems <- map["totalProducts"]
        totalPages <- map["totalPages"]
    }

}

// Individual category item
struct CategoryModel : Mappable, Hashable, Identifiable {
    var id : Int?
    var icon : String?
    var name : String?
    var background_image : String?
    var color_code : String?
    var color_code_dark:String?
    var image_background_color:String?
    

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        icon <- map["icon"]
        name <- map["name"]
        background_image <- map["background_image"]
        color_code <- map["color_code"]
        color_code_dark <- map["color_code_dark"]
        image_background_color <- map["image_background_color"]
    }

}



