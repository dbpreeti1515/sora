//
//  homeViewModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//

import Foundation
import Combine


@MainActor
class HomeViewModel: ObservableObject {

    // MARK: - Data Properties
    @Published var headerBanners: [Banner1] = []
    @Published var middleBanners: [Banner1] = []
    @Published var categories: [CartCategory] = []
    @Published var homeCategoryProducts: [HomeCategoryModel] = []
    @Published var brands: [Brand1] = []

    // MARK: - Loading States
    @Published var isLoading: Bool = false
    @Published var isLoadingBannerData: Bool = false
    @Published var isLoadingCategoryData: Bool = false
    @Published var isLoadingHomeCategoryProductsData: Bool = false
    @Published var isLoadingBrandData: Bool = false

    // MARK: - Error Messages
    @Published var errorMessage: String?
    @Published var categoryErrorMessage: String = ""
    @Published var homeCategoryProductsErrorMessage: String?
    @Published var brandErrorMessage: String?

    // MARK: - State Flags
    @Published private var didLoadSuccessfullyOnce: Bool = false

    // MARK: - Public Fetch Method (Orchestrator)
    func fetchAllData(forceRefresh: Bool = false) async {
        guard !isLoading else {
            print("Already fetching all home data. Skipping new overall fetch.")
            return
        }

        if !forceRefresh && didLoadSuccessfullyOnce &&
            (!headerBanners.isEmpty || !middleBanners.isEmpty) &&
            !categories.isEmpty &&
            !homeCategoryProducts.isEmpty &&
            !brands.isEmpty &&
            errorMessage == nil &&
            categoryErrorMessage.isEmpty &&
            homeCategoryProductsErrorMessage == nil &&
            brandErrorMessage == nil {
            print("All home data already loaded successfully. Skipping API calls (not forced refresh).")
            return
        }

        isLoading = true
        errorMessage = nil
        categoryErrorMessage = ""
        homeCategoryProductsErrorMessage = nil
        brandErrorMessage = nil

        defer {
            self.isLoading = false
            self.didLoadSuccessfullyOnce =
                !self.headerBanners.isEmpty &&
                !self.categories.isEmpty &&
                !self.homeCategoryProducts.isEmpty &&
                !self.brands.isEmpty &&
                self.errorMessage == nil &&
                self.categoryErrorMessage.isEmpty &&
                self.homeCategoryProductsErrorMessage == nil &&
                self.brandErrorMessage == nil
        }

        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.getBannerData() }
            group.addTask { await self.getCategory() }
            group.addTask { await self.getHomeCategoryProducts() }
            group.addTask { await self.getBrands() }
        }
    }

    // MARK: - Individual Fetch Methods

    private func getBannerData() async {
        isLoadingBannerData = true
        errorMessage = nil

        defer { self.isLoadingBannerData = false }

        do {
            let response: BannerResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.banner,
                method: .get,
                responseType: BannerResponse.self
            )

            print("Banner Fetch Success: \(response.data.count) banners received.")

            if response.status {
                self.headerBanners = response.data.filter { $0.type == "Header" }
                self.middleBanners = response.data.filter { $0.type == "Middle" }
            } else {
                self.errorMessage = response.message
                print("API reported success:false for banners with message: \(response.message)")
            }
        } catch {
            self.errorMessage = error.localizedDescription
            print("Banner Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    func getCategory() async {
        isLoadingCategoryData = true
        categoryErrorMessage = ""

        defer { isLoadingCategoryData = false }

        do {
            let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.categories,
                method: .get,
                responseType: CategoryResponseModel.self
            )

            if response.status {
                self.categories = response.data ?? []
            } else {
                self.categoryErrorMessage = response.message
                debugPrint("API reported success:false for categories with message: \(response.message)")
            }
        } catch {
            self.categoryErrorMessage = error.localizedDescription
            debugPrint("Category fetch error: \(error.localizedDescription)")
        }
    }

    func getHomeCategoryProducts() async {
        isLoadingHomeCategoryProductsData = true
        homeCategoryProductsErrorMessage = nil

        defer { self.isLoadingHomeCategoryProductsData = false }

        do {
            let response: HomeCategoriesResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.homeCategoriesProducts,
                method: .get,
                responseType: HomeCategoriesResponse.self
            )

            print("Home Category Products Fetch Success: \(response.data.count) home categories received.")

            if response.status {
                self.homeCategoryProducts = response.data
            } else {
                self.homeCategoryProductsErrorMessage = response.message
                print("API reported success:false for home category products with message: \(response.message)")
            }
        } catch {
            self.homeCategoryProductsErrorMessage = error.localizedDescription
            print("Home Category Products Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    // MARK: - New Method for Brands
    func getBrands() async {
        isLoadingBrandData = true
        brandErrorMessage = nil

        defer { self.isLoadingBrandData = false }

        do {
            let response: BrandsResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.brands, // Ensure this is defined correctly
                method: .get,
                responseType: BrandsResponse.self
            )

            print("Brands Fetch Success: \(response.data.count) brands received.")

            if response.status {
                self.brands = response.data
            } else {
                self.brandErrorMessage = response.message
                print("API reported success:false for brands with message: \(response.message)")
            }
        } catch {
            self.brandErrorMessage = error.localizedDescription
            print("Brands Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }
}













//class HomeViewModel: ObservableObject {
//
//    // MARK: - Data Properties
//    @Published var headerBanners: [Banner1] = []
//    @Published var middleBanners: [Banner1] = []
//    @Published var categories: [CartCategory] = [] // Existing category list
//
//    // New property for home category products
//    @Published var homeCategoryProducts: [HomeCategoryModel] = []
//
//
//    // MARK: - Loading States
//    @Published var isLoading: Bool = false // Parent/Global loading state
//    @Published var isLoadingBannerData: Bool = false // Sub-loading for banners
//    @Published var isLoadingCategoryData: Bool = false // Sub-loading for categories
//    // New sub-loading for home category products
//    @Published var isLoadingHomeCategoryProductsData: Bool = false
//
//
//    // MARK: - Error Messages
//    @Published var errorMessage: String? // Error specific to banner fetches
//    @Published var categoryErrorMessage: String = "" // Error specific to category fetches
//    // New error message for home category products
//    @Published var homeCategoryProductsErrorMessage: String?
//
//    // MARK: - State Flags
//    @Published private var didLoadSuccessfullyOnce: Bool = false // Tracks if ALL essential data loaded successfully at least once
//
//    // MARK: - Public Fetch Method (Orchestrator)
//
//    /// Fetches all essential data (banners, categories, and home category products) for the home screen.
//    /// - Parameter forceRefresh: If true, data will be fetched regardless of previous successful loads.
//    func fetchAllData(forceRefresh: Bool = false) async {
//        // 1. Prevent concurrent *overall* fetches if one is already in progress
//        guard !isLoading else {
//            print("Already fetching all home data. Skipping new overall fetch.")
//            return
//        }
//
//        // 2. If not forcing a refresh and data was previously loaded successfully, skip API calls
//        if !forceRefresh && didLoadSuccessfullyOnce &&
//            (!headerBanners.isEmpty || !middleBanners.isEmpty) && // Check if banners are present
//            !categories.isEmpty && // Check if categories are present
//            !homeCategoryProducts.isEmpty && // Check if home category products are present
//            errorMessage == nil && categoryErrorMessage.isEmpty && homeCategoryProductsErrorMessage == nil { // Check if no existing errors
//            print("All home data already loaded successfully. Skipping API calls (not forced refresh).")
//            return
//        }
//
//        // 3. Set global loading state and clear previous errors
//        isLoading = true
//        errorMessage = nil // Clear general error for banner fetches
//        categoryErrorMessage = "" // Clear specific error for category fetches
//        homeCategoryProductsErrorMessage = nil // Clear specific error for home category products
//
//        // 4. Ensure global loading is reset and `didLoadSuccessfullyOnce` is updated
//        //    after all concurrent tasks complete.
//        defer {
//            self.isLoading = false
//            // Mark as loaded successfully only if all data sets are available
//            // and there are no current errors for any section.
//            self.didLoadSuccessfullyOnce = !self.headerBanners.isEmpty &&
//                                           !self.categories.isEmpty &&
//                                           !self.homeCategoryProducts.isEmpty &&
//                                           self.errorMessage == nil && self.categoryErrorMessage.isEmpty &&
//                                           self.homeCategoryProductsErrorMessage == nil
//        }
//
//        // 5. Fetch all data concurrently using a TaskGroup for efficiency
//        await withTaskGroup(of: Void.self) { group in
//            group.addTask { await self.getBannerData() }
//            group.addTask { await self.getCategory() }
//            group.addTask { await self.getHomeCategoryProducts() } // Add the new method
//        }
//    }
//
//    // MARK: - Individual Fetch Methods (Called by fetchAllData)
//
//    /// Fetches banner data from the API.
//    private func getBannerData() async {
//        isLoadingBannerData = true
//        errorMessage = nil
//
//        defer { self.isLoadingBannerData = false }
//
//        do {
//            let response: BannerResponse = try await NetworkService.shared.performRequest(
//                endPoint: APIConstants.Endpoints.banner,
//                method: .get,
//                responseType: BannerResponse.self
//            )
//
//            print("Banner Fetch Success: \(response.data.count) banners received.")
//
//            if response.status {
//                self.headerBanners = response.data.filter { $0.type == "Header" }
//                self.middleBanners = response.data.filter { $0.type == "Middle" }
//            } else {
//                self.errorMessage = response.message
//                print("API reported success:false for banners with message: \(response.message)")
//            }
//        } catch {
//            self.errorMessage = error.localizedDescription
//            print("Banner Fetch Failed with NetworkError: \(error.localizedDescription)")
//        }
//    }
//
//    /// Fetches main category data from the API.
//    func getCategory() async {
//        isLoadingCategoryData = true
//        categoryErrorMessage = ""
//
//        defer { self.isLoadingCategoryData = false }
//
//        do {
//            let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
//                endPoint: APIConstants.Endpoints.categories,
//                method: .get,
//                responseType: CategoryResponseModel.self
//            )
//
//            if response.status {
//                self.categories = response.data ?? []
//            } else {
//                self.categoryErrorMessage = response.message
//                debugPrint("API reported success:false for categories with message: \(response.message)")
//            }
//        } catch {
//            self.categoryErrorMessage = error.localizedDescription
//            debugPrint("Category fetch error: \(error.localizedDescription)")
//        }
//    }
//
//    /// New method: Fetches product listings grouped by home categories from the API.
//    func getHomeCategoryProducts() async {
//        print("Category fetch success______________________________________________________________: ")
//
//        isLoadingHomeCategoryProductsData = true
//        homeCategoryProductsErrorMessage = nil // Clear previous error
//
//        defer {
//            self.isLoadingHomeCategoryProductsData = false // Ensure loading state is reset
//        }
//
//        do {
//            let response: HomeCategoriesResponse = try await NetworkService.shared.performRequest(
//                endPoint: APIConstants.Endpoints.homeCategoriesProducts, // You'll need to define this endpoint
//                method: .get,
//                responseType: HomeCategoriesResponse.self
//            )
//
//            print("Home Category Products Fetch Success: \(response.data.count) home categories received.")
//
//            if response.status {
//                self.homeCategoryProducts = response.data
//            } else {
//                self.homeCategoryProductsErrorMessage = response.message
//                print("API reported success:false for home category products with message: \(response.message)")
//            }
//        } catch {
//            self.homeCategoryProductsErrorMessage = error.localizedDescription
//            print("Home Category Products Fetch Failed with NetworkError: \(error.localizedDescription)")
//        }
//    }
//}
















//class HomeViewModel: ObservableObject {
//
//    // MARK: - Data Properties
//    @Published var headerBanners: [Banner1] = []
//    @Published var middleBanners: [Banner1] = []
//    @Published var categories: [CartCategory] = []
//
//    // MARK: - Loading States
//    @Published var isLoading: Bool = false // Parent/Global loading state
//    @Published var isLoadingBannerData: Bool = false // Sub-loading for banners
//    @Published var isLoadingCategoryData: Bool = false // Sub-loading for categories
//
//    // MARK: - Error Messages
//    @Published var errorMessage: String? // Error specific to banner fetches
//    @Published var categoryErrorMessage: String = "" // Error specific to category fetches
//
//    // MARK: - State Flags
//    @Published private var didLoadSuccessfullyOnce: Bool = false // Tracks if ALL essential data loaded successfully at least once
//
//    // MARK: - Public Fetch Method (Orchestrator)
//
//    /// Fetches all essential data (banners and categories) for the home screen.
//    /// - Parameter forceRefresh: If true, data will be fetched regardless of previous successful loads.
//    func fetchAllData(forceRefresh: Bool = false) async {
//        // 1. Prevent concurrent *overall* fetches if one is already in progress
//        guard !isLoading else {
//            print("Already fetching all home data. Skipping new overall fetch.")
//            return
//        }
//
//        // 2. If not forcing a refresh and data was previously loaded successfully, skip API calls
//        if !forceRefresh && didLoadSuccessfullyOnce &&
//           (!headerBanners.isEmpty || !middleBanners.isEmpty) && // Check if banners are present
//           !categories.isEmpty && // Check if categories are present
//           errorMessage == nil && categoryErrorMessage.isEmpty { // Check if no existing errors
//            print("All home data already loaded successfully. Skipping API calls (not forced refresh).")
//            return
//        }
//
//        // 3. Set global loading state and clear previous errors
//        isLoading = true
//        errorMessage = nil // Clear general error for banner fetches
//        categoryErrorMessage = "" // Clear specific error for category fetches
//
//        // 4. Ensure global loading is reset and `didLoadSuccessfullyOnce` is updated
//        //    after all concurrent tasks complete.
//        defer {
//            self.isLoading = false
//            // Mark as loaded successfully only if both banner and category data are available
//            // and there are no current errors for either section.
//            self.didLoadSuccessfullyOnce = !self.headerBanners.isEmpty &&
//                                           !self.categories.isEmpty &&
//                                           self.errorMessage == nil && self.categoryErrorMessage.isEmpty
//        }
//
//        // 5. Fetch banners and categories concurrently using a TaskGroup for efficiency
//        await withTaskGroup(of: Void.self) { group in
//            group.addTask { await self.getBannerData() }
//            group.addTask { await self.getCategory() }
//        }
//    }
//
//    // MARK: - Individual Fetch Methods (Called by fetchAllData)
//
//    /// Fetches banner data from the API.
//    private func getBannerData() async {
//        // Set sub-loading state for banners
//        isLoadingBannerData = true
//        errorMessage = nil // Clear previous banner error
//
//        defer {
//            self.isLoadingBannerData = false // Ensure sub-loading state is reset
//        }
//
//        do {
//            let response: BannerResponse = try await NetworkService.shared.performRequest(
//                endPoint: APIConstants.Endpoints.banner,
//                method: .get,
//                responseType: BannerResponse.self
//            )
//
//            print("Banner Fetch Success: \(response.data.count) banners received.")
//
//            if response.status {
//                self.headerBanners = response.data.filter { $0.type == "Header" }
//                self.middleBanners = response.data.filter { $0.type == "Middle" }
//            } else {
//                self.errorMessage = response.message // Set banner-specific error
//                print("API reported success:false for banners with message: \(response.message)")
//            }
//        } catch {
//            self.errorMessage = error.localizedDescription // Set banner-specific error
//            print("Banner Fetch Failed with NetworkError: \(error.localizedDescription)")
//        }
//    }
//
//    /// Fetches category data from the API.
//    func getCategory() async {
//        // Set sub-loading state for categories
//        isLoadingCategoryData = true
//        categoryErrorMessage = "" // Clear previous category error
//
//        defer {
//            self.isLoadingCategoryData = false // Ensure sub-loading state is reset
//        }
//
//        do {
//            let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
//                endPoint: APIConstants.Endpoints.categories,
//                method: .get,
//                responseType: CategoryResponseModel.self
//            )
//
//            if response.status {
//
//                self.categories = response.data ?? [] // Populate the categories array
//                debugPrint("Category fetch success: \(response.message)")
//            } else {
//                self.categoryErrorMessage = response.message // Set category-specific error
//                debugPrint("API reported success:false for categories with message: \(response.message)")
//            }
//        } catch {
//            self.categoryErrorMessage = error.localizedDescription // Set category-specific error
//            debugPrint("Category fetch error: \(error.localizedDescription)")
//        }
//    }
//}
//import Foundation
//import Combine
//@MainActor
//class HomeViewModel: ObservableObject {
//    
//    
//
//    
////    
////    
////    func fetchAllData(forceRefresh: Bool = false) async{
////        
////        isLoading = true;
////        isLoadingCategory = true;
////        
////        await getBannerData(forceRefresh: forceRefresh)
////        await getCategory()
////    }
////    
////    
////    
//    
//    
//    @Published var headerBanners: [Banner1] = [] // New list for header banners
//    @Published var middleBanners: [Banner1] = [] // New list for middle banners    @Published var isLoading = false
//    @Published var errorMessage: String?
//    @Published var isLoading = false
//    @Published private var didLoadSuccessfullyOnce = false // Renamed and re-purposed flag
//    @Published var categoryErrorMessage = ""
//    @Published var category: CategoryResponseModel?
//    @Published var isLoadingCategory = false
//    // Method to fetch the banner data from the API
//
//      func getBannerData(forceRefresh: Bool = false) async { // Added forceRefresh parameter
//          // 1. Prevent concurrent fetches if one is already in progress
//          guard !isLoading else {
//              print("Banner data is already loading. Skipping new fetch.")
//              return
//          }
//          print("DEBUG: forceRefresh: \(forceRefresh)")
//                     print("DEBUG: didLoadSuccessfullyOnce: \(didLoadSuccessfullyOnce)")
//                     print("DEBUG: headerBanners.isEmpty: \(headerBanners.isEmpty)")
//                     print("DEBUG: middleBanners.isEmpty: \(middleBanners.isEmpty)")
//                     print("DEBUG: errorMessage: \(errorMessage ?? "nil")")
//  
//          if !forceRefresh && didLoadSuccessfullyOnce && (!headerBanners.isEmpty || !middleBanners.isEmpty) && errorMessage == nil {
//              print("Banners already loaded and present. Skipping API call (not forced refresh).")
//              return
//          }
//
//          isLoading = true
//          errorMessage = nil // Clear previous error messages when starting a new fetch
//          
//          defer {
//              self.isLoading = false // Ensure loading state is reset regardless of success or failure
//          }
//          do {
//              let response: BannerResponse = try await NetworkService.shared.performRequest(
//                            endPoint: APIConstants.Endpoints.banner,  // Replace with actual endpoint
//                            method: .get,  // Assuming GET request for banners
//                            responseType: BannerResponse.self
//                        )
//                        
//
//              print("Banner Fetch Success: \(response.data.count) banners received.")
//
//              if response.status {
//                  // Populate the two new lists directly
//                  self.headerBanners = response.data.filter { $0.type == "Header" }
//                  self.middleBanners = response.data.filter { $0.type == "Middle" }
//                  self.didLoadSuccessfullyOnce = true // Mark as loaded on successful fetch
//              } else {
//                  // If API status is false, display the message from the API
//                  self.errorMessage = response.message
//                  print("API reported success:false with message: \(response.message)")
//                  self.didLoadSuccessfullyOnce = false // If API reports false status, data is not considered truly loaded
//              }
//          } catch {
//              self.errorMessage = error.localizedDescription
//              print("Banner Fetch Failed with NetworkError: \(error.localizedDescription) (Underlying: \(error))")
//
//              self.didLoadSuccessfullyOnce = false // Reset flag if fetch fails, so it tries again on next appear/retry
//          }
//      }
//    
//    
//    
//    
////    @Published var categories: [CartCategory] = []
//
//
//    // ... (rest of your HomeViewModel code)
//
//    func getCategory() async {
//        isLoadingCategory = true // Set loading to true at the start
//        categoryErrorMessage = "" // Clear any previous error
//
//        do {
//            let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
//                endPoint: APIConstants.Endpoints.categories,
//                method: .get,
//                responseType: CategoryResponseModel.self
//            )
//
//            if response.status {
//                self.category = response
////                self.categories = response.data ?? []
//                debugPrint("Category fetch success: \(response.message)")
////                completion(true)
//            } else {
//                self.categoryErrorMessage = response.message
////                completion(false)
//            }
//
//        } catch {
//            self.categoryErrorMessage = error.localizedDescription
//            debugPrint("Category fetch error: \(error.localizedDescription)")
////            completion(false)
//        }
//
//        isLoadingCategory = false // Set loading to false at the end, regardless of success or failure
//    }
//    
//    
//    
//    
//    
//    func fetchAllData(forceRefresh: Bool = false) async {
//           // Prevent concurrent fetches if already loading
//           guard !isLoading else {
//               print("Already fetching all data. Skipping new fetch.")
//               return
//           }
//
//           // If not forcing refresh and data was loaded successfully once, skip API calls
//           if !forceRefresh && didLoadSuccessfullyOnce {
//               print("All data already loaded successfully. Skipping API calls (not forced refresh).")
//               return
//           }
//
//           isLoading = true // Start global loading indicator
//           errorMessage = nil // Clear previous general errors
//           categoryErrorMessage = "" // Clear previous category errors
//
//           // Using a `defer` block to ensure `isLoading` is reset,
//           // and `didLoadSuccessfullyOnce` is updated based on overall success.
//           defer {
//               self.isLoading = false
//               // Update didLoadSuccessfullyOnce based on whether both data sets are available and no errors
//               self.didLoadSuccessfullyOnce = !self.headerBanners.isEmpty && !self.middleBanners.isEmpty &&
//               ((self.category?.data ?? []).isEmpty ) &&
//                                              self.errorMessage == nil && self.categoryErrorMessage.isEmpty
//           }
//
//           // Fetch banners and categories concurrently for efficiency
//           await withTaskGroup(of: Void.self) { group in
//               group.addTask { await self.getBannerData() }
//               group.addTask { await self.getCategory() }
//           }
//       }
//}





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

