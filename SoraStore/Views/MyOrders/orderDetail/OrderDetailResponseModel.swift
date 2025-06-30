//
//  OrderDetailResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation
import ObjectMapper

struct OrderDetailResponseModel: Mappable {
    var status : Bool?
    var message : String?
    var data : MyOrderDataModel?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }
}




struct MyOrderDataModel : Mappable {
    var orderDetails : OrderDetailsModel?
    var items : [ProductModel]?
    var contactDetails : ContactDetailsModel?
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        orderDetails <- map["orderDetails"]
        items <- map["items"]
        contactDetails <- map["contactDetails"]
    }

}

struct ContactDetailsModel : Mappable {
    var name : String?
    var phone_number : String?
    var country_code : String?
   // var email : String?
    var addressDetails : String?
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        name <- map["name"]
        phone_number <- map["phone_number"]
        country_code <- map["country_code"]
      //  email <- map["email"]
        addressDetails <- map["address_details"]
    }

}


struct OrderDetailsModel : Mappable {
    var order_status : String?
    var order_id : String?
    var purchase_date : String?
    var total_amount : String?
    var transaction_id : String?
    var delivery_charge : String?
    
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        order_status <- map["order_status"]
        delivery_charge <- map["delivery_charge"]
        order_id <- map["order_id"]
        purchase_date <- map["purchase_date"]
        total_amount <- map["total_amount"]
        transaction_id <- map["transaction_id"]

    }


}
