//
//  categoryViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Combine


@MainActor
class CategoriesViewModel: ObservableObject {

    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var category: CategoryResponseModel?
    
    func getCategory(completion: @escaping (Bool) -> Void) async {
          isLoading = true
          errorMessage = ""

          do {
              let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
                  endPoint: APIConstants.Endpoints.categories,
                  method: .get,
                  responseType: CategoryResponseModel.self
              )

              if response.status {
                  self.category = response
                  debugPrint("Category fetch success: \(response.message)")
                  completion(true)
              } else {
                  self.errorMessage = response.message
                  completion(false)
              }

          } catch {
              self.errorMessage = error.localizedDescription
              debugPrint("Category fetch error: \(error.localizedDescription)")
              completion(false)
          }

          isLoading = false
      }
 
}
