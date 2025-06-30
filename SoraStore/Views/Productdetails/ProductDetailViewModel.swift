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
        LoaderManager.shared.show()
        do {
            let response: ProductDetailResponse = try await NetworkService.shared.performRequest(
                endPoint: "\(APIConstants.Endpoints.productDetails)\(id)",
                method: .get,
                responseType: ProductDetailResponse.self
            )
            LoaderManager.shared.hide()
            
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
            LoaderManager.shared.hide()
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
    
    func addToCard(product_id:String, attributesChoosen:[String:Any]) async {
        
        addTocarterrorMessage = ""
        let endUrl = APIConstants.Endpoints.addToCart + product_id
        var params = [String:Any]()
        params[APIConstants.bodyParams.kAttributesChoosen] = attributesChoosen.toJSONString()
        
        
          do {
              let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                params,
                responseType: AddToCartResponse.self
              )
              showSuccessToast = true
              
              if response.status ?? false {
                         // Scenario 1: Product successfully added to cart according to API
                         self.addCardResponse = response
                         debugPrint("Add to cart success: \(response.message ?? "")")
                         self.addTocarterrorMessage = response.message ?? "" // Store API message for internal use
                              if productDetail?.added_to_cart == "true" {
                                  productDetail?.added_to_cart = "false"
                              } else {
                                  productDetail?.added_to_cart = "true"
                              }

                         SnackBarManager.shared.show(
                             title: "Added to Cart!",
                             message: response.message ?? "Item successfully added to your cart.",
                             type: .success // Explicitly a success message
                         )
                     } else {
                         // Scenario 2: API reported a logical failure (e.g., out of stock, invalid attributes)
                         debugPrint("Add to cart error: \(response.message ?? "")")
                         let apiErrorMessage = response.message ?? "Couldn't add item to cart. Please try again."
                         self.addTocarterrorMessage = apiErrorMessage // Store API message or fallback

                         SnackBarManager.shared.show(
                             title: "Add to Cart Failed",
                             message: apiErrorMessage,
                             type: .error // This is a specific error reported by the API
                         )
                     }

          } catch {
              self.addTocarterrorMessage = error.localizedDescription
              debugPrint("get subcategory details fetch error: \(error.localizedDescription)")
             
          }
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
                  if productDetail?.wishlist_status == "true" {
                      productDetail?.wishlist_status = "false"
                  } else {
                      productDetail?.wishlist_status = "true"
                  }

                  debugPrint("Favorite/Card operation success: \(response.message ?? "")")
                  self.addTocarterrorMessage = response.message ?? "" // Store API message for internal use
                  
                  // Display a success message
                  SnackBarManager.shared.show(
                      title: "Success!",
                      message: response.message ?? "Item added to your list successfully.",
                      type: .success // Explicitly a success message
                  )
                  // If you uncommented 'completion(true)' in your original code, keep it here.

              } else {
                  // Scenario 2: API reported a logical failure
                  debugPrint("Favorite/Card operation error: \(response.message ?? "")")
                  let apiErrorMessage = response.message ?? "Couldn't complete the operation. Please try again."
                  self.addTocarterrorMessage = apiErrorMessage // Store API message or fallback

                  // Display an error message
                  SnackBarManager.shared.show(
                      title: "Operation Failed",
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
