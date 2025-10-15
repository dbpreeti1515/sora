
//
//  CartVViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import Combine
import Foundation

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
             //   self.errorMessage = response.message ?? ""
                // Log the API-reported error message
                SnackBarManager.shared.show(
                    title: "",
                    message: response.message ?? "Item quantity updated successfully.",
                    type: .error
                )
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
        let cartItems =  CoreDataManager.shared.getAllCartItemsAsJSON()
        if !cartItems!.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = parseDoubleEncodedJSONString(cartItems ?? "")
        }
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
              //  self.errorMessage = response.message ?? ""
                // Log the API-reported error message
                SnackBarManager.shared.show(
                    title: "",
                    message: response.message ?? "Item quantity updated successfully.",
                    type: .error
                )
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
    
    func updateGuestCartDetails() async {
        // Set loading state to true and clear any previous error message
     //   isLoading = true
        errorMessage = ""
        
        var params = [String:Any]()
        let cartItems =  CoreDataManager.shared.getAllCartItemsAsJSON()
        if !cartItems!.isEmpty {
            params[APIConstants.bodyParams.kCartItems] = parseDoubleEncodedJSONString(cartItems ?? "")
        }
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
                self.cartResponseModel?.data?.calculations = response.data?.calculations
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
//isLoading = false
    }
    
    func parseDoubleEncodedJSONString(_ input: String) -> [[String: Any]]? {
        // Step 1: Convert the outer JSON string into `Data`
        guard let outerData = input.data(using: .utf8) else {
            print("❌ Cannot encode input string")
            return nil
        }

        do {
            // Step 2: Parse outer JSON string to get the inner string
            if let outerArray = try JSONSerialization.jsonObject(with: outerData, options: []) as? [[String: Any]] {
                // Now decode inner JSON string inside "attribute"
                var cleanedArray: [[String: Any]] = []
                for var item in outerArray {
                    
                    if let attributeString = item["attributes_choosen"] as? String, !attributeString.isEmpty,
                       let attributeData = attributeString.data(using: .utf8),
                       let attributeArray = try JSONSerialization.jsonObject(with: attributeData, options: []) as? [[String: Any]] {
                        item["attributes_choosen"] = attributeArray
                    } else {
                        item["attributes_choosen"] = ""
                    }
                    
                    cleanedArray.append(item)
                }
                return cleanedArray
            } else {
                print("❌ Not valid outer JSON array")
                return nil
            }
        } catch {
            print("❌ Failed to parse JSON: \(error)")
            return nil
        }
    }
    
    func updateQuantity(quantity:String, productId:String, attributed:[[String: Any]], complationHandle:@escaping (_ response:CartResponseModel?, _ error:String?) -> Void) async {
      
        var params = [String:Any]()
        params[APIConstants.bodyParams.kProductId] = Int(productId)
        params[APIConstants.bodyParams.kquantity] = Int(quantity)
        params[APIConstants.bodyParams.kAttributesChoosen] = attributed
        
        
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

//                        SnackBarManager.shared.show(
//                            title: "CartUpdated",
//                            message: response.message ?? "Item quantity updated successfully.",
//                            type: .success
//                        )
                    } else {
                        // Scenario 2: API reported a logical failure (e.g., item out of stock for that quantity)
                        let apiErrorMessage = response.message ?? "Could not update item quantity. Please try again."
                        complationHandle(nil, apiErrorMessage) // Signal failure with API's message

                        SnackBarManager.shared.show(
                            title: "updateFailed",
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
        LoaderManager.shared.show()
        do {
            // Perform the network request to get cart details
            let response: CartResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                params,
                responseType: CartResponseModel.self // Ensure this matches your model struct name
            )
            LoaderManager.shared.hide()
           // self.cartResponseModel?.data?.calculations = response.data?.calculations
            // Check the status from the API response
                   if response.status ?? false {
                       // Scenario 1: Coupon applied successfully according to API
                       self.cartResponseModel?.data?.calculations = response.data?.calculations
                       complationHandle(response, nil) // Signal success with the updated model

//                       SnackBarManager.shared.show(
//                           title: "couponApplied",
//                           message: response.message ?? "Coupon applied successfully! Your discount is reflected.",
//                           type: .success
//                       )
                   } else {
                       // Scenario 2: API reported a logical failure (e.g., invalid code, expired, not applicable)
                       let apiErrorMessage = response.message ?? "Couldn't apply coupon. Please check the code."
                       complationHandle(nil, apiErrorMessage) // Signal failure with API's message

                       SnackBarManager.shared.show(
                           title: "couponFailed",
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

//                       SnackBarManager.shared.show(
//                           title: "CartUpdated",
//                           message: response.message ?? "Item removed from cart.",
//                           type: .success
//                       )
                   } else {
                       // Scenario 2: API reported a logical failure (e.g., product not found in cart)
                       let apiErrorMessage = response.message ?? "Couldn't remove item. Please try again."
                       complationHandle(nil, apiErrorMessage) // Signal failure with API's message

                       SnackBarManager.shared.show(
                           title: "removalFailed",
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
    
    func checkoutCard(paynebtStatus:String,transactionId:String, amount:Double, address_id:String,  complationHandle:@escaping (_ status:Bool, _ response:AddToCartResponse?) -> Void) async {
        var params = [String:Any]()
        params[APIConstants.bodyParams.kPaymentStatus] = paynebtStatus
        params[APIConstants.bodyParams.kTransactionId] = transactionId
        params[APIConstants.bodyParams.kAmount] = amount
        params[APIConstants.bodyParams.kaddressId] = Int(address_id)
    
      //  LoaderManager.shared.show()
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
          //  LoaderManager.shared.hide()
            // Check the status from the API response
             BottomViewModel.shared.cartItemCount = 0
                   if response.status ?? false {
                       // Scenario 1: Checkout successful according to API
                       print("Checkout API call success: \(response.message ?? "")")
                       complationHandle(true, response) // Signal success
                     
                       SnackBarManager.shared.show(
                           title: "orderPlaced",
                           message: response.message ?? "Your order has been placed successfully. Thank you!",
                           type: .success
                       )
                   } else {
                       // Scenario 2: API reported a logical failure (e.g., payment failed, item out of stock)
                       let apiErrorMessage = response.message ?? "Couldn't complete your order. Please try again."
                       print("Checkout API call failed: \(apiErrorMessage)")
                       complationHandle(false, nil) // Signal failure

                       SnackBarManager.shared.show(
                           title: "checkoutFailed",
                           message: apiErrorMessage,
                           type: .error
                       )
                   }

        } catch {
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(false, nil)
        }
    }
    
    func guestCheckoutCard(paynebtStatus:String,transactionId:String, amount:Double, address:AddressModel?,  complationHandle:@escaping (_ status:Bool,_ response:AddToCartResponse? ) -> Void) async {
        var params = [String:Any]()
        params[APIConstants.bodyParams.kPaymentStatus] = paynebtStatus
        params[APIConstants.bodyParams.kTransactionId] = transactionId
        params[APIConstants.bodyParams.kAmount] = amount
        params[APIConstants.bodyParams.kName] = address?.name
        params[APIConstants.bodyParams.kPhoneNumber] = (address?.country_code ?? "").removeSpaces() +  (address?.phone_number ?? "").removeSpaces()
        params[APIConstants.bodyParams.kCity] = address?.city
        params[APIConstants.bodyParams.kArea] = address?.area
        params[APIConstants.bodyParams.kBlock] = address?.block
        params[APIConstants.bodyParams.kStreet] = address?.street
        params[APIConstants.bodyParams.kHouseNo] = address?.house_no
        if address?.additional_details == nil {
            params[APIConstants.bodyParams.kAdditionalDetails] = ""
        } else {
            params[APIConstants.bodyParams.kAdditionalDetails] = address?.additional_details ?? ""
        }
       
//        let cartItems =  CoreDataManager.shared.getAllCartItemsAsJSON()
//        if !cartItems!.isEmpty {
//            params[APIConstants.bodyParams.kproducts] = parseDoubleEncodedJSONString(cartItems ?? "")
//        }
    
      //  LoaderManager.shared.show()
        // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.guestCheckout
        // Assuming this constant holds the correct endpoint

        do {
            // Perform the network request to get cart details
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .put,
                params,
                responseType: AddToCartResponse.self // Ensure this matches your model struct name
            )
           // LoaderManager.shared.hide()
            // Check the status from the API response
            BottomViewModel.shared.cartItemCount = 0
                   if response.status ?? false {
                       // Scenario 1: Checkout successful according to API
                       print("Checkout API call success: \(response.message ?? "")")
                       complationHandle(true, response) // Signal success

                       SnackBarManager.shared.show(
                           title: "orderPlaced",
                           message: response.message ?? "Your order has been placed successfully. Thank you!",
                           type: .success
                       )
                   } else {
                       // Scenario 2: API reported a logical failure (e.g., payment failed, item out of stock)
                       let apiErrorMessage = response.message ?? "Couldn't complete your order. Please try again."
                       print("Checkout API call failed: \(apiErrorMessage)")
                       SnackBarManager.shared.show(
                           title: "checkoutFailed",
                           message: apiErrorMessage,
                           type: .error
                       )
                       complationHandle(false, response) // Signal failure

                   }

        } catch {
           
            // Catch and handle any network or decoding errors
            debugPrint("update quantity error: \(error.localizedDescription)")
            complationHandle(false, nil)
        }
    }
}

