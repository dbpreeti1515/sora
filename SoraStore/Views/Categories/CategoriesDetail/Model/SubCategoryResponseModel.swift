//
//  Subcategory.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

// MARK: - Top-level Response

import ObjectMapper

struct SubCategoryResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [SubCategoryModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}


// MARK: - Subcategory Data Model
struct SubCategoryModel : Mappable {
    var id : Int?
    var category_id : Int?
    var name : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        category_id <- map["category_id"]
        name <- map["name"]
    }

}


