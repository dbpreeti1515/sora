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
    @Published var products: [SearchModel]?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    

    private var cancellables = Set<AnyCancellable>()
    
    func searchProducts(query: String) async {
        guard !query.isEmpty else {
            products = []
            errorMessage = "Please enter a search term"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
            // Define the API endpoint for fetching the cart
        let endUrl = APIConstants.Endpoints.search + query.lowercased()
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
                    if response.data == nil {
                        self.errorMessage = "No products found"
                    }
                }
               
            } catch {
                // Catch and handle any network or decoding errors
                debugPrint("update quantity error: \(error.localizedDescription)")
               
            }
       
    }
    
    func clearSearch() {
        products = []
        errorMessage = nil
    }
}
