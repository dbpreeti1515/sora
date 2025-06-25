//
//  CreateAccountViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 11/06/25.
//


import Foundation
import SwiftUI


@MainActor
class CreateAccountViewModel: ObservableObject {
    @Published  var fullName: String = ""
    @Published  var email: String = ""
    @Published  var phoneNumber: String = ""
    @Published  var password: String = ""
    @Published  var confirmPassword: String = ""
    @Published  var countryCode: String = "+49"
    @Published var agreed = false
    
    @Published  var errorMessage = ""
    @Published  var isLoading = false
    @Published  var isLoggedIn = false
  
    
    func createAccount(completion: @escaping (Bool) -> Void) async {
        if fullName.isEmpty {
            errorMessage = TextUtils.validation.messages.kFullName
            return
        } else if phoneNumber.isEmpty {
            errorMessage = TextUtils.validation.messages.kPhoneNumber
            return
        } else if email.isEmpty {
            errorMessage = TextUtils.validation.messages.kEmailRequired
            return
        } else if !ValidationManager.shared.isValidEmail(email)  {
            errorMessage = TextUtils.validation.messages.kEmailValid
            return
        } else if password.isEmpty {
            errorMessage = TextUtils.validation.messages.kPasswordRequired
            return
        } else if !ValidationManager.shared.isValidPassword(password) {
            errorMessage = TextUtils.validation.messages.kPasswordValid
            return
        } else if password != confirmPassword {
            errorMessage = TextUtils.validation.messages.kPasswordNotMatch
            return
        } else if !agreed {
            errorMessage = TextUtils.validation.messages.kAcceptCondition
            return
        }

        isLoading = true
        errorMessage = ""
        
        let phoneNumber = phoneNumber.removeSpaces()
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kPassword] = password
        params[APIConstants.bodyParams.kName] = fullName
        params[APIConstants.bodyParams.kCountryCode] = countryCode
        params[APIConstants.bodyParams.kNumber] = phoneNumber
        if SessionManager.shared.deviceToken != nil {
            params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        } else {
            params[APIConstants.bodyParams.kDeviceToken] = "123456"
        }
       
        params[APIConstants.bodyParams.kPrivacyPolicyAccepted] = agreed ? "true" : "false"
        
        let cartItems = CoreDataManager.shared.getAllCartItems()
        if !cartItems.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = cartItems.toJSON()
        }
        
        do {
               let response: CreateAccountModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.signup,
                   method: .post,
                   params,
                   responseType: CreateAccountModel.self
               )
            self.isLoading = false
            if response.status {
                    self.isLoggedIn = true
                    SessionManager.shared.isGuest = false
                    SessionManager.shared.isLoggedIn = true
                    SessionManager.shared.userId = "\(response.data?.userId ?? 0)"
                    SessionManager.shared.saveToken(response.data?.token ?? "N/A")
                    debugPrint("Login success: \(response.message)")
                    completion(true)
            } else {
                self.errorMessage = response.message
                completion(false)
              
            }
           } catch {
               debugPrint("Login failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
           }
    }
}
