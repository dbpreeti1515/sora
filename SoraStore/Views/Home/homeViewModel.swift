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

    // MARK: - Task Management
    private var tasks: Set<Task<(), Never>> = []
    private var cancellables: Set<AnyCancellable> = []

    // MARK: - Initialization
    init() {
        print("HomeViewModel initialized")
    }

    // MARK: - Deinitialization
    
    deinit {
        Task {
            await cancelAllTasks()
        }
       
        cancellables.forEach { $0.cancel() }
        print("HomeViewModel deinitialized")
    }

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

        // Cancel existing tasks before starting new ones
        cancelAllTasks()

        isLoading = true
        errorMessage = nil
        categoryErrorMessage = ""
        homeCategoryProductsErrorMessage = nil
        brandErrorMessage = nil

        defer {
            isLoading = false
            didLoadSuccessfullyOnce =
                !headerBanners.isEmpty &&
                !categories.isEmpty &&
                !homeCategoryProducts.isEmpty &&
                !brands.isEmpty &&
                errorMessage == nil &&
                categoryErrorMessage.isEmpty &&
                homeCategoryProductsErrorMessage == nil &&
                brandErrorMessage == nil
        }

        let task = Task {
            await withTaskGroup(of: Void.self) { [weak self] group in
                guard let self else { return }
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
        errorMessage = nil

        defer { isLoadingBannerData = false }

        do {
            let response: BannerResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.banner,
                method: .get,
                responseType: BannerResponse.self
            )

            print("Banner Fetch Success: \(response.data.count) banners received.")

            if response.status {
                headerBanners = response.data.filter { $0.type == "Header" }
                middleBanners = response.data.filter { $0.type == "Middle" }
            } else {
                errorMessage = response.message
                print("API reported success:false for banners with message: \(response.message)")
            }
        } catch {
            if Task.isCancelled { return }
            errorMessage = error.localizedDescription
            print("Banner Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    private func getCategory() async {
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
                categories = response.data ?? []
            } else {
                categoryErrorMessage = response.message
                debugPrint("API reported success:false for categories with message: \(response.message)")
            }
        } catch {
            if Task.isCancelled { return }
            categoryErrorMessage = error.localizedDescription
            debugPrint("Category fetch error: \(error.localizedDescription)")
        }
    }

    private func getHomeCategoryProducts() async {
        isLoadingHomeCategoryProductsData = true
        homeCategoryProductsErrorMessage = nil

        defer { isLoadingHomeCategoryProductsData = false }

        do {
            let response: HomeCategoriesResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.homeCategoriesProducts,
                method: .get,
                responseType: HomeCategoriesResponse.self
            )

            print("Home Category Products Fetch Success: \(response.data.count) home categories received.")

            if response.status {
                homeCategoryProducts = response.data
            } else {
                homeCategoryProductsErrorMessage = response.message
                print("API reported success:false for home category products with message: \(response.message)")
            }
        } catch {
            if Task.isCancelled { return }
            homeCategoryProductsErrorMessage = error.localizedDescription
            print("Home Category Products Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    private func getBrands() async {
        isLoadingBrandData = true
        brandErrorMessage = nil

        defer { isLoadingBrandData = false }

        do {
            let response: BrandsResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.brands,
                method: .get,
                responseType: BrandsResponse.self
            )

            print("Brands Fetch Success: \(response.data.count) brands received.")

            if response.status {
                brands = response.data
            } else {
                brandErrorMessage = response.message
                print("API reported success:false for brands with message: \(response.message)")
            }
        } catch {
            if Task.isCancelled { return }
            brandErrorMessage = error.localizedDescription
            print("Brands Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }
}
