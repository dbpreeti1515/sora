//
//  GlobalResponseMode.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/08/25.
//
import Foundation
import ObjectMapper

struct GlobalResponseMode : Mappable {
    var status : Bool?
    var message : String?
    var data : Int?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

