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

    // MARK: - State Flags
    @Published private var didLoadSuccessfullyOnce: Bool = false // Add this property

    func getCategory(forceRefresh: Bool = false, completion: @escaping (Bool) -> Void) async { // Add forceRefresh parameter
        // 1. Check if data was already loaded successfully and no force refresh is requested
        if !forceRefresh && didLoadSuccessfullyOnce && category != nil && errorMessage.isEmpty {
            debugPrint("Category data already loaded successfully once. Skipping API call.")
            completion(true) // Indicate success without making an API call
            return
        }

        guard !isLoading else { // Prevent multiple simultaneous calls
            debugPrint("Already fetching category data. Skipping new fetch.")
            completion(false) // Indicate that no new fetch was initiated
            return
        }

        isLoading = true
        errorMessage = ""

        defer { // Ensure isLoading is set to false and didLoadSuccessfullyOnce is updated regardless of outcome
            self.isLoading = false
            // Update didLoadSuccessfullyOnce based on the success of the current operation
            if self.category != nil && self.errorMessage.isEmpty {
                self.didLoadSuccessfullyOnce = true
            } else {
                self.didLoadSuccessfullyOnce = false // Reset if the last attempt failed
            }
        }

        do {
            let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.categories,
                method: .get,
                responseType: CategoryResponseModel.self
            )
            debugPrint("Category fetch success:!!!!!!!!!!!!!!!!!________________________________- \(response.message)")

            if response.status {
                self.category = response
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
    }
}

//@MainActor
//class CategoriesViewModel: ObservableObject {
//
//    @Published var errorMessage = ""
//    @Published var isLoading = false
//    @Published var category: CategoryResponseModel?
//    
//    func getCategory(completion: @escaping (Bool) -> Void) async {
//          isLoading = true
//          errorMessage = ""
//
//          do {
//              let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
//                  endPoint: APIConstants.Endpoints.categories,
//                  method: .get,
//                  responseType: CategoryResponseModel.self
//              )
//              debugPrint("Category fetch success:!!!!!!!!!!!!!!!!!________________________________- \(response.message)")
//
//              if response.status {
//                  self.category = response
//                  completion(true)
//              } else {
//                  self.errorMessage = response.message
//                  completion(false)
//              }
//
//          } catch {
//              self.errorMessage = error.localizedDescription
//              debugPrint("Category fetch error: \(error.localizedDescription)")
//              completion(false)
//          }
//
//          isLoading = false
//      }
// 
//}
