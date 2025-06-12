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
    @Published var subCategoryResponse: SubCategoryResponseModel?
    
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

              if response.status {
                  self.subCategoryResponse = response
                  debugPrint("get subcategory fetch success: \(response.message)")
                  completion(true)
              } else {
                  self.errorMessage = response.message
                  completion(false)
              }

          } catch {
              self.errorMessage = error.localizedDescription
              debugPrint(" get subcategory details fetch error: \(error.localizedDescription)")
              completion(false)
          }
          isLoading = false
      }
}
