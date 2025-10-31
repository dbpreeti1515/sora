//
//  CategoriesDetailViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//


import SwiftUI
import Combine
import SDWebImage

@MainActor
struct ScrollOffsetKey: @preconcurrency PreferenceKey {
    static var defaultValue: CGFloat = 0
      static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
          value = nextValue()
      }
}

@MainActor
class CategoriesDetailViewModel: ObservableObject {
    
    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var isLoadingProduct = false
    @Published var errorMessageProduct = ""
    @Published var subCategoryResponse: SubCategoryResponseModel?
    @Published var productResponse: [ProductModel]?
    
    @Published var meta: PaginationModel?
    // Add Card
    @Published var showSuccessToast: Bool = false
    @Published var addCardResponse: AddToCartResponse?
    @Published var addTocarterrorMessage = ""
    
    let limit = 30
    @Published var page: Int = 1
    @Published  var canLoadMorePages = true
    
    @Published  var selectedSortOption: String? = nil
    @Published  var offersEnabled: Bool?
    @Published  var outOfStockHideEnabled: Bool?
    @Published  var minPrice: Double?
    @Published  var maxPrice: Double?
    
    
    
    func getSubCategory(category_id:String,completion: @escaping (Bool) -> Void) async {
        isLoading = true
        errorMessage = ""
        let endUrl = APIConstants.Endpoints.subCategory + category_id + "?"
        
        do {
            let response: SubCategoryResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: SubCategoryResponseModel.self
            )
            
            if response.status ?? false {
                self.subCategoryResponse = response
                debugPrint("get subcategory fetch success: \(response.message ?? "")")
                completion(true)
            } else {
                self.errorMessage = response.message ?? ""
                completion(false)
            }
            
        } catch {
            self.errorMessage = error.localizedDescription
            debugPrint(" get subcategory details fetch error: \(error.localizedDescription)")
            completion(false)
        }
        isLoading = false
    }
    
    func getSubCategoryAccordingProductListNew( subCategory_id: String, category_id: String,
        completion: @escaping (Bool) -> Void ) async  {
        
        // ✅ Start loading
        await MainActor.run {
            isLoadingProduct = true
            errorMessageProduct = ""
        }
        
        let subCategory = subCategory_id == "0" ? "" : subCategory_id
        
        var endUrl = APIConstants.Endpoints.categoryAccordingProduct
        endUrl += "&subcategoryId=\(subCategory)"
        endUrl += "&categoryId=\(category_id)"
        endUrl += "&limit=\(limit)"
        endUrl += "&page=\(page)"
        
        if let sort = selectedSortOption {
            endUrl += "&sort=\(sort)"
        }
        if let offers = offersEnabled {
            endUrl += "&offer=\(offers)"
        }
        if let outOfStock = outOfStockHideEnabled {
            endUrl += "&outOfStock=\(outOfStock)"
        }
        if let min = minPrice {
            endUrl += "&minPrice=\(min)"
        }
        if let max = maxPrice {
            endUrl += "&maxPrice=\(max)"
        }
        
        do {
            let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: ProductAPIResponseModel.self
            )
            
            meta = response.meta
            
            if response.status ?? false {
                preloadAllProductImages(from: response.data ?? [])
               
                if page == 1 {
                    productResponse = response.data
                } else {
                    productResponse?.append(contentsOf: response.data ?? [])
                }
                // ✅ Remove duplicates
                productResponse = productResponse?.unique(by: \.id)
                // ✅ Pagination logic
                if let meta = response.meta {
                    if (meta.currentPage ?? 1) >= (meta.totalPages ?? 1) {
                        canLoadMorePages = false
                    } else {
                        page = (meta.currentPage ?? 1) + 1
                        canLoadMorePages = true
                    }
                } else {
                    // Fallback when meta is missing
                    canLoadMorePages = (response.data?.count ?? 0) >= limit
                    page += 1
                }
                
                await MainActor.run {
                    isLoadingProduct = false
                    errorMessageProduct = response.message ?? ""
                }
                
                debugPrint("✅ get subcategory fetch success: \(response.message ?? "")")
                completion(true)
                
            } else {
                await MainActor.run {
                    errorMessageProduct = response.message ?? "Unknown error"
                    isLoadingProduct = false
                }
                completion(false)
            }
            
        } catch {
            await MainActor.run {
                errorMessageProduct = error.localizedDescription
                isLoadingProduct = false
            }
            debugPrint("❌ get subcategory details fetch error: \(error.localizedDescription)")
            completion(false)
        }
    }
    
    func preloadAllProductImages(from product: [ProductModel]) {
        let urls = product
            .compactMap { URL(string: $0.image ?? "" )}
        SDWebImagePrefetcher.shared.prefetchURLs(urls)
    }
    
    func getAllImageData(category_id: String) async {
        let subCategory = ""
        
        var endUrl = APIConstants.Endpoints.categoryAccordingProduct
        endUrl += "&subcategoryId=\(subCategory)"
        endUrl += "&categoryId=\(category_id)"
        endUrl += "&limit=\(meta?.totalProducts ?? 0)"
        endUrl += "&page=\("1")"
        
        do {
            let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: ProductAPIResponseModel.self
            )
          //  meta = response.meta
            
            if response.status ?? false {
                // ✅ Skip the first 60 records safely
//                let allProducts = response.data ?? []
//                let skippedProducts = Array(allProducts.dropFirst(60))
                           
                // ✅ Preload only the remaining images
                Task.detached(priority: .background) {
                    await self.preloadAllProductImages(from:  response.data ?? [])
                }
            } else {
                self.errorMessageProduct = response.message ?? ""
            }
            
        } catch {
            self.errorMessageProduct = error.localizedDescription
            debugPrint("❌ Subcategory fetch error: \(error.localizedDescription)")
          
        }
    }
    
    func getSubCategoryAccordingProductList(subCategory_id: String, category_id: String, completion: @escaping (Bool) -> Void) async {
        // Prevent duplicate requests
        guard !isLoadingProduct else { return }
        
        isLoadingProduct = true
        errorMessageProduct = ""
        
        LoaderManager2.shared.show()
        defer {
            LoaderManager2.shared.hide()
            isLoadingProduct = false
        }
        let subCategory = subCategory_id == "0" ? "" : subCategory_id
        
        var endUrl = APIConstants.Endpoints.categoryAccordingProduct
        endUrl += "&subcategoryId=\(subCategory)"
        endUrl += "&categoryId=\(category_id)"
        endUrl += "&limit=\(limit)"
        endUrl += "&page=\(page)"
        
        if let sort = selectedSortOption {
            endUrl += "&sort=\(sort)"
        }
        if let offers = offersEnabled {
            endUrl += "&offer=\(offers)"
        }
        if let outOfStock = outOfStockHideEnabled {
            endUrl += "&outOfStock=\(outOfStock)"
        }
        if let min = minPrice {
            endUrl += "&minPrice=\(min)"
        }
        if let max = maxPrice {
            endUrl += "&maxPrice=\(max)"
        }
        
        do {
            let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: ProductAPIResponseModel.self
            )
            meta = response.meta
            
            if response.status ?? false {
                preloadAllProductImages(from: response.data ?? [])
                if page == 1 {
                    productResponse = response.data
                } else {
                    productResponse?.append(contentsOf: response.data ?? [])
                }
                // ✅ Remove duplicates
                productResponse = productResponse?.unique(by: \.id)
                // Meta-based pagination
                if let meta = response.meta {
                    if (meta.currentPage ?? 1) >= (meta.totalPages ?? 1) {
                        canLoadMorePages = false
                    } else {
                        page = (meta.currentPage ?? 1) + 1
                        canLoadMorePages = true
                    }
                } else {
                    // Fallback: Use item count
                    canLoadMorePages = (response.data?.count ?? 0) >= limit
                    page += 1
                }
                
                self.errorMessageProduct = response.message ?? ""
                debugPrint("✅ Subcategory fetch success: \(response.message ?? "")")
                completion(true)
            } else {
                self.errorMessageProduct = response.message ?? ""
                completion(false)
            }
            
        } catch {
            self.errorMessageProduct = error.localizedDescription
            debugPrint("❌ Subcategory fetch error: \(error.localizedDescription)")
            completion(false)
        }
    }
    
    func addToCard(product_id:String ,completion: @escaping (Bool) -> Void) async {
        
        addTocarterrorMessage = ""
        let endUrl = APIConstants.Endpoints.addToCart + product_id
        
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .post,
                responseType: AddToCartResponse.self
            )
            showSuccessToast = true
            
            if response.status ?? false {
                self.addCardResponse = response
                debugPrint("add to card success: \(response.message ?? "")")
                completion(true)
            } else {
                debugPrint("add to card error: \(response.message ?? "")")
                self.addTocarterrorMessage = response.message ?? ""
                completion(false)
            }
            
        } catch {
            self.addTocarterrorMessage = error.localizedDescription
            debugPrint("get subcategory details fetch error: \(error.localizedDescription)")
            completion(false)
        }
    }
}

extension Array {
    func unique<T: Hashable>(by keyPath: KeyPath<Element, T>) -> [Element] {
        var seen = Set<T>()
        return filter { seen.insert($0[keyPath: keyPath]).inserted }
    }
}
