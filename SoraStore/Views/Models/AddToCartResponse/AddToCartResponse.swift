//
//  AddToCartResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//
import Foundation
import ObjectMapper


struct AddToCartResponse : Mappable {
    var status : Bool?
    var message : String?
   

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
 
    }

}
