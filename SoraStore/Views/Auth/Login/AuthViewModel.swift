//
//  AuthViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 14/07/25.
//

import Foundation
import FirebaseAuth
import GoogleSignIn
import FirebaseCore
import AuthenticationServices
import CommonCrypto // For CC_SHA256 (simplified hashing, CryptoKit is preferred for production)

class AuthViewModel: ObservableObject {
    @Published var isSignedIn = false
    // This object will act as the delegate for ASAuthorizationController
    @Published  var appleSignInDelegate = AppleSignInCoordinator()
    
    func signInWithGoogle(completionHandle:@escaping(_ firstName:String?, _ lastName:String?, _ email:String?, _ socialId:String?)->Void) {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }

        let config = GIDConfiguration(clientID: clientID)
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            print("No root view controller found")
            
            return
        }

        GIDSignIn.sharedInstance.configuration = config

        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { result, error in
            if let error = error {
                print("Google Sign-In error: \(error.localizedDescription)")
                return
            }
//            LoaderManager.shared.show()
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else { return }

            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                           accessToken: user.accessToken.tokenString)

            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
//                    LoaderManager.shared.hide()
                    print("Firebase Sign-In error: \(error.localizedDescription)")
                    return
                }
             
                self.isSignedIn = true
                completionHandle(user.profile?.givenName ?? "", user.profile?.familyName ?? "",user.profile?.email ?? "" , user.userID ?? "")
                print("User signed in with Firebase")
            }
        }
    }
    
    

    func signOut() {
        do {
            try Auth.auth().signOut()
            isSignedIn = false
        } catch {
            print("Sign out error: \(error.localizedDescription)")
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
