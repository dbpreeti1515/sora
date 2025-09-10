//
//  CartResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//


import Foundation
import ObjectMapper


// MARK: - Top-level Cart API Response
struct CartResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : CartDataModel?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}


// MARK: - Cart Data Container

struct CartDataModel : Mappable {
    var cartId : String?
    var products : [CartProductModel]?
    var calculations : CartCalculationsModel?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        cartId <- map["cartId"]
        products <- map["products"]
        calculations <- map["calculations"]
    }

}



// MARK: - Individual Product in Cart

struct CartProductModel : Mappable, Identifiable {
    let uuid = UUID()
    var id: Int?
    var name : String?
    var price : String?
    var discounted_price : String?
    var discount_percentage : String?
    var images : String?
    var background_image : String?
    var quantity : String?
    var available_stock : String?
    var attributes_choosen : [AttributesChoosenModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["productId"]
        available_stock <- map["available_stock"]
        name <- map["name"]
        price <- map["price"]
        discounted_price <- map["discounted_price"]
        discount_percentage <- map["discount_percentage"]
        images <- map["images"]
        background_image <- map["background_image"]
        quantity <- map["quantity"]
        attributes_choosen <- map["attributes_choosen"]
    }

}

struct AttributesChoosenModel : Mappable, Hashable, Identifiable {
    let id = UUID()
    var name : String?
    var value : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {
        name <- map["name"]
        value <- map["value"]
    }

}



// MARK: - Cart Calculations Summary
struct CartCalculationsModel : Mappable {
    var subTotal : String?
    var tempsubTotal : Double?
    var totalItems : String?
    var discount : String?
    var deliveryCharges : String?
    var totalAmount : String?
    var couponCode : String?
    var couponDiscountPercent : String?
    var discountMessage : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        subTotal <- map["subTotal"]
        tempsubTotal <- map["tempsubTotal"]
        totalItems <- map["totalItems"]
        discount <- map["discount"]
        deliveryCharges <- map["deliveryCharges"]
        totalAmount <- map["totalAmount"]
        couponCode <- map["couponCode"]
        couponDiscountPercent <- map["couponDiscountPercent"]
        discountMessage <- map["discountMessage"]
    }

}
