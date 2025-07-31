//
//  MyAddressViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 18/06/25.
//


import Foundation

@MainActor // Ensures all UI updates happen on the main thread
class MyAddressViewModel: ObservableObject {

    // MARK: - Published Properties (State for the View)
    @Published var errorMessage: String = "" // To display any error messages
    @Published var isLoading: Bool = false    // To indicate if data is currently being fetched
    @Published var addressModel: AddressResponseModel? // To hold the fetched list of favorite products


    func fetchMyAddressList() async {
      //  isLoading = true
        LoaderManager2.shared.show()
        do {
            let response: AddressResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.addressList,
                method: .get, // Or .post, depending on your API
                responseType: AddressResponseModel.self
            )
            LoaderManager2.shared.hide()
            debugPrint("address fetch success: \(response)")
          //  isLoading = false
            // 6. Process the API response.
            if response.status ?? false {
                self.addressModel = response // Assign the fetched products
          
            } else {
                self.errorMessage = "address fetch error" // Set error message from API
          
            }

        } catch {
            LoaderManager2.shared.hide()
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("address fetch error: \(error.localizedDescription)")
           // completion(false) // Signal failure
        }
    }
    
    func deleteAddress(addressId:String, completionHandle:@escaping(Bool) -> Void) async  {
        isLoading = true
        let endpoints = APIConstants.Endpoints.updateAddress + addressId
        do {
            let response: AddressResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endpoints,
                method: .delete, // Or .post, depending on your API
                responseType: AddressResponseModel.self
            )
            debugPrint("delete success: \(response)")
            isLoading = false
            // 6. Process the API response.
            if response.status ?? false {
                self.addressModel = response // Assign the fetched products
                completionHandle(true)
          
            } else {
                self.errorMessage = "delete fetch error" // Set error message from API
                completionHandle(false)
            }

        } catch {
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            completionHandle(false)
            debugPrint("delete fetch error: \(error.localizedDescription)")
           // completion(false) // Signal failure
        }
    }
}
