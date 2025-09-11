//
//  PageContentResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation
import ObjectMapper


struct PageContentResponse : Mappable {
    var status : Bool?
    var message : String?
    var data : PageContentData?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}
struct PageContentData : Mappable {

    var title : String?
    var content : String?


    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        title <- map["title"]
        content <- map["content"]

    }

}


