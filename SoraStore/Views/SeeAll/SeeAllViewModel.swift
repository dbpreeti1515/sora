import Combine


@MainActor
class SeeAllViewModel: ObservableObject {
    @Published var products: [ProductModel] = []
    @Published var meta: PaginationModel?
    @Published var categoryList: [CategoryListModel]?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""

    @Published var isCateLoading: Bool = false
    @Published var errorCateMessage: String? = nil

    private let limit = 30
    @Published var page: Int = 1
    @Published var canLoadMorePages = true
    private var isLoadingMore = false
    
    @Published  var selectedSortOption: String? = nil
    @Published  var offersEnabled: Bool?
    @Published  var outOfStockHideEnabled: Bool?
    @Published  var minPrice: Double?
    @Published  var maxPrice: Double?
    

    func resetProducts() {
        products = []
        page = 1
        canLoadMorePages = true
    }

    func fetchProductList(categoryId: String) async {
        guard !isLoadingMore && canLoadMorePages else { return }

        isLoadingMore = true
        isLoading = page == 1
        errorMessage = ""
        var strCate = ""
        
        if categoryId != "0" {
            strCate = categoryId
        }

        var endUrl = "\(APIConstants.Endpoints.categoriesHomeList)\(strCate)&limit=\(limit)&page=\(page)"
        
        if selectedSortOption != nil {
            endUrl += "&sort=\(selectedSortOption ?? "")"
        }
        
        if offersEnabled != nil {
            endUrl += "&offer=\(offersEnabled ?? false)"
        }
        
        if outOfStockHideEnabled != nil {
            endUrl += "&outOfStock=\(outOfStockHideEnabled ?? false)"
        }
        
        if minPrice != nil {
            endUrl += "&minPrice=\(minPrice ?? 0)"
        }
        
        if maxPrice != nil {
            endUrl += "&maxPrice=\(maxPrice ?? 0)"
        }
        
        
        LoaderManager2.shared.show()
        do {
            let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: ProductAPIResponseModel.self
            )
            LoaderManager2.shared.hide()
            meta = response.meta
            if response.status == true {
                let newProducts = response.data ?? []
//                if newProducts.isEmpty {
//                    errorMessage = response.message ?? "Something went wrong"
//                    products = []
//                } else {
                    if page == 1 {
                        products = newProducts
                    } else {
                        products.append(contentsOf: newProducts)
                    }

                    if newProducts.count < limit {
                        canLoadMorePages = false
                    } else {
                        page += 1
                    }
             //   }
            
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
        isLoadingMore = false
    }
    
    func fetchProductListBottom(categoryId: String) async {
        guard !isLoadingMore && canLoadMorePages else { return }

        isLoadingMore = true
        isLoading = page == 1
        errorMessage = ""
        var strCate = ""
        
        if categoryId != "0" {
            strCate = categoryId
        }

        var endUrl = "\(APIConstants.Endpoints.categoriesHomeList)\(strCate)&limit=\(limit)&page=\(page)"
        
        if selectedSortOption != nil {
            endUrl += "&sort=\(selectedSortOption ?? "")"
        }
        
        if offersEnabled != nil {
            endUrl += "&offer=\(offersEnabled ?? false)"
        }
        
        if outOfStockHideEnabled != nil {
            endUrl += "&outOfStock=\(outOfStockHideEnabled ?? false)"
        }
        
        if minPrice != nil {
            endUrl += "&minPrice=\(minPrice ?? 0)"
        }
        
        if maxPrice != nil {
            endUrl += "&maxPrice=\(maxPrice ?? 0)"
        }
        
        
       // LoaderManager2.shared.show()
        do {
            let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: ProductAPIResponseModel.self
            )
           // LoaderManager2.shared.hide()
            meta = response.meta
            if response.status == true {
                let newProducts = response.data ?? []
//                if newProducts.isEmpty {
//                    errorMessage = response.message ?? "Something went wrong"
//                    products = []
//                } else {
                    if page == 1 {
                        products = newProducts
                    } else {
                        products.append(contentsOf: newProducts)
                    }

                    if newProducts.count < limit {
                        canLoadMorePages = false
                    } else {
                        page += 1
                    }
             //   }
            
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
        isLoadingMore = false
    }

    func fetchCategorys() async {
        isCateLoading = true
        errorCateMessage = nil
        
        do {
            let response: CategoryHomeResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.homeSeeAllCategorys,
                method: .get,
                responseType: CategoryHomeResponseModel.self
            )
            if response.status == true {
                categoryList = response.data ?? []
            } else {
                categoryList = []
                errorCateMessage = response.message
            }
        } catch {
            errorCateMessage = error.localizedDescription
        }
        isCateLoading = false
    }
}
