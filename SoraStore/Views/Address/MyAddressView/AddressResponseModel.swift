//
//  AddressResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 18/06/25.
//


// MARK: - Main Response Model
import Foundation
import ObjectMapper

struct AddressResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [AddressModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

struct AddressModel : Mappable,Identifiable, Hashable {
    var id : Int?
    var name : String?
    var country_code : String?
    var phone_number : String?
    var city : String?
    var area : String?
    var block : String?
    var street : String?
    var house_no : String?
    var additional_details : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        name <- map["name"]
        country_code <- map["country_code"]
        phone_number <- map["phone_number"]
        city <- map["city"]
        area <- map["area"]
        block <- map["block"]
        street <- map["street"]
        house_no <- map["house_no"]
        additional_details <- map["additional_details"]
    }

}
