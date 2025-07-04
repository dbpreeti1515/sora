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
    

    
    @Published  var validationMessage = ""

    @Published var validationField: FieldType = .none
    
    func forgetPassword() async {
       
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
        
     
    }
    
    func forgotVerifyotp(otp:String?) async {
        
      
        self.isLoading = true
        var params = [String:Any]()
      
    }
    
    func resetPassword(password:String ,newPassword:String) async {
       
       
        validationMessage = ""
        validationField = .none
       // validationStatus = false
        
        if password.isEmpty {
            validationField = .password
           // validationStatus = true
            validationMessage = TextUtils.validation.messages.kEmailRequired
             return
        } else if !ValidationManager.shared.isValidPassword(password )  {
            // validationStatus = true
            validationField = .password
             validationMessage = TextUtils.validation.messages.kEmailValid
             return
        } else if password != newPassword {
           // validationStatus = true
            validationField = .confirmPassword
            validationMessage = TextUtils.validation.messages.kPasswordNotMatch
            return
        }
     
    }
}

