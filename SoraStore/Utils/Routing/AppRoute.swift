//
//  AppRoute.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 10/06/25.
//


import Foundation
import SwiftUI

enum AppRoute: Hashable, Identifiable {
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
    case addaddressView(editAddress:String?)
    case productDetailView
    case categoryDetailview(categorys: Categorys?)
    case cartView(fromWare: String)
    case forgetPassword
    case otpVerification(email:String?)
    case resetPasswordView(email:String?)
    case editProfileView
    case seeAllView
    case paymentSuccessView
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
        case .forgetPassword: return "forgetPassword"
        case .otpVerification: return "oTPVerification"
        case .resetPasswordView: return "resetPasswordView"
        case .editProfileView: return "editProfileView"
        case .seeAllView : return "seeAllView"
        case .paymentSuccessView:
            return "paymentSuccessView"
        case .notificationView: return "notificationView"
        }
    }
}
