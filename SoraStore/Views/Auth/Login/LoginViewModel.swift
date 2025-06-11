//
//  LoginViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//


import Foundation
import SwiftUI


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
        
            let cartItems = CoreDataManager.shared.getAllCartItems()
            if !cartItems.isEmpty {
                params[APIConstants.bodyParams.kCartItems] = cartItems
            }
        
        do {
               let response: LoginResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.login,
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


struct CartItem: Codable {
    let productId: String
    let quantity: Int
}

struct LoginWithCartRequest: Codable {
    let email: String
    let password: String
  
}

//  let cartItems: [CartItem]?
