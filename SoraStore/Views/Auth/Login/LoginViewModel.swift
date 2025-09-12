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
    
    @Published var isShowing = false
    @Published var validationMessage = ""
    @Published var validationField: FieldType = .none

    
    func login(email: String, password: String, cartItems: [CartItem]? = nil, completion: @escaping (Bool) -> Void) async {
        isShowing = false
        validationField = .none
        guard !email.isEmpty else {
            validationMessage = TextUtils.validation.messages.kEmailRequired
            validationField = .email
            return
        }
        
        guard ValidationManager.shared.isValidEmail(email) else {
            validationMessage = TextUtils.validation.messages.kEmailValid
            validationField = .email
            return
        }

        guard !password.isEmpty else {
            validationMessage = TextUtils.validation.messages.kPasswordRequired
            validationField = .password
            return
        }

        errorMessage = ""
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kPassword] = password
        
        if SessionManager.shared.deviceToken != nil {
            params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        } else {
            params[APIConstants.bodyParams.kDeviceToken] = "123456"
        }
        
        let cartItems = CoreDataManager.shared.getAllCartItemsAsJSON()
        if !cartItems!.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = parseDoubleEncodedJSONString(cartItems ?? "")
            
           
         }
        
        LoaderManager.shared.show(message: "signingIn")
        
        do {
               let response: LoginResponseModel = try await NetworkService.shared.performRequest(
                    endPoint: APIConstants.Endpoints.login,
                   method: .post,
                   params,
                   responseType: LoginResponseModel.self
               )
               print("Login Success: \(response)")
         
            LoaderManager.shared.hide()
             isShowing = true
            if response.status ?? false {
              
                    SessionManager.shared.isGuest = false
                    SessionManager.shared.isLoggedIn = true
                    SessionManager.shared.userId = "\(response.data?.userId ?? 0)"
                    SessionManager.shared.saveToken(response.data?.token ?? "N/A")
                debugPrint("Login success: \(response.message ?? "")")
                    CoreDataManager.shared.clearCart()
                    completion(true)
            } else {
                self.errorMessage = response.message ?? ""
                
                completion(false)
            }
           } catch {
               LoaderManager.shared.hide()
               debugPrint("Login failed: \(error.localizedDescription)")
               self.errorMessage = "\(error.localizedDescription)"
               self.isLoading = false // Show the alert for any error.
               debugPrint("Login Error: \(error.localizedDescription)") // Print detailed error to console.
              // completion(false)
           }
    }
    
    func parseDoubleEncodedJSONString(_ input: String) -> [[String: Any]]? {
        // Step 1: Convert the outer JSON string into `Data`
        guard let outerData = input.data(using: .utf8) else {
            print("❌ Cannot encode input string")
            return nil
        }

        do {
            // Step 2: Parse outer JSON string to get the inner string
            if let outerArray = try JSONSerialization.jsonObject(with: outerData, options: []) as? [[String: Any]] {
                // Now decode inner JSON string inside "attribute"
                var cleanedArray: [[String: Any]] = []
                for var item in outerArray {
                    if let attributeString = item["attributes_choosen"] as? String,
                       let attributeData = attributeString.data(using: .utf8),
                       let attributeArray = try JSONSerialization.jsonObject(with: attributeData, options: []) as? [[String: Any]] {
                        item["attributes_choosen"] = attributeArray
                    }
                    cleanedArray.append(item)
                }
                return cleanedArray
            } else {
                print("❌ Not valid outer JSON array")
                return nil
            }
        } catch {
            print("❌ Failed to parse JSON: \(error)")
            return nil
        }
    }
    
    func socialLogin(first_name:String,last_name:String,social_type:String, social_id:String, user_email:String ) async {
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kFirstName] = first_name
        params[APIConstants.bodyParams.kLastName] = last_name
        params[APIConstants.bodyParams.kSocialId] = social_id
        params[APIConstants.bodyParams.kSocialType] = social_type
        params[APIConstants.bodyParams.kEmail] = user_email
        
        if SessionManager.shared.deviceToken != nil {
            params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        } else {
            params[APIConstants.bodyParams.kDeviceToken] = "123456"
        }
        
          LoaderManager.shared.show(message: "signingIn")
        
        do {
               let response: LoginResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.socialLogin,
                   method: .post,
                   params,
                   responseType: LoginResponseModel.self
               )
               print("socialLogin Success: \(response)")
         
            LoaderManager.shared.hide()
             isShowing = true
            if response.status ?? false {
                    SessionManager.shared.logout()
                    SessionManager.shared.isLoggedIn = true
                    SessionManager.shared.userId = "\(response.data?.userId ?? 0)"
                    SessionManager.shared.saveToken(response.data?.token ?? "N/A")
                debugPrint("socialLogin success: \(response.message ?? "")")
                  //  completion(true)
            } else {
                self.errorMessage = response.message ?? ""
                
              //  completion(false)
            }
           } catch {
               LoaderManager.shared.hide()
               debugPrint("socialLogin failed: \(error.localizedDescription)")
               self.errorMessage = "\(error.localizedDescription)"
               self.isLoading = false // Show the alert for any error.
               debugPrint("socialLogin Error: \(error.localizedDescription)") // Print detailed error to console.
              // completion(false)
           }
        
        
    }
    func guestLogin() async {
        var params = [String:Any]()
  
        if SessionManager.shared.deviceToken != nil {
            params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        } else {
            params[APIConstants.bodyParams.kDeviceToken] = "123456"
        }
         // LoaderManager.shared.show(message: "signingIn")
        
        do {
               let response: LoginResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.guestLogin,
                   method: .post,
                    params,
                   responseType: LoginResponseModel.self
               )
               print("socialLogin Success: \(response)")
         
          //  LoaderManager.shared.hide()
             isShowing = true
            if response.status ?? false {
                SessionManager.shared.createGuestSession()
                SessionManager.shared.saveToken(response.data?.token ?? "N/A")
                debugPrint("socialLogin success: \(response.message ?? "")")
                  //  completion(true)
            } else {
                self.errorMessage = response.message ?? ""
                
              //  completion(false)
            }
           } catch {
               LoaderManager.shared.hide()
               debugPrint("socialLogin failed: \(error.localizedDescription)")
               self.errorMessage = "\(error.localizedDescription)"
               self.isLoading = false // Show the alert for any error.
               debugPrint("socialLogin Error: \(error.localizedDescription)") // Print detailed error to console.
              // completion(false)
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

