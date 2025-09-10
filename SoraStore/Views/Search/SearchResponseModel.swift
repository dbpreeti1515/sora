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
    var data : [ProductModel]?
    var meta:PaginationModel?
    

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
        meta <- map["meta"]
    }

}



