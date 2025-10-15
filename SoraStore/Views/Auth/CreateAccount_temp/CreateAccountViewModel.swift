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
    //@Published  var phoneNumber: String = ""
    @Published  var password: String = ""
   // @Published  var confirmPassword: String = ""
  //  @Published  var countryCode: String = "+49"
    @Published var agreed = true
    
    @Published  var errorMessage = ""
    @Published  var isLoading = false
    @Published  var isLoggedIn = false
    
    @Published  var validationMessage = ""
   // @Published  var validationStatus = false
    @Published var validationField: FieldType = .none
  
    
    func createAccount(completion: @escaping (Bool) -> Void) async {
        validationField = .none
        validationMessage = ""
        if fullName.isEmpty {
            validationField = .fullName
            validationMessage = TextUtils.validation.messages.kFullName
           
            return
        } else if email.isEmpty {
            validationField = .email
            validationMessage = TextUtils.validation.messages.kEmailRequired
            return
        } else if !ValidationManager.shared.isValidEmail(email)  {
            validationField = .email
            validationMessage = TextUtils.validation.messages.kEmailValid
            return
        } else if password.isEmpty {
            validationField = .password
            validationMessage = TextUtils.validation.messages.kPasswordRequired
            return
        }
        else if !ValidationManager.shared.isValidPassword(password) {
            validationField = .password
//            validationMessage = ""
            validationMessage = TextUtils.validation.messages.kPasswordValid
            return
        }
        else if !agreed {
            //validationField = .password
            SnackBarManager.shared.show(
                title: "actionRequired", // A clear title indicating something needs to be done
                message: TextUtils.validation.messages.kAcceptCondition, // Assuming this message is user-friendly, e.g., "Please accept the terms and conditions to proceed."
                type: .warning // Using .warning to indicate an unmet requirement before proceeding
            )
          //  validationMessage = TextUtils.validation.messages.kAcceptCondition
           // validationStatus = true
            return
        }

        isLoading = true
        errorMessage = ""
        
       // let phoneNumber = phoneNumber.removeSpaces()
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kPassword] = password
        params[APIConstants.bodyParams.kName] = fullName
       // params[APIConstants.bodyParams.kCountryCode] = countryCode
       // params[APIConstants.bodyParams.kNumber] = phoneNumber
        if SessionManager.shared.deviceToken != nil {
            params[APIConstants.bodyParams.kDeviceToken] = SessionManager.shared.deviceToken
        } else {
            params[APIConstants.bodyParams.kDeviceToken] = "123456"
        }
       
        params[APIConstants.bodyParams.kPrivacyPolicyAccepted] = agreed ? "true" : "false"
        
       // let cartItems =  CoreDataManager.shared.getAllCartItemsAsJSON()
        
//         if SessionManager.shared.isGuest {
//             params[APIConstants.bodyParams.kToken] = SessionManager.shared.deviceToken
//          }
        
        LoaderManager.shared.show(message: "signingIn")
        do {
            let response: CreateAccountModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.signup,
                  method: .post,
                  params,
                  responseType: CreateAccountModel.self
              )
            LoaderManager.shared.hide()

              if response.status ?? false {
                  // Scenario 1: API reports successful account creation
                  self.isLoggedIn = true
                  SessionManager.shared.logout()
                  SessionManager.shared.isLoggedIn = true
                  SessionManager.shared.userId = "\(response.data?.userId ?? 0)"
                  SessionManager.shared.saveToken(response.data?.token ?? "N/A")
                  debugPrint("Account creation success: \(response.message ?? "")")
                //  CoreDataManager.shared.clearCart()

                  // Display a success message to the user
                  SnackBarManager.shared.show(
                      title: "success",
                      message: response.message ?? "Your account has been created successfully! Welcome.",
                      type: .success // Explicitly a success message
                  )
                  completion(true)
              } else {
                  // Scenario 2: API reports a failure (e.g., email already exists, weak password)
                  self.errorMessage = response.message ?? "" // This is for internal display or debug
                  completion(false)

                  // Display an error message from the API or a friendly default
                  SnackBarManager.shared.show(
                      title: "signupFailed", // Clear title for account creation failure
                      message: response.message ?? "We couldn't create your account. Please check your details and try again.",
                      type: .error // This is a definite error from the API
                  )
              }
           } catch {
               debugPrint("Login failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
               completion(false)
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
}
