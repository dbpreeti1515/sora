//
//  AppRoute.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 10/06/25.
//


import Foundation

enum AppRoute:Hashable, Identifiable {
 
    case splash
    case onboarding
    case changeAccount
    case login
    case signup
    case mainApp
    case myOrderView
    case myAddressView
    case termsAndcondationView
    case privacyPolicyView
    case FAQView
    case aboutUsView
    case orderDetailView
    case addaddressView
    case productDetailView
    case editProfile(profile:ProfileResponseModel?)
    case categoryDetailview(category: CartCategory?)
    case cartView(fromWare: String, index: Int?)
    case forgetPassword
    case otpVerification(email:String?)
    case resetPasswordView(email:String?)
    case paymentSuccess(payment:PaymentResponseModel?)
    case notificationView

    var id: String {
        switch self {
        case .splash: return "splash"
        case .onboarding: return "onboarding"
        case .changeAccount: return "changeAccount"
        case .login: return "login"
        case .signup: return "signup"
        case .mainApp: return "mainApp"
        case .myOrderView: return "myOrderView"
        case .myAddressView: return "myAddressView"
        case .termsAndcondationView: return "termsAndcondationView"
        case .privacyPolicyView: return "privacyPolicyView"
        case .FAQView: return "FAQView"
        case .aboutUsView: return "aboutUsView"
        case .orderDetailView: return "orderDetailView"
        case .addaddressView: return "addaddressView"
        case .productDetailView: return "productDetailView"
        case .categoryDetailview: return "categoryDetailview"
        case .cartView: return "cartView"
        case .editProfile: return "editProfile"
        
        case .forgetPassword:
            return "forgetPassword"
        case .otpVerification:
            return "oTPVerification"
        case .resetPasswordView:
            return "resetPasswordView"
        case .paymentSuccess:
            return "paymentSuccess"
        case .notificationView:
            return "notificationView"
        }
    }
}
