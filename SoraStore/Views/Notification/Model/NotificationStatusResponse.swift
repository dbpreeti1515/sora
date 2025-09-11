//
//  NotificationStatusResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation
import ObjectMapper


struct NotificationStatusResponse : Mappable {
    var status : Bool?
    var message : String?
    var data : NotificationStatusData?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

struct NotificationStatusData : Mappable {
    var notificationStatus : Bool?


    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        notificationStatus <- map["notificationStatus"]
   
    }

}
