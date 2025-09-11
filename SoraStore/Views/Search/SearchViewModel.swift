//
//  SearchViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//

import Foundation
import Combine

@MainActor
class SearchViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var products: [ProductModel]? = []
    @Published var errorMessage: String? = nil
    
    // Loading states
    @Published var isSearching: Bool = false
    @Published var isLoadingProducts: Bool = false
    
    // Pagination
    @Published var meta: PaginationModel?
    private let limit = 10
    @Published var page: Int = 1
    @Published var canLoadMorePages = true
    
    // Current search query
    private var currentQuery: String = ""
    
    // MARK: - Search Products
    func searchProducts(query: String, reset: Bool = false) async {
        guard !query.isEmpty else {
            products = []
            errorMessage = "Please enter a search term"
            return
        }
        
        if reset {
            page = 1
            products = []
            canLoadMorePages = true
        }
        
        isSearching = true
        errorMessage = nil
        currentQuery = query.lowercased()
        
        var endUrl = APIConstants.Endpoints.search + currentQuery
        endUrl += "&limit=\(limit)"
        endUrl += "&page=\(page)"
        
        do {
            let response: SearchResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: SearchResponseModel.self
            )
            isSearching = false
            
            if response.status ?? false {
                if page == 1 {
                    products = response.data
                } else {
                    products?.append(contentsOf: response.data ?? [])
                }
                
                handlePagination(meta: response.meta, newData: response.data)
            } else {
                errorMessage = response.message ?? "No products found"
                
            }
            
        } catch {
            isSearching = false
            errorMessage = error.localizedDescription
            debugPrint("Search error: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Category Product List
    func getProductList(reset: Bool = false, completion: @escaping (Bool) -> Void) async {
        if reset {
            page = 1
            products = []
            canLoadMorePages = true
        }
        
        isLoadingProducts = true
        errorMessage = nil
        
        var endUrl = APIConstants.Endpoints.categoryAccordingProduct
        endUrl += "&limit=\(limit)"
        endUrl += "&page=\(page)"
        
        do {
            let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: ProductAPIResponseModel.self
            )
            isLoadingProducts = false
            
            if response.status ?? false {
                if page == 1 {
                    products = response.data
                } else {
                    products?.append(contentsOf: response.data ?? [])
                }
                
                handlePagination(meta: response.meta, newData: response.data)
                completion(true)
            } else {
                errorMessage = response.message ?? "Something went wrong"
                completion(false)
            }
            
        } catch {
            isLoadingProducts = false
            errorMessage = error.localizedDescription
            debugPrint("Category products error: \(error.localizedDescription)")
            completion(false)
        }
    }
    
    // MARK: - Pagination Handler
    private func handlePagination(meta: PaginationModel?, newData: [ProductModel]?) {
        if let meta = meta {
            self.meta = meta
            if (meta.currentPage ?? 1) >= (meta.totalPages ?? 1) {
                canLoadMorePages = false
            } else {
                page = (meta.currentPage ?? 1) + 1
                canLoadMorePages = true
            }
        } else {
            // Fallback when meta is missing
            canLoadMorePages = (newData?.count ?? 0) >= limit
            page += 1
        }
    }
    
    // MARK: - Helpers
    func clearSearch() async {
        isSearching = false
        products = []
        errorMessage = nil
        page = 1
        canLoadMorePages = true
       
        await getProductList(reset: true) { status in
            
        }
    }
}
