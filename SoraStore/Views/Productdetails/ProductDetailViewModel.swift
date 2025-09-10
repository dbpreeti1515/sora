//
//  ProductDetailViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Combine

@MainActor
class ProductDetailViewModel: ObservableObject {
    @Published var productDetail: ProductDetail?
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    // Add Card
    @Published var showSuccessToast: Bool = false
    @Published var addCardResponse: AddToCartResponse?
    @Published var addTocarterrorMessage = ""

    func fetchProductDetail(id: Int) async {
        isLoading = true
        errorMessage = ""
        debugPrint("Product id \(id)")
        //LoaderManager.shared.show()
        do {
            let response: ProductDetailResponse = try await NetworkService.shared.performRequest(
                endPoint: "\(APIConstants.Endpoints.productDetails)\(id)",
                method: .get,
                responseType: ProductDetailResponse.self
            )
           // LoaderManager.shared.hide()
            
            if response.status ?? false {
                productDetail = response.data
                
                if SessionManager.shared.isGuest {
                    if let quantity = CoreDataManager.shared.getCartItemQuantity(productId: id.description) {
                        print("Already in cart: quantity = \(quantity)")
                            productDetail?.added_to_cart = "true"
                    } else {
                        print("First time adding")
                        productDetail?.added_to_cart = "false"
                    }
                } 
            } else {
                errorMessage = response.message ?? ""
            }
        } catch {
           // LoaderManager.shared.hide()
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
    
    func addToCart(product_id: String, attributesChoosen: [[String: Any]], quantity: String, completionHandle:@escaping(_ response:AddToCartResponse?)-> Void) async {
        addTocarterrorMessage = ""
        let endUrl = APIConstants.Endpoints.addToCart + product_id
        var params = [String: Any]()

        // Corrected line: Assign the entire attributesChoosen array directly
        // Assuming your `toJSON()` extension is defined for `[[String: Any]]`
//        var attributes = attributesChoosen
//        let list = attributes.removeFirst()
        
        //LoaderManager2.shared.show()
        // or if `params` can directly accept the array, you might not need .toJSON()
        params[APIConstants.bodyParams.kquantity] = quantity
        params[APIConstants.bodyParams.kAttributesChoosen] = attributesChoosen // Or directly: attributesChoosen

        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                params,
                responseType: AddToCartResponse.self
            )
          //  LoaderManager2.shared.hide()
            showSuccessToast = true
            self.addCardResponse = response
            
            if response.status ?? false {
                // Scenario 1: Product successfully added to cart according to API
               
                debugPrint("Add to cart success: \(response.message ?? "")")
                self.addTocarterrorMessage = response.message ?? ""

                // Toggle added_to_cart status
                if productDetail?.added_to_cart == "true" {
                    productDetail?.added_to_cart = "false"
                } else {
                    productDetail?.added_to_cart = "true"
                }

//                SnackBarManager.shared.show(
//                    title: "addedtoCart",
//                    message: response.message ?? "Item successfully added to your cart.",
//                    type: .success
//                )
            } else {
              //  self.addCardResponse = response
                // Scenario 2: API reported a logical failure (e.g., out of stock, invalid attributes)
                debugPrint("Add to cart error: \(response.message ?? "")")
                let apiErrorMessage = response.message ?? "Couldn't add item to cart. Please try again."
                self.addTocarterrorMessage = apiErrorMessage

                SnackBarManager.shared.show(
                    title: "addFailed",
                    message: apiErrorMessage,
                    type: .error
                )
            }
            
            completionHandle(response)

        } catch {
            self.addTocarterrorMessage = error.localizedDescription
            debugPrint("Add to cart fetch error: \(error.localizedDescription)")
            completionHandle(nil)
           
        }
       // LoaderManager2.shared.hide()
    }
    
    
    func addToCartNew(product_id: String, quantity: String) async {
        addTocarterrorMessage = ""
        let endUrl = APIConstants.Endpoints.addToCart + product_id
        var params = [String: Any]()
        params[APIConstants.bodyParams.kquantity] = quantity

        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                params,
                responseType: AddToCartResponse.self
            )
            LoaderManager2.shared.hide()
            showSuccessToast = true
            self.addCardResponse = response
            if response.status ?? false {
                //self.addCardResponse = response
//                SnackBarManager.shared.show(
//                    title: "addedtoCart",
//                    message: response.message ?? "Item successfully added to your cart.",
//                    type: .success
//                )
            } else {
                // Scenario 2: API reported a logical failure (e.g., out of stock, invalid attributes)
                debugPrint("Add to cart error: \(response.message ?? "")")
                let apiErrorMessage = response.message ?? "Couldn't add item to cart. Please try again."
                self.addTocarterrorMessage = apiErrorMessage

                SnackBarManager.shared.show(
                    title: "addFailed",
                    message: apiErrorMessage,
                    type: .error
                )
            }

        } catch {
            self.addTocarterrorMessage = error.localizedDescription
            debugPrint("Add to cart fetch error: \(error.localizedDescription)")
           
        }
        LoaderManager2.shared.hide()
    }
    
    func addToFavorite(product_id:String) async {
        addTocarterrorMessage = ""
        let endUrl = APIConstants.Endpoints.favoriteProducts 
        
        var params = [String:Any]()
        params[APIConstants.bodyParams.kProductId] = product_id
        
          do {
              let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                params,
                responseType: AddToCartResponse.self
              )
              
              showSuccessToast = true

              if response.status ?? false {
                  // Scenario 1: API reports success
                  self.addCardResponse = response
                  productDetail?.isfavourite?.toggle()

                  debugPrint("Favorite/Card operation success: \(response.message ?? "")")
                  self.addTocarterrorMessage = response.message ?? "" // Store API message for internal use
                  
                  // Display a success message
//                  SnackBarManager.shared.show(
//                      title: "success",
//                      message: response.message ?? "Item added to your list successfully.",
//                      type: .success // Explicitly a success message
//                  )
                  // If you uncommented 'completion(true)' in your original code, keep it here.

              } else {
                  // Scenario 2: API reported a logical failure
                  debugPrint("Favorite/Card operation error: \(response.message ?? "")")
                  let apiErrorMessage = response.message ?? "Couldn't complete the operation. Please try again."
                  self.addTocarterrorMessage = apiErrorMessage // Store API message or fallback

                  // Display an error message
                  SnackBarManager.shared.show(
                      title: "OperationFailed",
                      message: apiErrorMessage,
                      type: .error // This is a specific error reported by the API
                  )
                  // If you uncommented 'completion(false)' in your original code, keep it here.
              }
          } catch {
              self.addTocarterrorMessage = error.localizedDescription
              debugPrint("Favorite subcategory details fetch error: \(error.localizedDescription)")
              //completion(false)
          }
    }
}
