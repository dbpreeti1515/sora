//
//  CategoryResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 11/07/25.
//
import Foundation
import ObjectMapper

struct CategoryHomeResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [CategoryListModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}



struct CategoryListModel : Mappable, Identifiable {
    var id : Int?
    var type : String?
    var name : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        type <- map["type"]
        name <- map["name"]
    }

}
