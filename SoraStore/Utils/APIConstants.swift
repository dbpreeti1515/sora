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
        //Auth
        static let login = "/auth/login"
        static let signup = "/auth/signup"
        static let logout = "/auth/logout"
        
        //Profile
        static let profile = "/profile"
        
        
        //Categories
        static let categories = "/categories"
        static let subCategory = "/subcategories/"
        static let categoryAccordingProduct = "/products?subcategoryId="
        static let addToCart = "/cart/add/"
        static let getToCart = "/cart/"
        static let updateCard = "/cart/update/"
        
        //Home
        static let banner = "/home/banners"
        static let homeCategoriesProducts = "/home/home-categories"
        static let brands = "/home/brands"

        
        static let updateAddress = "/user/address/update"
        static let deleteAddress = "/user/address/delete"
        
        
        //favourate
        static let favoriteProducts = "/wishlists"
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
        static let kProductId = "productId"
        static let kquantity = "quantity"
    }
}

struct APIErrorResponse: Decodable, Error, LocalizedError {
    let message: String
    let status: Bool?

    var errorDescription: String? {
        return message
    }
}


