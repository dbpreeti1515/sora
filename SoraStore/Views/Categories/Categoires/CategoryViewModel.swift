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
    @Published var categoryData: [CartCategory]? // Changed to store only the data array directly
    @Published private var currentPage = 1 // Current page number
    private let limit = 10 // Number of items per page

    // MARK: - State Flags
    @Published private var didLoadSuccessfullyOnce: Bool = false

    // MARK: - Task Management
    private var tasks: Set<Task<Void, Never>> = []

    // MARK: - Initialization
    init() {
        print("CategoriesViewModel initialized at ")
    }

    // MARK: - Deinitialization
    deinit {
      //  Task {
          //  await cancelAllTasks()
        //}
        print("CategoriesViewModel deinitialized at ")
         
    }

    func getCategory(forceRefresh: Bool = false, completion: @escaping (Bool) -> Void) async {
        // 1. Check if data was already loaded successfully and no force refresh is requested
        if !forceRefresh && didLoadSuccessfullyOnce && categoryData != nil && errorMessage.isEmpty {
            debugPrint("Category data already loaded successfully once. Skipping API call.")
            completion(true)
            return
        }

        guard !isLoading else {
            debugPrint("Already fetching category data. Skipping new fetch.")
            completion(false)
            return
        }

        isLoading = true
        errorMessage = ""

        defer {
            self.isLoading = false
            if self.categoryData != nil && self.errorMessage.isEmpty {
                self.didLoadSuccessfullyOnce = true
            } else {
                self.didLoadSuccessfullyOnce = false
            }
        }

        let task = Task {
            do {
                let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
                    endPoint: APIConstants.Endpoints.categories,
                    method: .get,
                    responseType: CategoryResponseModel.self
                )
                debugPrint("Category fetch success: \(response.message ?? "") at ")
                self.isLoading = false
                if response.status ?? false {
                    self.categoryData = response.data  // Store only the data array
                    completion(true)
                } else {
                    self.errorMessage = response.message ?? ""
                    completion(false)
                }
            } catch {
                self.errorMessage = error.localizedDescription
                debugPrint("Category fetch error: \(error.localizedDescription) at ")
                completion(false)
            }
        }
        tasks.insert(task)
    }

    /// Cancels all active tasks and clears data if needed.
    ///
    @MainActor
    func cancelAllTasks() {
        tasks.forEach { $0.cancel() }
        tasks.removeAll()
        if !didLoadSuccessfullyOnce { // Clear data only if not a successful load
            categoryData = nil
        }
        print("All tasks cancelled and data cleared (if applicable) at ")
    }
}
