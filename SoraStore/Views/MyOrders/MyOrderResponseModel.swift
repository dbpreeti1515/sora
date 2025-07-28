

import Foundation
import ObjectMapper

struct MyOrderResponseModel : Mappable {
	var status : Bool?
	var message : String?
	var data : [MyOrderModels]?
    

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

struct MyOrderModels : Mappable {
    var orderNumber : String?
    var items : Int?
    var amount : String?
    var status : String?
    var images : String?
    var background_image : String?
    var orderId :Int?
    
    
    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        orderNumber <- map["orderNumber"]
        items <- map["items"]
        amount <- map["amount"]
        status <- map["status"]
        images <- map["images"]
        background_image <- map["background_image"]
        orderId <- map["orderId"]
    }

}

