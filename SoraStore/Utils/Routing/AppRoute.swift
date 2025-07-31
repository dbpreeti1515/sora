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
    case myAddressView(fromWare:Int?)
    case termsAndcondationView(endPoints:String?)
    case FAQView
    case orderDetailView(orderId: String?)
    case addaddressView(addressEdit:AddressModel?,fromWare:Int?)
    case productDetailView(productId:Int?, attributesSeletedChoosen: [AttributesChoosenModel]?)
    case editProfile(profile:ProfileResponseModel?)
    case categoryDetailview(category: CategoryModel?)
    case cartView(fromWare: String, index: Int?)
    case homeView(index: Int?)
    case forgetPassword
    case otpVerification(email:String?)
    case resetPasswordView(email:String?)
    case paymentSuccess(payment:PaymentResponseModel?, fromWare:String?)
    case notificationView
    case searchScreen
    case seeAllView(id:Int?, name:String?)
    case similarProductsView(id:Int?, name:String?)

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
        case .FAQView: return "FAQView"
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
        case .searchScreen:
            return "SearchScreen"
        case .seeAllView:
            return "SeeAllView"
        case .similarProductsView:
            return "SimilarProductsView"
        case .homeView:
            return "HomeView"
        }
    }
}

class NavigationCallbackManager {
    static let shared = NavigationCallbackManager()
    private init() {}

    var onMyOrderCompletion: (() -> Void)?
}
