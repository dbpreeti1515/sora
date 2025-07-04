//
//  UserProfileVideModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Foundation

@MainActor
class UserProfileVideModel : ObservableObject {
    @Published  var errorMessage = ""
    @Published  var isLoading = false
    @Published var logoutErrorMessage = false
    
    @Published var validationMessage = ""
    @Published var validationField: FieldType = .none
    
    
  
    
    func uploadProfile(email:String?, name:String?, mobile:String?,countryCode:String?,profileData:Data? ,completionHandle:@escaping (Bool)-> Void) {
        
        guard let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            validationField = .fullName
            validationMessage = TextUtils.validation.messages.kFullName
            
                return
            }

            guard let mobile = mobile?.removeSpaces(), !mobile.isEmpty else {
                validationField = .phoneNumber
                validationMessage = TextUtils.validation.messages.kPhoneNumber
                return
            }
        
       
    }
    
  
}
