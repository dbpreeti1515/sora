//
//  ForgetPasswordViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 17/06/25.
//

import Foundation
import SwiftUI


@MainActor
class ForgotPasswordViewModel: ObservableObject {
    @Published  var email: String = ""
    @Published  var errorMessage = ""
    @Published  var isLoading = false
   // @Published  var showAlert = false
    
    @Published var responseForgetPassword: AddToCartResponse?
    
    @Published  var validationMessage = ""

    @Published var validationField: FieldType = .none
    
    func forgetPassword() async {
        responseForgetPassword = nil
      //  showAlert = false
        validationMessage = ""
        validationField = .none
       if email.isEmpty {
           validationField = .email
           validationMessage = TextUtils.validation.messages.kEmailRequired
            return
        } else if !ValidationManager.shared.isValidEmail(email)  {
            validationField = .email
            validationMessage = TextUtils.validation.messages.kEmailValid
            return
        }
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        LoaderManager.shared.show(message: "loader")
        
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.forgetPassword,
                method: .post,
                params,
                responseType: AddToCartResponse.self
            )
            LoaderManager.shared.hide()

            if response.status ?? false {
                // Scenario 1: API reports success (status is true)
                responseForgetPassword = response
                debugPrint("Send OTP success: \(response.message ?? "")")

                SnackBarManager.shared.show(
                    title: "success", // Simple and clear title
                    message: response.message ?? "An OTP has been sent to your registered email.", // Provide a default if API message is nil
                    type: .success
                )
            } else {
                // Scenario 2: API reports failure (status is false)
               // showAlert = true
                self.errorMessage = response.message ?? "We couldn't send the OTP. Please try again." // Default message for API failure
                
                SnackBarManager.shared.show(
                    title: "forgetOTPFailed", // Clear title for a failed OTP attempt
                    message: response.message ?? "We couldn't send the OTP. Please try again.", // Use API message or a friendly default
                    type: .warning // Changed to .error as it's a specific failure, not just a warning
                )
            }
        } catch {
            // Scenario 3: Catch-all for network, parsing, or other errors
           // showAlert = true
            LoaderManager.shared.hide()
            debugPrint("Send OTP failed: \(error.localizedDescription)")
          
        }
    }
    
    
    func forgotVerifyotp(otp:String?) async {
        
       // showAlert = false
        responseForgetPassword = nil
        self.isLoading = true
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kotp] = otp ?? ""
        LoaderManager.shared.show(message: "loader")
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.forgotVerifyOtp,
                method: .post,
                params,
                responseType: AddToCartResponse.self
            )
            LoaderManager.shared.hide()

            if response.status ?? false {
                // Scenario 1: API reports success (OTP verified)
                responseForgetPassword = response
                debugPrint("OTP verification success: \(response.message ?? "")")

                // Display a success message
                SnackBarManager.shared.show(
                    title: "success",
                    message: response.message ?? "OTP verified successfully! You can now reset your password.",
                    type: .success
                )
            } else {
                // Scenario 2: API reports failure (e.g., incorrect OTP, expired OTP)
                // showAlert = true // Re-enable if you want a separate alert besides SnackBar
              //  self.errorMessage = response.message ?? ""
                
                // Display an error message from the API or a generic one
                SnackBarManager.shared.show(
                    title: "verificationFailed", // Clear title for OTP failure
                    message: response.message ?? "The OTP you entered is incorrect or has expired. Please try again.",
                    type: .error // It's an error, not just a warning
                )
            }
        } catch {
            LoaderManager.shared.hide()
            // Scenario 3: Catch-all for network, parsing, or other errors
            // showAlert = true // Re-enable if you want a separate alert besides SnackBar
            debugPrint("OTP verification failed: \(error.localizedDescription)")
           // self.errorMessage = error.localizedDescription // This is primarily for internal debugging/logging
            self.isLoading = false

        }
    }
    
    func resetPassword(password:String ,newPassword:String) async {
        
        //showAlert = false
        responseForgetPassword = nil
        validationMessage = ""
        validationField = .none
       // validationStatus = false
        
        if password.isEmpty {
            validationField = .password
           // validationStatus = true
            validationMessage = TextUtils.validation.messages.kPasswordRequired
             return
        }
//        else if !ValidationManager.shared.isValidPassword(password )  {
//            // validationStatus = true
//            validationField = .password
//            validationMessage = TextUtils.validation.messages.kPasswordValid
//             return
//        }
        else if password != newPassword {
           // validationStatus = true
            validationField = .confirmPassword
            validationMessage = TextUtils.validation.messages.kPasswordNotMatch
            return
        }
        
        LoaderManager.shared.show(message: "loader")
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.knewPassword] = newPassword 

        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.resetPassword,
                method: .post,
                params,
                responseType: AddToCartResponse.self
            )
            LoaderManager.shared.hide()

            if response.status ?? false {
                // Scenario 1: API reports success (password successfully reset)
                responseForgetPassword = response
                debugPrint("Password reset success: \(response.message ?? "")")

                // Display a success message
                SnackBarManager.shared.show(
                    title: "success",
                    message: response.message ?? "Your password has been successfully reset. You can now log in with your new password.",
                    type: .success
                )
            } else {
                // Scenario 2: API reports failure (e.g., password not strong enough, old password reused)
                // Re-enable showAlert = true if you want a separate alert besides SnackBar
                // showAlert = true
                self.errorMessage = response.message ?? "" // This is for internal display or debug

                // Display an error message from the API or a friendly default
                SnackBarManager.shared.show(
                    title: "passwordResetFailed", // Clear title indicating the failure
                    message: response.message ?? "We couldn't reset your password. Please try again.",
                    type: .error // It's an error, not just a warning
                )
            }
        } catch {
            // Scenario 3: Catch-all for network, parsing, or other errors not explicitly handled by the API's 'status' field.
            // Re-enable showAlert = true if you want a separate alert besides SnackBar
            // showAlert = true
            LoaderManager.shared.hide()
            debugPrint("Password reset failed: \(error.localizedDescription)")
            self.errorMessage = error.localizedDescription // This is primarily for internal debugging/logging

            self.isLoading = false // Ensure loading state is reset even on error.

           
        }
    }
}

