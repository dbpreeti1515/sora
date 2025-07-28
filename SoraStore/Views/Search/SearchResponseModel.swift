//
//  SearchResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//

import Foundation
import ObjectMapper

struct SearchResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [SearchModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}
struct SearchModel : Mappable, Identifiable {
    var id : Int?
    var name : String?
    var description : String?
    var price : String?
    var discounted_price : String?
    var discount_percentage : String?
    var image : String?
    var background_image : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        name <- map["name"]
        description <- map["description"]
        price <- map["price"]
        discounted_price <- map["discounted_price"]
        discount_percentage <- map["discount_percentage"]
        image <- map["image"]
        background_image <- map["background_image"]
    }

}



