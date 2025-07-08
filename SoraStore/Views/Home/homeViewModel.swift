import Foundation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Data Properties
    @Published var headerBanners: [Banner1]?
    @Published var middleBanners: [Banner1]?
    @Published var categories: [CartCategory]?
    @Published var homeCategoryProducts: [HomeCategoryModel]?
    @Published var brands: [Brand1]?

    // MARK: - Loading States
    @Published var isLoading: Bool = false
    @Published var isLoadingBannerData: Bool = false
    @Published var isLoadingCategoryData: Bool = false
    @Published var isLoadingHomeCategoryProductsData: Bool = false
    @Published var isLoadingBrandData: Bool = false

    // MARK: - Error Messages
    @Published var errorMessages: String = "" // Consolidated error messages

    // MARK: - State Flags
    @Published private var didLoadSuccessfullyOnce: Bool = false

    // MARK: - Task Management
    private var tasks: Set<Task<(), Never>> = []

    // MARK: - Initialization
    init() {
        print("HomeViewModel initialized")
    }

    // MARK: - Deinitialization
    deinit {
//        Task {
//            await cancelAllTasks()
//        }
      
        print("HomeViewModel deinitialized")
    }

    // MARK: - Public Fetch Method (Orchestrator)
    func fetchAllData(forceRefresh: Bool = false) async {
        guard !isLoading else {
            print("Already fetching all home data. Skipping new overall fetch.")
            return
        }

        if !forceRefresh && didLoadSuccessfullyOnce && !hasDataChanged() {
            print("All home data already loaded successfully. Skipping API calls (not forced refresh).")
            return
        }

        cancelAllTasks()

        isLoading = true
        errorMessages = ""  // Clear all errors

        defer {
            isLoading = false
            didLoadSuccessfullyOnce = hasDataLoadedSuccessfully()
        }

        let task = Task {
            await withTaskGroup(of: Void.self) { [weak self] group in
                guard let self = self else { return }
                group.addTask { await self.getBannerData() }
                group.addTask { await self.getCategory() }
                group.addTask { await self.getHomeCategoryProducts() }
                group.addTask { await self.getBrands() }
            }
        }
        tasks.insert(task)
    }

    // MARK: - Task Cancellation
    func cancelAllTasks() {
        
        tasks.forEach { $0.cancel() }
        tasks.removeAll()
    }

    // MARK: - Individual Fetch Methods

    private func getBannerData() async {
        isLoadingBannerData = true

        defer { isLoadingBannerData = false }

        do {
            let response: BannerResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.banner,
                method: .get,
                responseType: BannerResponse.self
            )

            print("Banner Fetch Success: \(response.data?.count ?? 0) banners received.")

            if response.status ?? false {
                headerBanners = response.data?.filter { $0.type == "Header" }
                middleBanners = response.data?.filter { $0.type == "Middle" }
            } else {
                errorMessages = response.message ?? ""
                print("API reported success:false for banners with message: \(response.message ?? "")")
            }
        } catch {
            errorMessages = error.localizedDescription
            print("Banner Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    private func getCategory() async {
        isLoadingCategoryData = true

        defer { isLoadingCategoryData = false }

        do {
            let response: CategoryResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.categories,
                method: .get,
                responseType: CategoryResponseModel.self
            )

            if response.status ?? false {
                categories = response.data
            } else {
                errorMessages = response.message ?? "Error fetching categories"
            }
        } catch {
            errorMessages = error.localizedDescription
            print("Category fetch error: \(error.localizedDescription)")
        }
    }

    private func getHomeCategoryProducts() async {
        isLoadingHomeCategoryProductsData = true

        defer { isLoadingHomeCategoryProductsData = false }

        do {
            let response: HomeCategoriesResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.homeCategoriesProducts,
                method: .get,
                responseType: HomeCategoriesResponse.self
            )

            print("Home Category Products Fetch Success: \(response.data?.count ?? 0) home categories received.")

            if response.status ?? false {
                homeCategoryProducts = response.data
            } else {
                errorMessages = response.message ?? ""
            }
        } catch {
            errorMessages = error.localizedDescription
            print("Home Category Products Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    private func getBrands() async {
        isLoadingBrandData = true

        defer { isLoadingBrandData = false }

        do {
            let response: BrandsResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.brands,
                method: .get,
                responseType: BrandsResponse.self
            )

            print("Brands Fetch Success: \(response.data?.count ?? 0) brands received.")

            if response.status ?? false {
                brands = response.data
            } else {
                errorMessages = response.message ?? ""
            }
        } catch {
            errorMessages = error.localizedDescription
            print("Brands Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    // MARK: - Helper Methods

    private func hasDataLoadedSuccessfully() -> Bool {
        return !(headerBanners?.isEmpty ?? true) &&
               !(categories?.isEmpty ?? true) &&
               !(homeCategoryProducts?.isEmpty ?? true) &&
               !(brands?.isEmpty ?? true) &&
               errorMessages.isEmpty
    }

    private func hasDataChanged() -> Bool {
        return headerBanners?.isEmpty ?? true ||
               categories?.isEmpty ?? true ||
               homeCategoryProducts?.isEmpty ?? true ||
               brands?.isEmpty ?? true ||
               errorMessages.isEmpty
    }
}
