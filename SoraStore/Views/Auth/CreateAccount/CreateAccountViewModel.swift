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
        
        let phoneNumber = countryCode + phoneNumber
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kPassword] = password
        params[APIConstants.bodyParams.kName] = fullName
        params[APIConstants.bodyParams.kNumber] = phoneNumber.removeSpaces()
        params[APIConstants.bodyParams.kDeviceToken] = ["dsjgfhsfgksaf"]
        params[APIConstants.bodyParams.kPrivacyPolicyAccepted] = agreed ? "true" : "false"
        
        let cartItems = CoreDataManager.shared.getAllCartItems()
        if !cartItems.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = cartItems
        }
        
        do {
               let response: LoginResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.signup,
                   method: .post,
                   parameters: params,
                   responseType: LoginResponseModel.self
               )
               print("Login Success: \(response)")
            self.isLoading = false
            if response.status {
                    self.isLoggedIn = true
                    SessionManager.shared.isLoggedIn = true
                    SessionManager.shared.userId = "\(response.data?.id ?? 0)"
                    SessionManager.shared.saveToken(response.data?.token ?? "N/A")
                    print("Login success: \(response.message)")
                    completion(true)
            } else {
                self.errorMessage = response.message
                completion(false)
              
            }
           } catch {
               print("Login failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
              
               self.isLoading = false // Show the alert for any error.
               print("Login Error: \(error.localizedDescription)") // Print detailed error to console.
               completion(false)
           }
    }
    
    
   
}
