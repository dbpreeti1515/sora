//
//  createAccountModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation
import ObjectMapper

struct CreateAccountModel : Mappable {
    var status : Bool?
    var message : String?
    var data : SignupUserData?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}
struct SignupUserData : Mappable {
    var userId : Int?
    var name : String?
    var email : String?
    var token : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        userId <- map["userId"]
        name <- map["name"]
        email <- map["email"]
        token <- map["token"]
    }

}
