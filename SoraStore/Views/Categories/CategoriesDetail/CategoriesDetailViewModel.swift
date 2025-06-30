//
//  CategoriesDetailViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//



import Combine


@MainActor
class CategoriesDetailViewModel: ObservableObject {

    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var isLoadingProduct = false
    @Published var subCategoryResponse: SubCategoryResponseModel?
    @Published var productResponse: ProductAPIResponseModel?
    // Add Card
    @Published var showSuccessToast: Bool = false
    @Published var addCardResponse: AddToCartResponse?
    @Published var addTocarterrorMessage = ""
    
    func getSubCategory(category_id:String,completion: @escaping (Bool) -> Void) async {
          isLoading = true
          errorMessage = ""
            let endUrl = APIConstants.Endpoints.subCategory + category_id
        
          do {
              let response: SubCategoryResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                  method: .get,
                  responseType: SubCategoryResponseModel.self
              )

              if response.status ?? false {
                  self.subCategoryResponse = response
                  debugPrint("get subcategory fetch success: \(response.message ?? "")")
                  completion(true)
              } else {
                  self.errorMessage = response.message ?? ""
                  completion(false)
              }

          } catch {
              self.errorMessage = error.localizedDescription
              debugPrint(" get subcategory details fetch error: \(error.localizedDescription)")
              completion(false)
          }
          isLoading = false
      }
    
    func getSubCategoryAccordingProductList(subCategory_id:String,completion: @escaping (Bool) -> Void) async {
         isLoadingProduct = true
          errorMessage = ""
            let endUrl = APIConstants.Endpoints.categoryAccordingProduct + subCategory_id
        
          do {
              let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                  method: .get,
                  responseType: ProductAPIResponseModel.self
              )

              if response.status ?? false {
                  self.productResponse = response
                  debugPrint("get subcategory fetch success: \(response.message ?? "")")
                  completion(true)
              } else {
                  self.errorMessage = response.message ?? ""
                  completion(false)
              }

          } catch {
              self.errorMessage = error.localizedDescription
              debugPrint(" get subcategory details fetch error: \(error.localizedDescription)")
              completion(false)
          }
        isLoadingProduct = false
      }
    
    func addToCard(product_id:String ,completion: @escaping (Bool) -> Void) async {
        
        addTocarterrorMessage = ""
        let endUrl = APIConstants.Endpoints.addToCart + product_id
        
          do {
              let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                responseType: AddToCartResponse.self
              )
              showSuccessToast = true

              if response.status ?? false {
                  self.addCardResponse = response
                  debugPrint("add to card success: \(response.message ?? "")")
                  completion(true)
              } else {
                  debugPrint("add to card error: \(response.message ?? "")")
                  self.addTocarterrorMessage = response.message ?? ""
                  completion(false)
              }

          } catch {
              self.addTocarterrorMessage = error.localizedDescription
              debugPrint("get subcategory details fetch error: \(error.localizedDescription)")
              completion(false)
          }
      }
}



