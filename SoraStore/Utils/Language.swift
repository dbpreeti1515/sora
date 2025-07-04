//
//  Language.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 23/04/25.
//

import Foundation

// A utility struct to hold static text content
struct TextUtils {
    // Onboarding text for each page
    static let kNotice = "Notice"
    
    struct OnboardingText {
        static let title1 = "A Smart Store for the \nFamily"
        static let Subtitle1 = "SORA STORE"
        static let description1 = "A personalized shopping experience with a curated selection of toys, clothing, and baby essentials"
        
        static let title2 = "Fun Finds. Smart \nSavings"
        static let Subtitle2 = "Little Ones"
        static let description2 = "Discover fun and affordable finds for moms and kids, with smart savings on every purchase"
        
        static let title3 = "Fast & Secure"
        static let Subtitle3 = "Shopping"
        static let description3 = "Browse, shop, and checkout in just a few taps with a modern, user-friendly interface designed for speed and security!"
        
        static let title4 = "Exclusive Deals &"
        static let Subtitle4 = "Discounts"
        static let description4 = "Enjoy special promotions and discounts on your favorite products. Stay updated and save more with Sora Store!"
        
        static let title5 = "Starting Shopping"
        static let Subtitle5 = "Now"
        static let description5 = "Jump right into the best deals or explore our categories to find what you need. Happy shopping with Sora Store!"
    }
    
    struct ButtonText{
        static let Skip = "Skip"
        static let Next = "Next"
        static let Addtocart = "Add to Cart"
    }
    struct HomeViewText{
        static let categories = "Categories"
        static let seeAll = "See All"
        static let newarrival = "New Arrivals"
        static let clothings = "Clothings"
        static let towels = "Towels"
        static let soraDeals = "Sora Deals"
        static let brands = "Brands"
        static let cupmug = "Cups & Mugs"
        static let discountProduct = "Discount Products"
    
    }
    struct ProductViewText{
        static let availableColors = "Colors"
        static let availableSize = "Size"
        static let feature = "Features"
        static let productDetails = "Product Details"
    }
    
    struct CartViewText{
        static let cart = "Cart"
    }
    struct paymentSuccesstViewText{
        static let success = "Payment Successful"
        static let thankyou = "Thank you! Your payment was successful."
        static let prepare = "Your order has been confirmed, and we’re preparing it for shipment."
    }
    struct welcome {
        static let create = "Create an Account for a Better Experience!"
        static let signup = "Sign up now to easily track your orders, save your favorites, and get exclusive deals. Don't miss out- join us today."
    }
    struct AuthKey {
        static let kemail = "Email"
        static let kPassword = "Password"
        static let kNewPassword = "Your new passwprd"
        static let kLogin = "Login"
        static let kDonthave = "Don't have account?"
        static let kRegisterNow = "Register Now"
        static let kSignin = "Sign in"
        static let ktoyour = "to your"
        static let kAccount = "Account"
        static let kLoginWith = "Login with the following methods"
        static let kConfirmPassword = "Confirm new password"
        static let kFullName = "Full Name"
        static let kCreateAccount = "Create account"
    }
    
    struct validation {
        struct messages {
            static let kEmailRequired = Bundle.localizedString(forKey: "msgEmailrequired")
            static let kPasswordRequired = Bundle.localizedString(forKey: "msgPasswordRed")
            static let kEmailValid = Bundle.localizedString(forKey: "msgEmailValid")
            static let kFullName = Bundle.localizedString(forKey: "msgFullName")
            static let kPhoneNumber = Bundle.localizedString(forKey: "msgPhoneNumber")
            static let kPasswordValid = Bundle.localizedString(forKey: "msgPasswordValid")
            static let kPasswordNotMatch = Bundle.localizedString(forKey: "msgPsswordNotMatch")
            static let kAcceptCondition = Bundle.localizedString(forKey: "msgAcceptCondition")
        }
    }
}
