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
    @Published  var agreed = false
    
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
        } else if phoneNumber.isEmpty {
            validationField = .phoneNumber
            validationMessage = TextUtils.validation.messages.kPhoneNumber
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
        } else if !ValidationManager.shared.isValidPassword(password) {
            validationField = .password
            validationMessage = TextUtils.validation.messages.kPasswordValid
            return
        } else if password != confirmPassword {
            validationField = .confirmPassword
            validationMessage = TextUtils.validation.messages.kPasswordNotMatch
     
            return
        } else if !agreed {
            //validationField = .password
//            SnackBarManager.shared.show(
//                title: "Action Required", // A clear title indicating something needs to be done
//                message: TextUtils.validation.messages.kAcceptCondition, // Assuming this message is user-friendly, e.g., "Please accept the terms and conditions to proceed."
//                type: .warning // Using .warning to indicate an unmet requirement before proceeding
//            )
          //  validationMessage = TextUtils.validation.messages.kAcceptCondition
           // validationStatus = true
            return
        }

        isLoading = true
        errorMessage = ""
      
    }
}
