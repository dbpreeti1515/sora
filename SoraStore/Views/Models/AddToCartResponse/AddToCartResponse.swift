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
    var data:CheckoutModel?
    var cartCount:Int?
    

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
        cartCount <- map["cartCount"]
 
    }

}

struct CheckoutModel : Mappable {
    var orderId : String?
    var orderStatus : String?
    var addressId:Int?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        orderId <- map["orderId"]
        orderStatus <- map["orderStatus"]
        addressId <- map["addressId"]
 
    }

}
