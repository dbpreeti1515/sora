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
    @Published var addressModel: AddressResponseModel? // To hold the fetched list of favorite products
    
    @Published var fullname:String = ""
    @Published var mobNumber:String = ""
    @Published var countryCodes:String = ""
    @Published var govervorateCity:String = ""
    @Published var area:String = ""
    @Published var blocks:String = ""
    @Published var streets:String = ""
    @Published var housenumber:String = ""
    @Published var additionalDetails:String = ""
    

    // MARK: - Validation Check
     func validateFields() -> Bool {
         // Check if fullname is not empty
         if fullname.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "Full name is required."
             return false
         }
         
         // Check if mobNumber is not empty and matches phone number pattern
         if mobNumber.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "Mobile number is required."
             return false
         }
         
         let phoneRegex = "^[0-9]{10,15}$" // Basic phone number validation (can be modified)
         let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
         if !phoneTest.evaluate(with: mobNumber.removeSpaces()) {
             self.errorMessage = "Please enter a valid mobile number."
             return false
         }
         
         // Check if countryCodes is not empty
         if countryCodes.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "Country code is required."
             return false
         }
         
         // Check if govervorateCity is not empty
         if govervorateCity.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "Governorate/City is required."
             return false
         }
         
         // Check if area is not empty
         if area.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "Area is required."
             return false
         }
         
         // Check if blocks is not empty
         if blocks.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "Block is required."
             return false
         }
         
         // Check if streets is not empty
         if streets.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "Street is required."
             return false
         }
         
         // Check if housenumber is not empty
         if housenumber.trimmingCharacters(in: .whitespaces).isEmpty {
             self.errorMessage = "House number is required."
             return false
         }
         
         // If all validations pass
         self.errorMessage = "" // Clear any previous error messages
         return true
     }
    
    
    func saveAddress() async {
        // First validate fields
        isErrorAlert = false
        guard validateFields() else {
             isErrorAlert = true
                return // Do not proceed if validation fails
        }

        isLoading = true
    
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.addAddress,
                method: .post, // Or .post, depending on your API
                getAddress(),
                responseType: AddToCartResponse.self
            )
            debugPrint("address fetch success: \(response)")
            isLoading = false
            isErrorAlert = true
            self.errorMessage = response.message

        } catch {
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("address fetch error: \(error.localizedDescription)")
           // completion(false) // Signal failure
        }
    }
    
    func getAddress()-> [String:Any] {
        var params = [String:Any]()
        params[APIConstants.bodyParams.kName] = fullname
        params[APIConstants.bodyParams.kCountryCode] = countryCodes
        params[APIConstants.bodyParams.kPhoneNumber] = mobNumber
        params[APIConstants.bodyParams.kCity] = govervorateCity
        params[APIConstants.bodyParams.kArea] = area
        params[APIConstants.bodyParams.kBlock] = blocks
        params[APIConstants.bodyParams.kStreet] = streets
        params[APIConstants.bodyParams.kHouseNo] = housenumber
        params[APIConstants.bodyParams.kAdditionalDetails] = additionalDetails
        return params
    }
    
    
    func updateAddress(addressId:String) async {
        // First validate fields
        isErrorAlert = false
        guard validateFields() else {
             isErrorAlert = true
                return // Do not proceed if validation fails
        }
         
        isLoading = true
        
        let endPoint = APIConstants.Endpoints.updateAddress + addressId
        
        do {
            let response: AddressResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endPoint,
                method: .put, // Or .post, depending on your API
                getAddress(),
                responseType: AddressResponseModel.self
            )
            debugPrint("address fetch success: \(response)")
            isLoading = false
            // 6. Process the API response.
            self.addressModel = response // Assign the fetched products
            isErrorAlert = true
            self.errorMessage = response.message

        } catch {
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("address fetch error: \(error.localizedDescription)")
           // completion(false) // Signal failure
        }
    }
}
