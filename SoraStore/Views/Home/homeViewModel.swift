//
//  homeViewModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    @Published var headerBanners: [Banner1] = [] // New list for header banners
    @Published var middleBanners: [Banner1] = [] // New list for middle banners    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published private var didLoadSuccessfullyOnce = false // Renamed and re-purposed flag

    // Method to fetch the banner data from the API
    @MainActor
      func getBannerData(forceRefresh: Bool = false) async { // Added forceRefresh parameter
          // 1. Prevent concurrent fetches if one is already in progress
          guard !isLoading else {
              print("Banner data is already loading. Skipping new fetch.")
              return
          }
          print("DEBUG: forceRefresh: \(forceRefresh)")
                     print("DEBUG: didLoadSuccessfullyOnce: \(didLoadSuccessfullyOnce)")
                     print("DEBUG: headerBanners.isEmpty: \(headerBanners.isEmpty)")
                     print("DEBUG: middleBanners.isEmpty: \(middleBanners.isEmpty)")
                     print("DEBUG: errorMessage: \(errorMessage ?? "nil")")
  
          if !forceRefresh && didLoadSuccessfullyOnce && (!headerBanners.isEmpty || !middleBanners.isEmpty) && errorMessage == nil {
              print("Banners already loaded and present. Skipping API call (not forced refresh).")
              return
          }

          isLoading = true
          errorMessage = nil // Clear previous error messages when starting a new fetch
          
          defer {
              self.isLoading = false // Ensure loading state is reset regardless of success or failure
          }


          do {
              let response: BannerResponse = try await NetworkService.shared.performRequest(
                            endPoint: APIConstants.Endpoints.banner,  // Replace with actual endpoint
                            method: .get,  // Assuming GET request for banners
                            responseType: BannerResponse.self
                        )
                        

              print("Banner Fetch Success: \(response.data.count) banners received.")

              if response.status {
                  // Populate the two new lists directly
                  self.headerBanners = response.data.filter { $0.type == "Header" }
                  self.middleBanners = response.data.filter { $0.type == "Middle" }
                  self.didLoadSuccessfullyOnce = true // Mark as loaded on successful fetch
              } else {
                  // If API status is false, display the message from the API
                  self.errorMessage = response.message
                  print("API reported success:false with message: \(response.message)")
                  self.didLoadSuccessfullyOnce = false // If API reports false status, data is not considered truly loaded
              }
          } catch {
              self.errorMessage = error.localizedDescription
              print("Banner Fetch Failed with NetworkError: \(error.localizedDescription) (Underlying: \(error))")

              self.didLoadSuccessfullyOnce = false // Reset flag if fetch fails, so it tries again on next appear/retry
          }
      }
    
    
    
    
    
    @Published var categoryErrorMessage = ""

    @Published var category: CategoryResponseModel?
    
    func getCategory(completion: @escaping (Bool) -> Void) async {
          isLoading = true
        categoryErrorMessage = ""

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
                  self.categoryErrorMessage = response.message
                  completion(false)
              }

          } catch {
              self.categoryErrorMessage = error.localizedDescription
              debugPrint("Category fetch error: \(error.localizedDescription)")
              completion(false)
          }

          isLoading = false
      }
}





//    @MainActor
//    func getBannerData(completion: @escaping (Bool) -> Void) async {
//        isLoading = true
//        errorMessage = ""
//        
//        do {
//            // API request parameters
//            let params: [String: Any] = [:]  // Add any required parameters for the API if needed
//            
//            // Make network request
//            let response: BannerResponse = try await NetworkService.shared.performRequest(
//                endPoint: APIConstants.Endpoints.banner,  // Replace with actual endpoint
//                method: .get,  // Assuming GET request for banners
//                responseType: BannerResponse.self
//            )
//            
//            print("Banner Fetch Success: \(response)")
//            self.isLoading = false
//            
//            if response.status {
//                // Store banner data
//                self.banners = response.data
//                completion(true)
//            } else {
//                self.errorMessage = response.message
//                completion(false)
//            }
//            
//        } catch {
//            print("Banner Fetch Failed: \(error.localizedDescription)")
//            self.errorMessage = "Banner Fetch Failed: \(error.localizedDescription)"
//            self.isLoading = false
//            completion(false)
//        }
//    }

