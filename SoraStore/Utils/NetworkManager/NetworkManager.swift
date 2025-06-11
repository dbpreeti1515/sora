//
//  NetworkManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//

import Foundation
import Network

// Your existing NetworkManager code
// --- NetworkManager Class ---
final class NetworkService {
    // MARK: - Singleton Instance
    static let shared = NetworkService()

    // MARK: - Private Initializer
    // Private init to enforce the singleton pattern.


    // MARK: - Generic Request Method
    
    enum HTTPMethod: String {
         case get = "GET"
         case post = "POST"
         case put = "PUT"
         case delete = "DELETE"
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


    /// Performs a network request using URLSession and JSONSerialization for the body.
    ///
    /// - Parameters:
    ///   - urlString: The URL string for the API endpoint.
    ///   - method: The HTTP method (e.g., "POST").
    ///   - parameters: A dictionary representing the JSON request body.
    ///   - responseType: The `Decodable` type expected for the successful response.
    ///   - completion: A closure that is called when the request completes,
    ///     receiving a `Result` type (`.success(T)` or `.failure(Error)`).
//    func performRequest<T: Decodable>(
//        endPoint: String,
//        method: HTTPMethod,
//        parameters: [String: Any],
//        responseType: T.Type,
//        completion: @escaping (Result<T, Error>) -> Void
//    ) {
//        
//        // NEW: Step 0: Check for internet connection before proceeding with the request.
//            guard hasInternetConnection() else {
//                completion(.failure(NSError(domain: "NetworkServiceError", code: URLError.notConnectedToInternet.rawValue, userInfo: [NSLocalizedDescriptionKey: "No internet connection."])))
//                return
//            }
//
//            // Step 1: Construct the full URL by combining the base URL and the endpoint.
//            guard let url = URL(string: AppEnvironment.baseURL + endPoint) else {
//                completion(.failure(NSError(domain: "NetworkServiceError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid URL constructed from base and endpoint."])))
//                return
//            }
//
//         
//        
//        // Step 1: Convert parameters dictionary to JSON data using JSONSerialization.
//        guard let httpBody = try? JSONSerialization.data(withJSONObject: parameters, options: []) else {
//            completion(.failure(NSError(domain: "NetworkServiceError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to create JSON body from parameters."])))
//            return
//        }
//        
//
//
//        // Step 3: Configure the URLRequest.
//        var request = URLRequest(url: url, timeoutInterval: Double.infinity)
//        request.addValue("application/json", forHTTPHeaderField: "Content-Type") // Indicate JSON request body
//        request.httpMethod = method.rawValue // Set HTTP method (e.g., "POST")
//        request.httpBody = httpBody // Attach the JSON data to the request body
//
//        // Step 4: Create and resume the URLSession data task.
//        let task = URLSession.shared.dataTask(with: request) { data, response, error in
//            // IMPORTANT: All UI updates and final completion calls should be on the main thread.
//            DispatchQueue.main.async {
//                // Step 5: Handle network errors.
//                if let error = error {
//                    print("NetworkService: Network error: \(error.localizedDescription)")
//                    completion(.failure(error)) // Pass the original network error
//                    return
//                }
//
//                // Step 6: Ensure data was received.
//                guard let data = data else {
//                    print("NetworkService: No data received in response.")
//                    completion(.failure(NSError(domain: "NetworkServiceError", code: 3, userInfo: [NSLocalizedDescriptionKey: "No data received from server."])))
//                    return
//                }
//
//                // Optional: Print the raw response for debugging purposes.
//                if let responseString = String(data: data, encoding: .utf8) {
//                    print("NetworkService: Raw Response: \(responseString)")
//                }
//
//                // Step 7: Validate HTTP response status code.
//                if let httpResponse = response as? HTTPURLResponse {
//                    guard (200...299).contains(httpResponse.statusCode) else {
//                        // Attempt to decode a server-provided error message if status is not 2xx.
//                        if let apiError = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
//                            print("NetworkService: API Error (\(httpResponse.statusCode)): \(apiError.localizedDescription)")
//                            completion(.failure(apiError)) // Pass the decoded API error
//                        } else {
//                            // If APIErrorResponse cannot be decoded, create a generic error.
//                            let responseString = String(data: data, encoding: .utf8) ?? "Unreadable error response."
//                            let userInfo: [String: Any] = [
//                                NSLocalizedDescriptionKey: "Server error: HTTP Status Code \(httpResponse.statusCode)",
//                                "statusCode": httpResponse.statusCode,
//                                "responseBody": responseString
//                            ]
//                            print("NetworkService: Generic Server Error (\(httpResponse.statusCode)): \(responseString)")
//                            completion(.failure(NSError(domain: "NetworkServiceError", code: httpResponse.statusCode, userInfo: userInfo)))
//                        }
//                        return
//                    }
//                }
//
//                // Step 8: Attempt to decode the successful JSON response.
//                do {
//                    let decodedResponse = try JSONDecoder().decode(responseType, from: data)
//                    print("NetworkService: Successfully decoded response.")
//                    completion(.success(decodedResponse)) // Pass the decoded success model
//                } catch {
//                    print("NetworkService: Failed to decode response: \(error.localizedDescription)")
//                    completion(.failure(error)) // Pass the decoding error
//                }
//            }
//        }
//        task.resume() // Start the network request.
//    }
    func performRequest<T: Decodable>(
        endPoint: String,
        method: HTTPMethod,
        parameters: [String: Any],
        responseType: T.Type
    ) async throws -> T {
        
        // Step 0: Check internet connection
        guard hasInternetConnection() else {
            throw NSError(domain: "NetworkServiceError", code: URLError.notConnectedToInternet.rawValue, userInfo: [
                NSLocalizedDescriptionKey: "No internet connection."
            ])
        }

        // Step 1: Construct full URL
        guard let url = URL(string: AppEnvironment.baseURL + endPoint) else {
            throw NSError(domain: "NetworkServiceError", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "Invalid URL constructed from base and endpoint."
            ])
        }

        // Step 2: Convert parameters to JSON
        let httpBody = try JSONSerialization.data(withJSONObject: parameters, options: [])

        // Step 3: Configure request
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        // Step 4: Perform request with URLSession
        let (data, response) = try await URLSession.shared.data(for: request)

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
