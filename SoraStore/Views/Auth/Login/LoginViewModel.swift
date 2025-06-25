//
//  LoginViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//


import Foundation
import SwiftUI
import AuthenticationServices

@MainActor
class LoginViewModel: ObservableObject {

    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var isLoggedIn = false
  
    
    func login(email: String, password: String, cartItems: [CartItem]? = nil, completion: @escaping (Bool) -> Void) async {
        
        guard !email.isEmpty else {
            errorMessage = TextUtils.validation.messages.kEmailRequired
            return
        }

        guard !password.isEmpty else {
            errorMessage = TextUtils.validation.messages.kPasswordRequired
            return
        }

        guard ValidationManager.shared.isValidEmail(email) else {
            errorMessage = TextUtils.validation.messages.kEmailValid
            return
        }

        isLoading = true
        errorMessage = ""
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kPassword] = password
        
        if SessionManager.shared.deviceToken != nil {
            params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        } else {
            params[APIConstants.bodyParams.kDeviceToken] = "123456"
        }
        
        let cartItems = CoreDataManager.shared.getAllCartItems()
         if !cartItems.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = cartItems.toJSON()
         }
        
        do {
               let response: LoginResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.login,
                   method: .post,
                   params,
                   responseType: LoginResponseModel.self
               )
               print("Login Success: \(response)")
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
               self.errorMessage = "\(error.localizedDescription)"
               self.isLoading = false // Show the alert for any error.
               debugPrint("Login Error: \(error.localizedDescription)") // Print detailed error to console.
               completion(false)
           }
    }
    
    // Step 1: Configure the request
       func configure(_ request: ASAuthorizationAppleIDRequest) {
           request.requestedScopes = [.fullName, .email]
       }

       // Step 2: Handle the response
       func handle(_ result: Result<ASAuthorization, Error>) {
           switch result {
           case .success(let auth):
               switch auth.credential {
               case let appleIDCredential as ASAuthorizationAppleIDCredential:
                   let userId = appleIDCredential.user
                   let email = appleIDCredential.email
                   let fullName = appleIDCredential.fullName

                   print("User ID: \(userId)")
                   print("Email: \(email ?? "Not available")")
                   print("Full Name: \(fullName?.givenName ?? "N/A")")

                   // ✅ Send this info to your backend for verification or account creation

               default:
                   break
               }

           case .failure(let error):
               print("Apple Sign in failed: \(error.localizedDescription)")
           }
       }
   
}


struct CartItem: Codable {
    let productId: String
    let quantity: Int
}

struct LoginWithCartRequest: Codable {
    let email: String
    let password: String
  
}

//  let cartItems: [CartItem]?
