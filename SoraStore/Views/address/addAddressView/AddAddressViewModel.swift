//
//  AddAddressViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 19/06/25.
//

import Foundation



@MainActor
class AddAddressViewModel:ObservableObject {
    
    // MARK: - Published Properties (State for the View)
    @Published var errorMessage: String = "" // To display any error messages
    @Published var isLoading: Bool = false    // To indicate if data is currently being fetched
    @Published var isErrorAlert: Bool = false    // To indicate if data is currently being fetched

    
    @Published var fullname:String = ""
    @Published var mobNumber:String = ""
    @Published var countryCodes:String = ""
    @Published var govervorateCity:String = ""
    @Published var area:String = ""
    @Published var blocks:String = ""
    @Published var streets:String = ""
    @Published var housenumber:String = ""
    @Published var additionalDetails:String = ""
    
    @Published var validationMessage:String = ""
    @Published var validationField: FieldType = .none

    // MARK: - Validation Check
     func validateFields() -> Bool {
         // Check if fullname is not empty
         validationMessage = ""
         
         if fullname.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "Full name is required."
             validationField = .fullName
             return false
         }
         
         // Check if mobNumber is not empty and matches phone number pattern
         if mobNumber.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "Mobile number is required."
             validationField = .phoneNumber
             return false
         }
         
         let phoneRegex = "^[0-9]{10,15}$" // Basic phone number validation (can be modified)
         let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
         if !phoneTest.evaluate(with: mobNumber.removeSpaces()) {
             self.validationMessage = "Please enter a valid mobile number."
             validationField = .phoneNumber
             return false
         }
         
         // Check if countryCodes is not empty
         if countryCodes.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "Country code is required."
             validationField = .phoneNumber
             return false
         }
         
         // Check if govervorateCity is not empty
         if govervorateCity.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "Governorate/City is required."
             validationField = .govervorateCity
             return false
         }
         
         // Check if area is not empty
         if area.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "Area is required."
             validationField = .area
             return false
         }
         
         // Check if blocks is not empty
         if blocks.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "Block is required."
             validationField = .blocks
             return false
         }
         
         // Check if streets is not empty
         if streets.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "Street is required."
             validationField = .streets
             return false
         }
         
         // Check if housenumber is not empty
         if housenumber.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "House number is required."
             validationField = .housenumber
             return false
         }
         
         if additionalDetails.trimmingCharacters(in: .whitespaces).isEmpty {
             self.validationMessage = "additional Details is required."
             validationField = .additionalDetails
             return false
         }
         
         // If all validations pass
         self.validationMessage = "" // Clear any previous error messages
         
         return true
     }
    
    
    func saveAddress(completionHandle: @escaping (Bool) -> Void) async {
        // First validate fields
        isErrorAlert = false
        guard validateFields() else {
             isErrorAlert = true
                return // Do not proceed if validation fails
        }

       
    }

    
    
    func updateAddress(addressId:String, completionHandle: @escaping (Bool) -> Void) async {
        // First validate fields
        isErrorAlert = false
        guard validateFields() else {
             isErrorAlert = true
                return // Do not proceed if validation fails
        }
         
     
    }
}
