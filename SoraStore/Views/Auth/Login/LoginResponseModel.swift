//
//  LoginResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 10/06/25.
//

import Foundation
import ObjectMapper
// MARK: - LoginResponse



struct LoginResponseModel : Mappable {
    var status : Bool?
    var message : String?
    var data : UserDataModel?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        status <- map["status"]
        message <- map["message"]
        data <- map["data"]
    }

}


// MARK: - UserData

struct UserDataModel : Mappable {
    var userId : Int?
    var name : String?
    var role : Int?
    var token : String?
    var email : String?

    init?(map: Map) {

    }

    mutating func mapping(map: Map) {

        userId <- map["userId"]
        name <- map["name"]
        role <- map["role"]
        token <- map["token"]
        email <- map["email"]
    }

}

//{
//    "status": true,
//    "message": "Signup successful",
//    "data": {
//        "userId": 342,
//        "name": "Dbanmol",
//        "role": 1,
//        "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MzQyLCJyb2xlIjoxLCJlbWFpbCI6InB0eTNAZ21haWwuY29tIiwiaWF0IjoxNzQ5NzAzMzc1LCJleHAiOjE3NTIyOTUzNzV9.M6-g_pK0sKnw0U5w2Hz_BRg0dKz0B8iRCeWNhUm2xJg",
//        "email": "pty3@gmail.com"
//    }
//}
