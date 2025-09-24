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

    static let mfTokenLive = "YK5jUkAB4XmMwDLRJ1eozxmznk8_M_KmpNg702PT6g2KUMO1APFayv1mAPgRX7Ckx6SaRxiFoL1qYvpV_y47taFI0Tqg9RAXCkKHQPrqkrbYJ-pnYyEiJXKpULkmQ8Rhs8QjyPes1HqyYptO2AvtXXh0yD6vZlc7UQrNMzjGxQPG_frNvWQy_eRdlK5tclQgNyTS-48HH001HBWUxeGBDv3Hf2UzchfnbIQMrBFp4p6PYxyPWGrNpg0htIkH-qFOKgBmykJV9gKSzpfZQ_ZBN_SWnmpdiAy1atxLdE3Ll-5Owu5W0V178BxcYtbFwLXLffmryeDWgrTLv1Snge6jyPcMlGW85dsW_9ERfhTyt0LbpwbZeHN9DutXzgANd-qBI4BDpg4ZLHn6Adwm6j3zHtEVwHDKyHjH8RMNZjNjOGhluvaZLRo_ZSp5k08E68i5OkcPzsodt9-wI0G7AIqh94NTS0l1jsyOvOZzBE9BgNRT0l2Ss4BW5T3BdwXjxZBTP12TcGNFMVSRgppGMsvN2lS1GJJCEMQaUW9kQY0M82hLNwQFv-J_Pbst9PfTjyuPQ1EgKEd39mWHYltDce6_zAeRODXegpApe6YQraSGXUtYKRdZd3xhRPKI3AtEHgvkMsC9oi0VSGKVi6RrYmgylgbYtwJnqqW8GVvMzOMOkcOvWvEnpx5J45-1yq2pIUnMUavqLQ_ViAtHzZNVhblkhUlUGcxRZmJyOm1sjTxBWukwCs_c"
    
    static let mfURLLive = "https://api.myfatoorah.com/"
    
    //Test
    static let mfURLTest = "https://apitest.myfatoorah.com/"
    static let mfTokenTest = "rLtt6JWvbUHDDhsZnfpAhpYk4dxYDQkbcPTyGaKp2TYqQgG7FGZ5Th_WD53Oq8Ebz6A53njUoo1w3pjU1D4vs_ZMqFiz_j0urb_BH9Oq9VZoKFoJEDAbRZepGcQanImyYrry7Kt6MnMdgfG5jn4HngWoRdKduNNyP4kzcp3mRv7x00ahkm9LAK7ZRieg7k1PDAnBIOG3EyVSJ5kK4WLMvYr7sCwHbHcu4A5WwelxYK0GMJy37bNAarSJDFQsJ2ZvJjvMDmfWwDVFEVe_5tOomfVNt6bOg9mexbGjMrnHBnKnZR1vQbBtQieDlQepzTZMuQrSuKn-t5XZM7V6fCW7oP-uXGX-sMOajeX65JOf6XVpk29DP6ro8WTAflCDANC193yof8-f5_EYY-3hXhJj7RBXmizDpneEQDSaSz5sFk0sV5qPcARJ9zGG73vuGFyenjPPmtDtXtpx35A-BVcOSBYVIWe9kndG3nclfefjKEuZ3m4jL9Gg1h2JBvmXSMYiZtp9MR5I6pvbvylU_PP5xJFSjVTIz7IQSjcVGO41npnwIxRXNRxFOdIUHn0tjQ-7LwvEcTXyPsHXcMD8WtgBh-wxR8aKX7WPSsT1O8d8reb2aR7K3rkV3K82K_0OgawImEpwSvp9MNKynEAJQS6ZHe_J_l77652xwPNxMRTMASk1ZsJL"
    
    static let medPoints = "/api/"

    struct Endpoints {
        //Auth
        static let login = "auth/login"
        static let socialLogin = "auth/social-login"
        static let guestLogin = "auth/guest-login"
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
        static let homeSeeAllCategorys = "home/home-categories?"
        static let brands = "home/brands"
        static let search = "home/search?q="
        static let categoriesHomeList = "home/home-categories/products?categoryId="
        static let bannerImageList = "home/banner-images"
        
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
        static let getAllImages = "products/images"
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
        static let kToken = "token"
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


