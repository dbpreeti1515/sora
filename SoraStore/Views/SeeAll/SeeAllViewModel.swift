//
//  HomeCateViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//


import Foundation
import Combine

@MainActor
class SeeAllViewModel: ObservableObject {
    @Published var products: [ProductModel]?
    @Published var categoryList: [CategoryListModel]?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    @Published var isCateLoading: Bool = false
    @Published var errorCateMessage: String? = nil
    let limit = 10
    @Published var page: Int = 1
    @Published  var canLoadMorePages = true
    
    func fetchProductList(categoryId: String) async {
    
        
        isLoading = true
        errorMessage = nil
       
            // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.categoriesHomeList + categoryId + "&limit=\(limit)" + "&page=\(page)"
        
        
            // Assuming this constant holds the correct endpoint

            do {
                // Perform the network request to get cart details
                let response: ProductAPIResponseModel = try await NetworkService.shared.performRequest(
                    endPoint: endUrl,
                    method: .get,
                    responseType: ProductAPIResponseModel.self // Ensure this matches your model struct name
                )
                isLoading = false
                if response.status ?? false {
                    if page == 1 {
                        products = response.data
                    } else {
                        for items in response.data ?? [] {
                            products?.append(items)
                        }
                    }
                    if  response.data?.count ?? 0 < limit {
                          canLoadMorePages = false
                       } else {
                           page += 1
                       }
                    isLoading = false
                   
                } else {
                    products = []
                    errorMessage = response.message
                }
               
            } catch {
                isLoading = false
                // Catch and handle any network or decoding errors
                debugPrint("update quantity error: \(error.localizedDescription)")
                errorMessage = error.localizedDescription
            }
       
    }
    
    func fetchCategorys() async {
     
        isCateLoading = true
        errorCateMessage = nil
        
            // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.homeCategoriesProducts
            // Assuming this constant holds the correct endpoint

            do {
                // Perform the network request to get cart details
                let response: CategoryHomeResponseModel = try await NetworkService.shared.performRequest(
                    endPoint: endUrl,
                    method: .get,
                    responseType: CategoryHomeResponseModel.self // Ensure this matches your model struct name
                )
                isCateLoading = false
                if response.status ?? false {
                    //categoryList?.append(CategoryListModel(JSON: ["id":10000,"type":"All"])!)
                    categoryList = response.data
                } else {
                    categoryList = []
                    errorCateMessage = response.message
                }
               
            } catch {
                isCateLoading = false
                // Catch and handle any network or decoding errors
                debugPrint("update quantity error: \(error.localizedDescription)")
                errorCateMessage = error.localizedDescription
               
            }
       
    }

    

}
