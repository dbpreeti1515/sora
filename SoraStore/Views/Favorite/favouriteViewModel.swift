//
//  favouriteViewModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 17/06/25.
//
import Foundation

@MainActor // Ensures all UI updates happen on the main thread
class FavoriteProductsViewModel: ObservableObject {

    // MARK: - Published Properties (State for the View)
    @Published var errorMessage: String = "" // To display any error messages
    @Published var isLoading: Bool = false    // To indicate if data is currently being fetched
    @Published var favoriteProducts: [ProductModel]? // To hold the fetched list of favorite products

    // MARK: - Internal State Flags
    // Tracks if data was successfully loaded at least once,
    // useful for preventing unnecessary API calls on subsequent view appearances.
    @Published private var didLoadSuccessfullyOnce: Bool = false

    
    func getFavoriteProducts(forceRefresh: Bool = false, completion: @escaping (Bool) -> Void) async {
        // 1. Check if data was already loaded successfully and no force refresh is requested.
        //    This prevents redundant API calls, improving performance and user experience.
//        if !forceRefresh && didLoadSuccessfullyOnce && favoriteProducts != nil && errorMessage.isEmpty {
//            debugPrint("Favorite products data already loaded successfully once. Skipping API call.")
//            completion(true) // Indicate success without making an API call
//            return
//        }
//
//        // 2. Prevent multiple simultaneous API calls for the same data.
//        //    If a fetch is already in progress, just exit.
//        guard !isLoading else {
//            debugPrint("Already fetching favorite products data. Skipping new fetch.")
//            completion(false) // Indicate that no new fetch was initiated
//            return
//        }
//
//        // 3. Set loading state and clear previous errors before starting the fetch.
//        isLoading = true
//        errorMessage = ""
//
//        // 4. `defer` block ensures that `isLoading` is set to false and
//        //    `didLoadSuccessfullyOnce` is updated regardless of the outcome (success or error).
//        defer {
//            self.isLoading = false
//            // Update `didLoadSuccessfullyOnce` based on the success of the current operation.
//            // If `favoriteProducts` is populated and there's no `errorMessage`, consider it a success.
//            if self.favoriteProducts != nil && self.errorMessage.isEmpty {
//                self.didLoadSuccessfullyOnce = true
//            } else {
//                self.didLoadSuccessfullyOnce = false // Reset if the last attempt failed
//            }
//        }

        do {
            // 5. Perform the actual network request using `NetworkService`.
            //    Replace `APIConstants.Endpoints.favoriteProducts` with your actual endpoint.
            //    Replace `FavoriteProductsResponseModel.self` with your actual response model type.
            let response: FavoriteProductsResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.favoriteProducts,
                method: .get, // Or .post, depending on your API
                responseType: FavoriteProductsResponseModel.self
            )
            debugPrint("Favorite products fetch success: \(response.message ?? "")")

            // 6. Process the API response.
            if response.status ?? false {
                self.favoriteProducts = response.data // Assign the fetched products
                completion(true) // Signal success
            } else {
                self.errorMessage = response.message ?? "" // Set error message from API
                completion(false) // Signal failure
            }

        } catch {
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("Favorite products fetch error: \(error.localizedDescription)")
            completion(false) // Signal failure
        }
    }
}
