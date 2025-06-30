//
//  CartCategoryResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation
import ObjectMapper

// Top-level response model
struct CategoryResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [CartCategory]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

// Individual category item
struct CartCategory : Mappable, Hashable, Identifiable {
    var id : Int?
    var icon : String?
    var name : String?
    var background_image : String?
    var color_code : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        icon <- map["icon"]
        name <- map["name"]
        background_image <- map["background_image"]
        color_code <- map["color_code"]
    }

}



