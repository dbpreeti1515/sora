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
    
    @Published var validationMessage:String = ""
    @Published var validationField: FieldType = .none
    @Published var cityList: [String]?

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

        LoaderManager.shared.show()
    
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.addAddress,
                method: .post, // Or .post, depending on your API
                getAddress(),
                responseType: AddToCartResponse.self
            )
            LoaderManager.shared.hide()
           
            if response.status ?? false {
                // Scenario 1: API reports successful address save
                // No need for isLoading = false here as LoaderManager handles that
                // No need for isErrorAlert = true / self.errorMessage = ... here for success
                
                SnackBarManager.shared.show(
                    title: "Address Saved!",
                    message: response.message ?? "Your address has been successfully saved.",
                    type: .success
                )
                completionHandle(true) // Signal success

            } else {
                // Scenario 2: API reported a logical failure (e.g., server-side validation, specific error)
                let apiErrorMessage = response.message ?? "Failed to save address. Please try again."
                self.errorMessage = apiErrorMessage // Set error message for your potential SwiftUI alert
                isErrorAlert = true // Trigger your SwiftUI alert
                
                SnackBarManager.shared.show(
                    title: "Saving Failed",
                    message: apiErrorMessage,
                    type: .error // Indicates a specific API-reported error
                )
                completionHandle(false) // Signal failure
            }

        } catch {
            LoaderManager.shared.hide()
            completionHandle(false)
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
    
    
    func updateAddress(addressId:String, completionHandle: @escaping (Bool) -> Void) async {
        // First validate fields
        isErrorAlert = false
        guard validateFields() else {
             isErrorAlert = true
                return // Do not proceed if validation fails
        }
         
        LoaderManager.shared.show()
        let endPoint = APIConstants.Endpoints.updateAddress + addressId
        
        do {
            let response: AddressResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endPoint,
                method: .put, // Or .post, depending on your API
                getAddress(),
                responseType: AddressResponseModel.self
            )
            LoaderManager.shared.hide()
            debugPrint("address fetch success: \(response)")
            isLoading = false
            // Assuming AddressResponseModel has a 'status' (Bool) and 'message' (String?) property
            if response.status ?? false { // Check the success status from the API response
                // Scenario 1: API reports successful address update
                // isLoading = false is already handled by LoaderManager's hide implicitly or can be set if needed elsewhere.
                self.addressModel = response // Assign the updated address data (if your response contains it)

                SnackBarManager.shared.show(
                    title: "Address Updated!",
                    message: response.message ?? "Your address has been successfully updated.",
                    type: .success
                )
                completionHandle(true) // Signal success

            } else {
                // Scenario 2: API reported a logical failure (e.g., specific error from server)
                let apiErrorMessage = response.message ?? "Failed to update address. Please try again."
                self.errorMessage = apiErrorMessage // Set error message for your potential SwiftUI alert
                isErrorAlert = true // Trigger your SwiftUI alert
                
                SnackBarManager.shared.show(
                    title: "Update Failed",
                    message: apiErrorMessage,
                    type: .error // Indicates a specific API-reported error
                )
                completionHandle(false) // Signal failure
            }


        } catch {
            LoaderManager.shared.hide()
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("address fetch error: \(error.localizedDescription)")
            completionHandle(false)
           // completion(false) // Signal failure
        }
    }
    
    func getcities() async {
        isLoading = true
        errorMessage = ""
        
            // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.cities
            // Assuming this constant holds the correct endpoint

            do {
                // Perform the network request to get cart details
                let response: CategoryHomeResponseModel = try await NetworkService.shared.performRequest(
                    endPoint: endUrl,
                    method: .get,
                    responseType: CategoryHomeResponseModel.self // Ensure this matches your model struct name
                )
                isLoading = false
                if response.status ?? false {
                    //categoryList?.append(CategoryListModel(JSON: ["id":10000,"type":"All"])!)
                    cityList = response.data?.map({ cityName in
                        return cityName.name ?? ""
                    })
//                    let cityNames: [String] = response.data.map { $0.name }
                    
                } else {
                    cityList = []
                    errorMessage = response.message ?? ""
                }
               
            } catch {
                isLoading = false
                // Catch and handle any network or decoding errors
                debugPrint("update quantity error: \(error.localizedDescription)")
                errorMessage = error.localizedDescription
               
            }
    }
}
