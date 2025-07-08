//
//  LoginViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//


import Foundation
import SwiftUI
import AuthenticationServices
import CommonCrypto // For CC_SHA256 (simplified hashing, CryptoKit is preferred for production)
import UIKit // Required for ASAuthorizationControllerPresentationContextProviding

@MainActor
class LoginViewModel: ObservableObject {

    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var isLoggedIn = false
    
    @Published var isShowing = false
    @Published var validationMessage = ""
    @Published var validationField: FieldType = .none
    // This object will act as the delegate for ASAuthorizationController
    @Published  var appleSignInDelegate = AppleSignInCoordinator()
    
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
        
        let cartItems = CoreDataManager.shared.convertCartItemsToJsonString()
        if !cartItems!.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = cartItems
         }
        
        LoaderManager.shared.show(message: "Signing in...")
        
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
        
        let cartItems = CoreDataManager.shared.convertCartItemsToJsonString()
        if !cartItems!.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = cartItems
         }
        
        LoaderManager.shared.show(message: "Signing in...")
        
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
              
                    SessionManager.shared.isGuest = false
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
    
    
    /// Initiates the Apple Sign-In flow programmatically.
     func initiateAppleSignIn() {
        // 1. Create an ASAuthorizationAppleIDProvider
        let appleIDProvider = ASAuthorizationAppleIDProvider()

        // 2. Create an ASAuthorizationAppleIDRequest
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email] // Request desired scopes

        // IMPORTANT: Generate a nonce for security
        let nonce = UUID().uuidString
        request.nonce = sha256(nonce) // Hash the nonce for the request

        // Pass the raw nonce to the coordinator for later validation (optional, typically server-side)
        appleSignInDelegate.currentNonce = nonce
        
        print("Initiating Apple Sign-In with nonce: \(nonce)")

        // 3. Create an ASAuthorizationController with the request
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])

        // 4. Set the delegate and presentation context provider
        authorizationController.delegate = appleSignInDelegate
        authorizationController.presentationContextProvider = appleSignInDelegate

        // 5. Perform the request
        authorizationController.performRequests()
    }
    
    /// Simplified SHA256 hashing function (for production, use CryptoKit).
      func sha256(_ input: String) -> String {
         guard let data = input.data(using: .utf8) else { return "" }
         var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
         data.withUnsafeBytes {
             _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &hash)
         }
         return hash.map { String(format: "%02x", $0) }.joined()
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


// to observe changes.
class AppleSignInCoordinator: NSObject, ObservableObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {

    // Store the nonce generated for the current request (for validation if needed)
    var currentNonce: String?

    // Closure to communicate sign-in completion back to the SwiftUI View
    var didCompleteSignIn: ((Bool, UserDetails?, Error?) -> Void)?

    // Struct to hold user details after successful authentication
    struct UserDetails {
        let userIdentifier: String
        let fullName: String?
        let email: String?
        let identityToken: Data?
        let authorizationCode: Data?
    }

    // MARK: ASAuthorizationControllerDelegate Methods

    /// Called when the authorization flow completes successfully.
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        switch authorization.credential {
        case let appleIDCredential as ASAuthorizationAppleIDCredential:
            let userIdentifier = appleIDCredential.user
            let fullName = appleIDCredential.fullName
            let email = appleIDCredential.email
            let identityToken = appleIDCredential.identityToken
            let authorizationCode = appleIDCredential.authorizationCode

            let userName = "\(fullName?.givenName ?? "") \(fullName?.familyName ?? "")"
            print("✅ Coordinator: Apple Sign-In successful for User ID: \(userIdentifier)")

            let userDetails = UserDetails(
                userIdentifier: userIdentifier,
                fullName: userName,
                email: email,
                identityToken: identityToken,
                authorizationCode: authorizationCode
            )
            didCompleteSignIn?(true, userDetails, nil)

            // In a real app, send identityToken and authorizationCode to your backend
            // and securely store userIdentifier.

        case let passwordCredential as ASPasswordCredential:
            print("✅ Coordinator: Signed in with existing password from iCloud Keychain. User: \(passwordCredential.user)")
            let userDetails = UserDetails(
                userIdentifier: passwordCredential.user,
                fullName: passwordCredential.user, // Use username as full name for demo
                email: nil,
                identityToken: nil,
                authorizationCode: nil
            )
            didCompleteSignIn?(true, userDetails, nil)

        default:
            print("⚠️ Coordinator: Received an unexpected credential type.")
            didCompleteSignIn?(false, nil, nil) // Indicate failure
        }
        currentNonce = nil // Clear nonce after completion
    }

    /// Called when the authorization flow fails.
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("❌ Coordinator: Apple Sign-In failed: \(error.localizedDescription)")
        didCompleteSignIn?(false, nil, error)
        currentNonce = nil // Clear nonce on error
    }

    // MARK: ASAuthorizationControllerPresentationContextProviding Methods

    /// Provides the window to present the authorization interface.
    /// This is crucial for the Apple Sign-In sheet to appear correctly.
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // Return the current active window. This is typically the key window.
        // For production, ensure you're getting the correct window, especially in multi-window apps.
        return UIApplication.shared.windows.first { $0.isKeyWindow } ?? UIWindow()
    }
}
