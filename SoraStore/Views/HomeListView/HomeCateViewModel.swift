//
//  HomeCateViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//


import Foundation
import Combine

@MainActor
class HomeCateViewModel: ObservableObject {
    @Published var products: [SearchModel]?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    func fetchProductList(categoryId: String) async {
     
        
        isLoading = true
        errorMessage = nil
        
            // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.categoriesHomeList + categoryId
            // Assuming this constant holds the correct endpoint

            do {
                // Perform the network request to get cart details
                let response: SearchResponseModel = try await NetworkService.shared.performRequest(
                    endPoint: endUrl,
                    method: .get,
                    responseType: SearchResponseModel.self // Ensure this matches your model struct name
                )
                isLoading = false
                if response.status ?? false {
                    products = response.data
                } else {
                    products = []
                }
               
            } catch {
                // Catch and handle any network or decoding errors
                debugPrint("update quantity error: \(error.localizedDescription)")
               
            }
       
    }
    

}
