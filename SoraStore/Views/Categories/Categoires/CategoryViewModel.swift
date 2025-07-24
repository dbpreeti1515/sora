//
//  CategoriesViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import Combine

@MainActor
class CategoriesViewModel: ObservableObject {
    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var categoryData: [CategoryModel]? // Stores the list of categories
    @Published var meta: MetaModel?

    @Published private(set) var currentPage = 1
    private let limit = 10

    @Published private var didLoadSuccessfullyOnce = false
    private var isLoadingMore = false

    // MARK: - Reset and reload
    func resetAndReload(completion: @escaping (Bool) -> Void) async {
        currentPage = 1
        errorMessage = ""
        isLoading = false
        didLoadSuccessfullyOnce = false
        categoryData?.removeAll()
        await getCategory(forceRefresh: true, completion: completion)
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

        await getCategory(forceRefresh: true) { success in
            self.isLoadingMore = false
            completion(success)
        }
    }

    // MARK: - Fetch categories
    func getCategory(forceRefresh: Bool = false, completion: @escaping (Bool) -> Void) async {
        guard !isLoading else {
            debugPrint("⚠️ Already loading...")
            completion(false)
            return
        }

        if !forceRefresh,
           didLoadSuccessfullyOnce,
           !(categoryData?.isEmpty ?? true),
           errorMessage.isEmpty {
            debugPrint("✅ Using cached category data.")
            completion(true)
            return
        }

        isLoading = true
        errorMessage = ""

        defer {
            self.isLoading = false
            self.didLoadSuccessfullyOnce = self.errorMessage.isEmpty && !(self.categoryData?.isEmpty ?? true)
        }

        let apiUrl = "\(APIConstants.Endpoints.categories)?limit=\(limit)&page=\(currentPage)"

        do {
            let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
                endPoint: apiUrl,
                method: .get,
                responseType: CategoryResponseModel.self
            )

            debugPrint("✅ Category API Success: \(response.message ?? "")")

            self.meta = response.meta

            if response.status == true, let newData = response.data {
                if self.currentPage == 1 {
                    self.categoryData = newData
                } else {
                    self.categoryData?.append(contentsOf: newData)
                }
                completion(true)
            } else {
                self.errorMessage = response.message ?? "Something went wrong"
                completion(false)
            }

        } catch {
            self.errorMessage = error.localizedDescription
            debugPrint("❌ API Error: \(error.localizedDescription)")
            completion(false)
        }
    }
}
