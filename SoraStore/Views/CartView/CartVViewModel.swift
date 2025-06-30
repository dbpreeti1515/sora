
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
            isLoading = false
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
    
    func getGuestCartList() async {
        // Set loading state to true and clear any previous error message
        isLoading = true
        errorMessage = ""
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kCartGuestItems] = CoreDataManager.shared.convertCartItemsToJsonString()
        

        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.guestCart // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: CartResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .put,
                params,
                responseType: CartResponseModel.self // Ensure this matches your model struct name
            )

            // Check the status from the API response
            if response.status ?? false{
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
    
    func updateQuantity(quantity:String, productId:String, complationHandle:@escaping (_ response:CartResponseModel?, _ error:String?) -> Void) async {
      
        var params = [String:Any]()
        params[APIConstants.bodyParams.kProductId] = Int(productId)
        params[APIConstants.bodyParams.kquantity] = Int(quantity)
        
        
        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.updateCard + (self.cartResponseModel?.data?.cartId ?? "")
        // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: CartResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .put,
                params,
                responseType: CartResponseModel.self // Ensure this matches your model struct name
            )
            self.cartResponseModel?.data?.calculations = response.data?.calculations
            // Check the status from the API response
                    if response.status ?? false {
                        // Scenario 1: Quantity update successful according to API
                        self.cartResponseModel?.data?.calculations = response.data?.calculations
                        complationHandle(response, nil) // Signal success with the updated model

                        SnackBarManager.shared.show(
                            title: "Cart Updated",
                            message: response.message ?? "Item quantity updated successfully.",
                            type: .success
                        )
                    } else {
                        // Scenario 2: API reported a logical failure (e.g., item out of stock for that quantity)
                        let apiErrorMessage = response.message ?? "Could not update item quantity. Please try again."
                        complationHandle(nil, apiErrorMessage) // Signal failure with API's message

                        SnackBarManager.shared.show(
                            title: "Update Failed",
                            message: apiErrorMessage,
                            type: .error
                        )
                    }
            

        } catch {
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(nil, error.localizedDescription)
        }
    }
    
    func applyCouponCode(couponCode:String, complationHandle:@escaping (_ response:CartResponseModel?, _ error:String?) -> Void) async {
      
        var params = [String:Any]()
        params[APIConstants.bodyParams.kcouponCode] = couponCode
        
        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.applyCoupon +  (self.cartResponseModel?.data?.cartId ?? "")
        // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: CartResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                params,
                responseType: CartResponseModel.self // Ensure this matches your model struct name
            )
           // self.cartResponseModel?.data?.calculations = response.data?.calculations
            // Check the status from the API response
                   if response.status ?? false {
                       // Scenario 1: Coupon applied successfully according to API
                       self.cartResponseModel?.data?.calculations = response.data?.calculations
                       complationHandle(response, nil) // Signal success with the updated model

                       SnackBarManager.shared.show(
                           title: "Coupon Applied",
                           message: response.message ?? "Coupon applied successfully! Your discount is reflected.",
                           type: .success
                       )
                   } else {
                       // Scenario 2: API reported a logical failure (e.g., invalid code, expired, not applicable)
                       let apiErrorMessage = response.message ?? "Couldn't apply coupon. Please check the code."
                       complationHandle(nil, apiErrorMessage) // Signal failure with API's message

                       SnackBarManager.shared.show(
                           title: "Coupon Failed",
                           message: apiErrorMessage,
                           type: .error // This is a specific error reported by the API
                       )
                   }

        } catch {
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(nil, error.localizedDescription)
        }
    }
    
    func deleteProduct(productId:String, complationHandle:@escaping (_ response:CartResponseModel?, _ error:String?) -> Void) async {
        var params = [String:Any]()
        params[APIConstants.bodyParams.kProductId] = Int(productId)
        
        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.removeProduct + (self.cartResponseModel?.data?.cartId ?? "")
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
                   if response.status ?? false {
                       // Scenario 1: Product successfully removed according to API
                       // Note: You might want to update `self.cartResponseModel` here
                       // to reflect the removed product and updated calculations.
                       // For example: self.cartResponseModel = response
                       complationHandle(response, nil) // Signal success with the updated model

                       SnackBarManager.shared.show(
                           title: "Cart Updated",
                           message: response.message ?? "Item removed from cart.",
                           type: .success
                       )
                   } else {
                       // Scenario 2: API reported a logical failure (e.g., product not found in cart)
                       let apiErrorMessage = response.message ?? "Couldn't remove item. Please try again."
                       complationHandle(nil, apiErrorMessage) // Signal failure with API's message

                       SnackBarManager.shared.show(
                           title: "Removal Failed",
                           message: apiErrorMessage,
                           type: .error // This is a specific error reported by the API
                       )
                   }

        } catch {
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(nil, error.localizedDescription)
        }
    }
    
    func checkoutCard(paynebtStatus:String,transactionId:String, amount:Double, address_id:String,  complationHandle:@escaping (_ status:Bool) -> Void) async {
        var params = [String:Any]()
        params[APIConstants.bodyParams.kPaymentStatus] = paynebtStatus
        params[APIConstants.bodyParams.kTransactionId] = transactionId
        params[APIConstants.bodyParams.kAmount] = amount
        params[APIConstants.bodyParams.kaddressId] = 34
    
        LoaderManager.shared.show()
        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.checkout + (self.cartResponseModel?.data?.cartId ?? "")
        // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .put,
                params,
                responseType: AddToCartResponse.self // Ensure this matches your model struct name
            )
            LoaderManager.shared.hide()
            // Check the status from the API response
                   if response.status ?? false {
                       // Scenario 1: Checkout successful according to API
                       print("Checkout API call success: \(response.message ?? "")")
                       complationHandle(true) // Signal success

                       SnackBarManager.shared.show(
                           title: "Order Placed!",
                           message: response.message ?? "Your order has been placed successfully. Thank you!",
                           type: .success
                       )
                   } else {
                       // Scenario 2: API reported a logical failure (e.g., payment failed, item out of stock)
                       let apiErrorMessage = response.message ?? "Couldn't complete your order. Please try again."
                       print("Checkout API call failed: \(apiErrorMessage)")
                       complationHandle(false) // Signal failure

                       SnackBarManager.shared.show(
                           title: "Checkout Failed",
                           message: apiErrorMessage,
                           type: .error
                       )
                   }

        } catch {
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(false)
        }
    }
}

