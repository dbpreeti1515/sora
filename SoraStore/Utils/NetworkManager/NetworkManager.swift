//
//  NetworkManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//

import Foundation
import Network
import SwiftUI
// Your existing NetworkManager code
// --- NetworkManager Class ---
final class NetworkService {
    // MARK: - Singleton Instance
    static let shared = NetworkService()

    // MARK: - Private Initializer
    // Private init to enforce the singleton pattern.
    @StateObject var localizationManager = LocalizationManager.shared

    // MARK: - Generic Request Method
    
    enum HTTPMethod: String {
         case get = "GET"
         case post = "POST"
         case put = "PUT"
         case delete = "DELETE"
     }
    
    // Method to apply language from query parameter (for one-time access)
    func addLanguageFromQuery(_ endPoint: String) -> String {
           // Get the current URL's query string (or any method to retrieve the URL)
        return "\(endPoint)?lang=\("en")"
    }
    
    
    // MARK: - Network Reachability Properties
     private let monitor = NWPathMonitor() // Monitors changes in network connectivity
     private let queue = DispatchQueue(label: "NetworkMonitor") // Dedicated queue for network monitor updates

     // @Published property to observe network connection status, useful for SwiftUI views
     @Published private var isConnected: Bool = true

     // MARK: - Private Initializer
     // Private init to enforce the singleton pattern, preventing multiple instances.
     private init() {
         // Sets up a handler that gets called whenever the network path status changes.
         monitor.pathUpdateHandler = { path in
             // Dispatch to the main thread because @Published properties and UI updates
             // should always happen on the main thread.
             DispatchQueue.main.async {
                 self.isConnected = (path.status == .satisfied)
                 if !self.isConnected {
                     print("NetworkService: Network disconnected!")
                 } else {
                     print("NetworkService: Network connected.")
                 }
             }
         }
         monitor.start(queue: queue) // Start monitoring network changes when the manager is initialized.
     }

     // MARK: - Public Connectivity Check
     /// Returns the current internet connection status.
     func hasInternetConnection() -> Bool {
         return isConnected
     }

    func performRequest<T: Decodable>(
        endPoint: String,
        method: HTTPMethod,
        _ parameters: [String: Any]? = nil,

        responseType: T.Type
    ) async throws -> T
    {
        
        // Step 0: Check internet connection
        guard hasInternetConnection() else {
            throw NSError(domain: "NetworkServiceError", code: URLError.notConnectedToInternet.rawValue, userInfo: [
                NSLocalizedDescriptionKey: "No internet connection."
            ])
        }
        
       // let endpoint = addLanguageFromQuery(endPoint)
        // Step 1: Construct full URL
        guard let url = URL(string: AppEnvironment.baseURL + addLanguageFromQuery(endPoint)) else {
            throw NSError(domain: "NetworkServiceError", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "Invalid URL constructed from base and endpoint."
            ])
        }


        // Step 2: Convert parameters to JSON
//        let httpBody = try JSONSerialization.data(withJSONObject: parameters, options: [])

        // Step 3: Configure request

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if SessionManager.shared.getToken() != nil {
            request.addValue("Bearer \(SessionManager.shared.getToken() ?? "")", forHTTPHeaderField: "Authorization")
        }
        

        // Step 3: Convert parameters to JSON
        if let params = parameters {
            let httpBody = try JSONSerialization.data(withJSONObject: params, options: [])
            request.httpBody = httpBody
        }
       


        // Step 4: Perform request with URLSession
        let (data, response) = try await URLSession.shared.data(for: request)
        let responseString = String(data: data, encoding: .utf8) ?? "Unreadable error response."
        debugPrint(responseString)
        // Step 5: Validate HTTP status code
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            if let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                throw apiError
            } else {
                let responseString = String(data: data, encoding: .utf8) ?? "Unreadable error response."
                let userInfo: [String: Any] = [
                    NSLocalizedDescriptionKey: "Server error: HTTP Status Code \(httpResponse.statusCode)",
                    "statusCode": httpResponse.statusCode,
                    "responseBody": responseString
                ]
                throw NSError(domain: "NetworkServiceError", code: httpResponse.statusCode, userInfo: userInfo)
            }
        }

        // Step 6: Decode response
        let decodedResponse = try JSONDecoder().decode(responseType, from: data)
        return decodedResponse
    }
}


extension APIConstants {
    static func makeURL(_ endpoint: String, queryParams: [String: String]? = nil) -> URL? {
        var components = URLComponents(string: APIConstants.baseURL + endpoint)
        if let queryParams = queryParams {
            components?.queryItems = queryParams.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        return components?.url
    }
}
