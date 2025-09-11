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

    @Published var meta: PaginationModel?
    private var isLoadingMore = false
    @Published private(set) var currentPage = 1
    private let limit = 10
    @Published private var didLoadSuccessfullyOnce = false
    
    // MARK: - Reset and reload
    func resetAndReload(completion: @escaping (Bool) -> Void) async {
        currentPage = 1
        errorMessage = ""
        isLoading = false
        favoriteProducts?.removeAll()
        await getFavoriteProducts(forceRefresh: true, completion: completion)
    }
    // MARK: - Load next page
    func loadNextPage(completion: @escaping (Bool) -> Void) async {
        guard !isLoadingMore,
              let meta = meta,
              currentPage < (meta.totalPages ?? 0) else {
            completion(false)
            return
        }

        currentPage += 1
        isLoadingMore = true

        await getFavoriteProducts(forceRefresh: true) { success in
            self.isLoadingMore = false
            completion(success)
        }
    }
    
    func getFavoriteProducts(forceRefresh: Bool = false, completion: @escaping (Bool) -> Void) async {
        
        guard !isLoading else {
            debugPrint("⚠️ Already loading...")
            completion(false)
            return
        }

        if !forceRefresh,
           didLoadSuccessfullyOnce,
           !(favoriteProducts?.isEmpty ?? true),
           errorMessage.isEmpty {
            debugPrint("✅ Using cached category data.")
            completion(true)
            return
        }

        isLoading = true
        errorMessage = ""

        defer {
            self.isLoading = false
            self.didLoadSuccessfullyOnce = self.errorMessage.isEmpty && !(self.favoriteProducts?.isEmpty ?? true)
        }

        let apiUrl = "\(APIConstants.Endpoints.favoriteProducts)?limit=\(limit)&page=\(currentPage)"
        
        do {
            let response: FavoriteProductsResponseModel = try await NetworkService.shared.performRequest(
                endPoint: apiUrl,
                method: .get, // Or .post, depending on your API
                responseType: FavoriteProductsResponseModel.self
            )
            debugPrint("Favorite products fetch success: \(response.message ?? "")")

            self.meta = response.pagination

            if response.status == true, let newData = response.data {
                if self.currentPage == 1 {
                    self.favoriteProducts = newData
                } else {
                    self.favoriteProducts?.append(contentsOf: newData)
                }
                completion(true)
            } else {
                self.errorMessage = response.message ?? "Something went wrong"
                completion(false)
            }

        } catch {
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("Favorite products fetch error: \(error.localizedDescription)")
            completion(false) // Signal failure
        }
    }
}
