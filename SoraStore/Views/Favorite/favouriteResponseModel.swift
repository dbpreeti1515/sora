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
    var pagination : PaginationModel?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
        pagination <- map["pagination"]
    }

}


