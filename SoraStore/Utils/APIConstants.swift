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
        static let forgetPassword = "/auth/forgot-password"
        static let forgotVerifyOtp = "/auth/forgot-verify-otp"
        static let resetPassword = "/auth/reset-password"
        
        //Profile
        static let profile = "/profile"
        static let updateProfile = "/profile/edit-profile"
        static let deleteAccount = "/profile/delete-account"
        
        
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
        static let kPhoneNumber = "phoneNumber"
        static let kCountryCode = "countryCode"
        static let kProfilePicture = "profilePicture"
        static let kPrivacyPolicyAccepted = "privacyPolicyAccepted"
        static let kDeviceToken = "deviceToken"
        static let kCartItems = "cartItems"
        static let kProductId = "productId"
        static let kquantity = "quantity"
        static let kotp = "otp"
        static let knewPassword = "newPassword"
    }
}

struct APIErrorResponse: Decodable, Error, LocalizedError {
    let message: String
    let status: Bool?

    var errorDescription: String? {
        return message
    }
}


