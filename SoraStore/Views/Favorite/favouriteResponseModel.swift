//
//  favouriteResponseModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 17/06/25.
//
import Foundation
import ObjectMapper

struct FavoriteProductsResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [ProductModel]?
    var pagination : Pagination?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
        pagination <- map["pagination"]
    }

}


struct Pagination : Mappable {
    var page : Int?
    var limit : Int?
    var totalItems : Int?
    var totalPages : Int?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        page <- map["page"]
        limit <- map["limit"]
        totalItems <- map["totalItems"]
        totalPages <- map["totalPages"]
    }

}
