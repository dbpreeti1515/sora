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
        guard !fullName.isEmpty else {
            errorMessage = TextUtils.validation.messages.kFullName
            return
        }

        guard !phoneNumber.isEmpty else {
            errorMessage = TextUtils.validation.messages.kPhoneNumber
            return
        }

        guard !email.isEmpty else {
            errorMessage = TextUtils.validation.messages.kEmailRequired
            return
        }

        guard ValidationManager.shared.isValidEmail(email) else {
            errorMessage = TextUtils.validation.messages.kEmailValid
            return
        }

        guard !password.isEmpty else {
            errorMessage = TextUtils.validation.messages.kPasswordRequired
            return
        }

        guard ValidationManager.shared.isValidPassword(password) else {
            errorMessage = TextUtils.validation.messages.kPasswordValid
            return
        }

        guard password == confirmPassword else {
            errorMessage = TextUtils.validation.messages.kPasswordNotMatch
            return
        }

        guard agreed else {  // changed from `agreed == false` to `!agreed`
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
        params[APIConstants.bodyParams.kNumber] = "8827904764"
        params[APIConstants.bodyParams.kDeviceToken] = "dsjgfhsfgksaf"
        params[APIConstants.bodyParams.kPrivacyPolicyAccepted] = agreed ? "true" : "false"
        
        let endpoint = ValidationManager.shared.addLanguageFromQuery(APIConstants.Endpoints.signup)
        
        do {
               let response: LoginResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endpoint,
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
               self.errorMessage = "Login Failed: \(error.localizedDescription)"
              
               self.isLoading = false // Show the alert for any error.
               print("Login Error: \(error.localizedDescription)") // Print detailed error to console.
               completion(false)
           }
    }
    
    
   
}
