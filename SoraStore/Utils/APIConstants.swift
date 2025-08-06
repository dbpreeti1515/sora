//
//  ApiConstent.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//

import Foundation

struct WhatsAppNumber {
    static let phoneNumber = "+96598981788"
    static let whatsMessage = "Hello, I want to inquire about your product."
}


struct APIConstants {
    

    static let baseURL = "https://king-prawn-app-3kxio.ondigitalocean.app/api/"
    static let shareUrl = "https://king-prawn-app-3kxio.ondigitalocean.app"

    struct Endpoints {
        //Auth
        static let login = "auth/login"
        static let socialLogin = "auth/social-login"
        static let signup = "auth/signup"
        static let logout = "auth/logout"
        static let forgetPassword = "auth/forgot-password"
        static let forgotVerifyOtp = "auth/forgot-verify-otp"
        static let resetPassword = "auth/reset-password"
        
        //Profile
        static let profile = "profile"
        static let updateProfile = "profile/edit-profile"
        static let deleteAccount = "profile/delete-account"
        static let updateLanguage = "profile/toggle-language"
        
        
        //Categories
        static let categories = "categories"
        static let subCategory = "subcategories/"
        
        //Product
        static let categoryAccordingProduct = "products?"
        static let productDetails =      "products/"
        
        //Cart
        static let getToCart = "cart/"
        static let addToCart = "cart/add/"
        static let updateCard = "cart/update/"
        static let applyCoupon = "cart/coupon-code/"
        static let removeProduct = "cart/remove-product/"
        static let guestCart =      "cart/guest/get-cart"
        static let checkout     =      "cart/checkout/"
        static let guestCheckout     =      "cart/guest-checkout"
        static let getcount     =            "cart/count"
      
        
        //Home
        static let banner = "home/banners"
        static let homeCategoriesProducts = "home/homescreen-categories?"
        static let brands = "home/brands"
        static let search = "home/search?q="
        static let categoriesHomeList = "home/home-categories/products?categoryId="
        
        //favourate
        static let favoriteProducts = "wishlists"
        
        //Notification
        static let notificationsOff = "notifications/toggle"
        static let notificationsList = "notifications"
        static let notificationStatus = "notifications/status"
        
        // Address List
        static let addressList = "address"
        static let addAddress = "address"
        static let updateAddress = "address/"
        static let cities = "address/cities"
        
        // My order List
        static let myOrders = "orders/my-orders"
        static let orderDetail = "orders/order-details/"
        
        // CMS Page
        static let privacyPolicy = "pages/1"
        static let termsAndConditions = "pages/2"
        static let aboutUs = "pages/3"
        static let faq = "pages/faqs"
        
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
        static let kSocialId = "social_id"
        static let kSocialType = "social_type"
        static let kFirstName = "first_name"
        static let kLastName = "last_name"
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
        static let kcouponCode = "couponCode"
        static let kPaymentStatus = "paymentStatus"
        static let kTransactionId = "transactionId"
        static let kAmount = "amount"
        static let kaddressId = "addressId"
        static let kCartGuestItems = "cartItems"
        static let kEnabled = "enabled"
        static let kPreferredLanguage = "preferred_language"
        static let kAttributesChoosen = "attributes_choosen"
        static let kCity = "city"
        static let kArea = "area"
        static let kBlock = "block"
        static let kStreet = "street"
        static let kHouseNo = "houseNo"
        static let kAdditionalDetails = "additionalDetails"
        static let kproducts = "products"
        
    }
}

struct APIErrorResponse: Decodable, Error, LocalizedError {
    let message: String
    let status: Bool?

    var errorDescription: String? {
        return message
    }
}


