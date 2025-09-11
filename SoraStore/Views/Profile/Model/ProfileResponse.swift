
//
//  Untitled.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 16/06/25.
//

import Foundation
import ObjectMapper

// MARK: - ProfileResponse


struct ProfileResponseModel : Mappable, Hashable {
    var status : Bool?
    var message : String?
    var data : ProfileDataModel?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}

struct ProfileDataModel : Mappable, Hashable {
    var name : String?
    var profilePicture : String?
    var phoneNumber : String?
    var countryCode : String?
    var email : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        name <- map["name"]
        profilePicture <- map["profilePicture"]
        phoneNumber <- map["phoneNumber"]
        countryCode <- map["countryCode"]
        email <- map["email"]
    }

}

