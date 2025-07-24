//
//  NotificationModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 19/06/25.
//

import Foundation
import ObjectMapper

struct NotificationResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : [NotificationModel]?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

struct NotificationModel : Mappable {
    var id : Int?
    var title : String?
    var message : String?
    var image : String?
    var timeAgo : String?
    var order_id : Int?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        id <- map["id"]
        title <- map["title"]
        message <- map["message"]
        image <- map["image"]
        timeAgo <- map["timeAgo"]
        order_id <- map["order_id"]
    }

}
