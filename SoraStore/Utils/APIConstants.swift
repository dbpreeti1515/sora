//
//  ApiConstent.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//

import Foundation


struct APIConstants {
    

    static let baseURL = "https://king-prawn-app-3kxio.ondigitalocean.app/api"

    struct Endpoints {
        static let login = "/auth/login"
        static let signup = "/auth/signup"
        static let fetchUser = "/user/profile"
        static let addressList = "/user/addresses"
        static let addAddress = "/user/address/add"
        static let updateAddress = "/user/address/update"
        static let deleteAddress = "/user/address/delete"
        static let banner = "/home/banners"
    }

    struct Headers {
        static let contentType = "Content-Type"
        static let applicationJson = "application/json"
        static let authorization = "Authorization"
    }

    struct QueryParams {
        static let page = "page"
        static let limit = "limit"
        // Add more as needed
    }

    struct PathKeys {
        static let userId = "user_id"
        static let addressId = "address_id"
    }
    
    struct bodyParams {
        static let kEmail = "email"
        static let kPassword = "password"
        static let kName = "name"
        static let kNumber = "number"
        static let kPrivacyPolicyAccepted = "privacyPolicyAccepted"
        static let kDeviceToken = "deviceToken"
        static let kCartItems = "cartItems"
    }
}

struct APIErrorResponse: Decodable, Error, LocalizedError {
    let message: String
    let code: String?

    var errorDescription: String? {
        return message
    }
}


