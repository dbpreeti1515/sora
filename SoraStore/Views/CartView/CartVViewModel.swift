
//
//  CartVViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import Combine

@MainActor
class CartVViewModel: ObservableObject {

    // MARK: - Published Properties
    @Published var errorMessage: String = "" // Holds error messages for UI display
    @Published var isLoading: Bool = false    // Indicates if a network request is in progress
    @Published var isLoadingProduct: Bool = false // Specific loading state, if needed for individual product actions
    @Published var cartResponseModel: CartResponseModel? // Holds the fetched cart data (using the CartResponse model)

    // MARK: - Public Methods

    /// Fetches the user's cart details from the API.
    /// - Parameter completion: A closure indicating whether the fetch operation was successful (true) or failed (false).
    func getCartList() async {
        // Set loading state to true and clear any previous error message
        isLoading = true
        errorMessage = ""

        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.getToCart // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: CartResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: CartResponseModel.self // Ensure this matches your model struct name
            )

            // Check the status from the API response
            if response.status ?? false {
                // If successful, update the published cartResponseModel
                self.cartResponseModel = response
                // Log a success message
                debugPrint("Cart list fetched successfully: \(response.message ?? "")")
               // completion(true) // Indicate success
            } else {
                // If API reports an error, set the errorMessage
                self.errorMessage = response.message ?? ""
                // Log the API-reported error message
                debugPrint("Cart list fetch failed: \(response.message ?? "")")
              //  completion(false) // Indicate failure
            }

        } catch {
            // Catch and handle any network or decoding errors
            self.errorMessage = error.localizedDescription
            // Log the detailed error description
            debugPrint("Cart list fetch error: \(error.localizedDescription)")
            //completion(false) // Indicate failure
        }

        // Reset loading state after the request completes (success or failure)
        isLoading = false
    }
    
    func updateQuantity(cardId:String,quantity:String, productId:String, complationHandle:@escaping (_ response:CartResponseModel?, _ error:String?) -> Void) async {
      
        var params = [String:Any]()
        params[APIConstants.bodyParams.kProductId] = productId
        params[APIConstants.bodyParams.kquantity] = quantity
        
        
        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.updateCard + cardId
        // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: CartResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .put,
                params,
                responseType: CartResponseModel.self // Ensure this matches your model struct name
            )

            // Check the status from the API response
            complationHandle(response, nil)

        } catch {
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(nil, error.localizedDescription)
        }
    }
    
    func applyCouponCode(cardId:String, couponCode:String, complationHandle:@escaping (_ response:AddToCartResponse?, _ error:String?) -> Void) async {
      
        var params = [String:Any]()
        params[APIConstants.bodyParams.kProductId] = couponCode
        
        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.updateCard + cardId
        // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .put,
                params,
                responseType: AddToCartResponse.self // Ensure this matches your model struct name
            )

            // Check the status from the API response
            complationHandle(response, nil)

        } catch {
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(nil, error.localizedDescription)
        }
    }
}

