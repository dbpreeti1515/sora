//
//  homeViewModel.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 11/06/25.
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    @Published var banners: [Banner1] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Method to fetch the banner data from the API
    func fetchBanners() {
        self.isLoading = true
        let urlString = "https://your-api-endpoint.com" // Replace with your actual API URL
        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL"
            isLoading = false
            return
        }
        
        // Start a network request to fetch banner data
        URLSession.shared.dataTask(with: url) { data, response, error in
            // Handle any error that occurs during the request
            if let error = error {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = error.localizedDescription
                }
                return
            }
            
            // Ensure the response contains data
            guard let data = data else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = "No data available"
                }
                return
            }
            
            // Decode the JSON data into the BannerResponse object
            do {
                let decoder = JSONDecoder()
                let bannerResponse = try decoder.decode(BannerResponse.self, from: data)
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.banners = bannerResponse.data
                }
            } catch {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = "Failed to decode data"
                }
            }
        }.resume() // Don't forget to start the task
    }
}
