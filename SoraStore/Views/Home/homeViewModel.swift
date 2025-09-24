import Foundation
import SDWebImage
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    // MARK: - Data Properties
    @Published var headerBanners: [Banner1]?
    @Published var middleBanners: [Banner1]?
    @Published var categories: [CategoryModel]?
    @Published var homeCategoryProducts: [HomeCategoryModel] = []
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
    
    private let limit = 10
    @Published var currentPage: Int = 1
    @Published var totalPages: Int = 1
    @Published var canLoadMorePages = true
    @Published var isLoadingMore = false
    
 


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

        //cancelAllTasks()

        isLoading = true
        errorMessages = ""  // Clear all errors

        defer {
            isLoading = false
            didLoadSuccessfullyOnce = hasDataLoadedSuccessfully()
        }
        currentPage = 1
        totalPages = 1
        
            await withTaskGroup(of: Void.self) { [weak self] group in
                guard let self = self else { return }
                group.addTask { await self.getBannerData() }
                group.addTask { await self.getCategory() }
                group.addTask { await self.getHomeCategoryProducts() }
                group.addTask { await self.getBrands() }
                group.addTask {
                    await self.getBannerImageList()
                }
            }
       
    }

    // MARK: - Task Cancellation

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
                preloadAllHeaderImages(from: headerBanners ?? [])
                middleBanners = response.data?.filter { $0.type == "Middle" }
                preloadAllHeaderImages(from: middleBanners ?? [])
            } else {
                errorMessages = response.message ?? ""
                print("API reported success:false for banners with message: \(response.message ?? "")")
            }
        } catch {
            errorMessages = error.localizedDescription
            print("Banner Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }
    
    func preloadAllHeaderImages(from header: [Banner1]) {
        if localizationManager.currentLanguage == "ar" {
            let urls = header
                .compactMap { URL(string: $0.image?.arImage ?? "")}
             SDWebImagePrefetcher.shared.prefetchURLs(urls)
        } else {
            let urls = header
                .compactMap { URL(string: $0.image?.enImage ?? "")}
             SDWebImagePrefetcher.shared.prefetchURLs(urls)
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
            preloadAllCategoryImages(from: categories ?? [])
        } catch {
          //  errorMessages = error.localizedDescription
            print("Category fetch error: \(error.localizedDescription)")
        }
    }
    
     func getAllImages() async {
      
        do {
            let response: ImageAllResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.getAllImages,
                method: .get,
                responseType: ImageAllResponseModel.self
            )
            if let images = response.data {
                preloadAllImages(from: images,limit: 130)
            }
           
        } catch {
          //  errorMessages = error.localizedDescription
            print("Category fetch error: \(error.localizedDescription)")
        }
    }
    
    func getBannerImageList() async {
     
       do {
           let response: ImageAllResponseModel = try await NetworkService.shared.performRequest(
             endPoint: APIConstants.Endpoints.bannerImageList,
               method: .get,
               responseType: ImageAllResponseModel.self
           )
           if let images = response.data {
               preloadAllImages(from: images,limit: 130)
           }
          
       } catch {
         //  errorMessages = error.localizedDescription
           print("Category fetch error: \(error.localizedDescription)")
       }
   }
    func preloadAllImages(from image: [String], limit: Int = 100) {
        var urls = image.compactMap { URL(string: $0) }
        urls.shuffle()
      //  let limitedUrls = Array(urls.prefix(limit))  // ✅ Take only up to "limit" random URLs
        
        guard !urls.isEmpty else { return }
        SDWebImagePrefetcher.shared.prefetchURLs(
            urls,
            progress: { finished, total in
                print("📥 Progress: \(finished)/\(total)")
            }
        ) { finishedCount, skippedCount in
            print("✅ Prefetched \(finishedCount) images, skipped \(skippedCount)")
        }
    }
        
       func preloadAllCategoryImages(from categorys: [CategoryModel]) {
           let urls = categorys
               .compactMap { URL(string: $0.icon ?? "")}
           SDWebImagePrefetcher.shared.prefetchURLs(urls)
       }

    func getHomeCategoryProducts(page: Int = 1, limit: Int = 10) async {
        isLoadingHomeCategoryProductsData = true

        defer { isLoadingHomeCategoryProductsData = false }
        let url = "\(APIConstants.Endpoints.homeCategoriesProducts)limit=\(limit)&page=\(page)"
        
        do {
              let response: HomeCategoriesResponse = try await NetworkService.shared.performRequest(
                  endPoint: url,
                  method: .get,
                  responseType: HomeCategoriesResponse.self
              )

              if response.status == true, let newItems = response.data {
                  if page == 1 {
                      homeCategoryProducts = newItems
                      preloadAllProductImages(from: homeCategoryProducts)
                  } else {
                      homeCategoryProducts.append(contentsOf: newItems)
                      preloadAllProductImages(from: homeCategoryProducts)
                  }
                  currentPage = page
                  totalPages = response.categoryMeta?.totalPages ?? 1
              }
          } catch {
              print("❌ Error: \(error.localizedDescription)")
          }
    }
 
    func preloadAllProductImages(from product: [HomeCategoryModel]) {
        let urls = product
            .compactMap { $0.products }
            .flatMap { $0 }
            .compactMap { URL(string: $0.image ?? "") }
        
        SDWebImagePrefetcher.shared.prefetchURLs(urls)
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
           // errorMessages = error.localizedDescription
            print("Brands Fetch Failed with NetworkError: \(error.localizedDescription)")
        }
    }

    // MARK: - Helper Methods

    private func hasDataLoadedSuccessfully() -> Bool {
        return !(headerBanners?.isEmpty ?? true) &&
               !(categories?.isEmpty ?? true) &&
            !(homeCategoryProducts.isEmpty) &&
               !(brands?.isEmpty ?? true) &&
               errorMessages.isEmpty
    }

    private func hasDataChanged() -> Bool {
        return headerBanners?.isEmpty ?? true ||
               categories?.isEmpty ?? true ||
                homeCategoryProducts.isEmpty ||
               brands?.isEmpty ?? true ||
               errorMessages.isEmpty
    }
}
