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
        do {
            let response: ProductDetailResponse = try await NetworkService.shared.performRequest(
                endPoint: "\(APIConstants.Endpoints.productDetails)\(id)",
                method: .get,
                responseType: ProductDetailResponse.self
            )

            if response.status {
                productDetail = response.data
            } else {
                errorMessage = response.message
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
    
    func addToCard(product_id:String, attributesChoosen:[String:Any] ,completion: @escaping (Bool) -> Void) async {
        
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

              if response.status {
                  self.addCardResponse = response
                  debugPrint("add to card success: \(response.message)")
                  self.addTocarterrorMessage = response.message
                  completion(true)
              } else {
                  debugPrint("add to card error: \(response.message)")
                  self.addTocarterrorMessage = response.message
                  completion(false)
              }

          } catch {
              self.addTocarterrorMessage = error.localizedDescription
              debugPrint("get subcategory details fetch error: \(error.localizedDescription)")
              completion(false)
          }
    }
    
    func addToFavorite(product_id:String, completion: @escaping (Bool) -> Void) async {
        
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

              if response.status {
                  self.addCardResponse = response
                  debugPrint("Favorite to card success: \(response.message)")
                  self.addTocarterrorMessage = response.message
                  completion(true)
              } else {
                  debugPrint("Favorite to card error: \(response.message)")
                  self.addTocarterrorMessage = response.message
                  completion(false)
              }

          } catch {
              self.addTocarterrorMessage = error.localizedDescription
              debugPrint("Favorite subcategory details fetch error: \(error.localizedDescription)")
              completion(false)
          }
    }
}
