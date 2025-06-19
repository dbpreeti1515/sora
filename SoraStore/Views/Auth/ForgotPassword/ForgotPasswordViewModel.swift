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
    @Published  var showAlert = false
    
    @Published var responseForgetPassword: AddToCartResponse?
    
    func forgetPassword() async {
        responseForgetPassword = nil
        showAlert = false
       if email.isEmpty {
            showAlert = true
            errorMessage = TextUtils.validation.messages.kEmailRequired
            return
        } else if !ValidationManager.shared.isValidEmail(email)  {
            showAlert = true
            errorMessage = TextUtils.validation.messages.kEmailValid
            return
        }
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        self.isLoading = true
        
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.forgetPassword,
                   method: .post,
                   params,
                   responseType: AddToCartResponse.self
               )
            self.isLoading = false
            if response.status {
                responseForgetPassword = response
                    debugPrint("send otp success: \(response.message)")
            } else {
                showAlert = true
                self.errorMessage = response.message
            }
           } catch {
               showAlert = true
               debugPrint("send otp failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
           }
    }
    
    func forgotVerifyotp(otp:String?) async {
        showAlert = false
        responseForgetPassword = nil
        self.isLoading = true
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.kotp] = otp ?? ""

        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.forgotVerifyOtp,
                   method: .post,
                   params,
                   responseType: AddToCartResponse.self
               )
            self.isLoading = false
            if response.status {
                responseForgetPassword = response
                    debugPrint("send otp success: \(response.message)")
            } else {
                showAlert = true
                self.errorMessage = response.message
            }
           } catch {
               showAlert = true
               debugPrint("send otp failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
           }
    }
    
    func resetPassword(newPassword:String?) async {
        showAlert = false
        responseForgetPassword = nil
        self.isLoading = true
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEmail] = email
        params[APIConstants.bodyParams.knewPassword] = newPassword ?? ""

        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.resetPassword,
                   method: .post,
                   params,
                   responseType: AddToCartResponse.self
               )
            self.isLoading = false
            if response.status {
                responseForgetPassword = response
                    debugPrint("send otp success: \(response.message)")
            } else {
                showAlert = true
                self.errorMessage = response.message
            }
           } catch {
               showAlert = true
               debugPrint("send otp failed: \(error.localizedDescription)")
               self.errorMessage = error.localizedDescription
               self.isLoading = false // Show the alert for any error.
           }
    }
}

