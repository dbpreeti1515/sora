//
//  NetworkManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//

import Foundation
import Network
import SwiftUI
import Alamofire
import ObjectMapper
// Your existing NetworkManager code
// --- NetworkManager Class ---
final class NetworkService {
    // MARK: - Singleton Instance
    static let shared = NetworkService()

    // MARK: - Private Initializer
    // Private init to enforce the singleton pattern.
   // @StateObject var localizationManager = LocalizationManager.shared
    //@EnvironmentObject var localizationManager: LocalizationManager

    // MARK: - Generic Request Method
    
    enum HTTPMethod: String {
         case get = "GET"
         case post = "POST"
         case put = "PUT"
         case delete = "DELETE"
     }
    
    // Method to apply language from query parameter (for one-time access)
//    func addLanguageFromQuery(_ endPoint: String) -> String {
//           // Get the current URL's query string (or any method to retrieve the URL)
//        return "\(endPoint)?lang=\("en")"
//    }
    
    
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

    func performRequest<T: Mappable>(
        endPoint: String,
        method: HTTPMethod,
        _ parameters: [String: Any]? = nil,
        responseType: T.Type
    ) async throws -> T
    {
        
        // Step 0: Check internet connection
        guard hasInternetConnection() else {
            LoaderManager.shared.hide()
            SnackBarManager.shared.show(
                title: "Connection Error", // You might want a more user-friendly title too
                message: "No internet connection. Please check your network settings.", // Or your preferred message
                type: .error
            )
            throw NSError(domain: "NetworkServiceError", code: URLError.notConnectedToInternet.rawValue, userInfo: [
                NSLocalizedDescriptionKey: "No internet connection."
            ])
        }
        
       // let endpoint = addLanguageFromQuery(endPoint)
        // Step 1: Construct full URL
        // Construct the full endpoint
        let basePath = AppEnvironment.baseURL + endPoint

        // Break into components
        guard var components = URLComponents(string: basePath) else {
            LoaderManager.shared.hide()
            SnackBarManager.shared.show(
                title: "App Error",
                message: "Something went wrong. Please try again later.",
                type: .error
            )
            throw NSError(
                domain: "NetworkServiceError",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Invalid URL components."]
            )
        }

        // Append language query safely
        var queryItems = components.queryItems ?? []
        queryItems.append(URLQueryItem(name: "lang", value: LocalizationManager.shared.currentLanguage))
        components.queryItems = queryItems

        // Final URL
        guard let url = components.url else {
            LoaderManager.shared.hide()
            SnackBarManager.shared.show(
                title: "App Error",
                message: "Something went wrong. Please try again later.",
                type: .error
            )
            throw NSError(
                domain: "NetworkServiceError",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Failed to construct final URL."]
            )
        }
      
        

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
                // ... (Scenario 1 above)
                print(apiError.localizedDescription)
            } else {
                // This 'else' block means the API response was NOT a decodable APIErrorResponse
                let responseString = String(data: data, encoding: .utf8) ?? "Unreadable error response."
                let userInfo: [String: Any] = [
                    NSLocalizedDescriptionKey: "Server error: HTTP Status Code \(httpResponse.statusCode)",
                    "statusCode": httpResponse.statusCode,
                    "responseBody": responseString
                ]

                // --- User-Friendly SnackBar Message Options ---
                let userMessage: String
                let userTitle: String

                switch httpResponse.statusCode {
                case 401: // Unauthorized
                    userTitle = "Authentication Required"
                    userMessage = "Your session has expired or you're not authorized. Please log in again."
                case 403: // Forbidden
                    userTitle = "Access Denied"
                    userMessage = "You don't have permission to perform this action."
                case 404: // Not Found (e.g., trying to access a non-existent resource)
                    userTitle = "Content Not Found"
                    userMessage = "The item you're looking for could not be found."
                case 500...599: // Server-side errors
                    userTitle = "Server Error"
                    userMessage = "We're experiencing technical difficulties. Please try again later."
                default: // Other client errors or unexpected server responses
                    userTitle = "Something Went Wrong"
                    userMessage = "An unexpected error occurred. Please try again."
                }
                LoaderManager.shared.hide()
                SnackBarManager.shared.show(
                    title: userTitle,
                    message: userMessage,
                    type: .error
                )

                throw NSError(domain: "NetworkServiceError", code: httpResponse.statusCode, userInfo: userInfo)
            }
        }

        // Step 6: Decode response
        if let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
           let parsedObject = T(JSON: jsonObject) { // Assuming T has an init(JSON:)
            return parsedObject
        } else {
            SnackBarManager.shared.show(
                title: "App Error", // A more user-friendly title
                message: "Something went wrong. Please try again later.", // Use your preferred message
                type: .error
            )
            throw NSError(domain: "NetworkServiceError", code: 3, userInfo: [ // Use a distinct error code
                NSLocalizedDescriptionKey: "Failed to decode/map server response to expected model type.",
                "receivedDataString": String(data: data, encoding: .utf8) ?? "N/A" // Good for debugging
            ])
        }
    }
    
    // MARK: - Image Upload Request
    // MARK: - Image Upload Request using Alamofire
    func uploadImage<T: Mappable>(
        endPoint: String,
        parameters: [String: Any]? = nil,
        imageData: Data?,
        fileName: String,
        responseType: T.Type,
        completion: @escaping (Result<T, AFError>) -> Void
    ) {
        // Step 0: Internet Check
            guard hasInternetConnection() else {
                LoaderManager.shared.hide()
                SnackBarManager.shared.show(
                    title: "Connection Error", // You might want a more user-friendly title too
                    message: "No internet connection. Please check your network settings.", // Or your preferred message
                    type: .error
                )
                let error = AFError.sessionTaskFailed(error: NSError(domain: "NetworkServiceError", code: URLError.notConnectedToInternet.rawValue, userInfo: [
                    NSLocalizedDescriptionKey: "No internet connection."
                ]))
                completion(.failure(error))
                return
            }
        // Construct the full endpoint
        let basePath = AppEnvironment.baseURL + endPoint

        // Break into components
        guard var components = URLComponents(string: basePath) else {
            LoaderManager.shared.hide()
            SnackBarManager.shared.show(
                title: "App Error",
                message: "Something went wrong. Please try again later.",
                type: .error
            )
            return
        }

        // Append language query safely
        var queryItems = components.queryItems ?? []
        queryItems.append(URLQueryItem(name: "lang", value: LocalizationManager.shared.currentLanguage))
        components.queryItems = queryItems

        // Final URL
        guard let url = components.url else {
            LoaderManager.shared.hide()
            SnackBarManager.shared.show(
                title: "App Error",
                message: "Something went wrong. Please try again later.",
                type: .error
            )
            return
        }
      
        

            // Step 2: Headers
            var headers: HTTPHeaders = [:]
            if let token = SessionManager.shared.getToken() {
                headers["Authorization"] = "Bearer \(token)"
            }

            // Step 3: Upload
            AF.upload(multipartFormData: { multipartFormData in
                // Add Parameters
                if let params = parameters {
                    for (key, value) in params {
                        if let stringData = "\(value)".data(using: .utf8) {
                            multipartFormData.append(stringData, withName: key)
                        }
                    }
                }

                // Add Image
                if let imageData = imageData {
                    let uniqueName = UUID().uuidString + ".png"
                    multipartFormData.append(imageData, withName: fileName, fileName: uniqueName, mimeType: "image/png")
                }

            }, to: url, method: .put, headers: headers)
            .validate()
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        if let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                           let mapped = T(JSON: jsonObject) {
                            completion(.success(mapped))
                        } else {
                            // Scenario 1: JSON valid, but mapping to model failed
                            print("Mapping failed: \(String(data: data, encoding: .utf8) ?? "No readable content")")
                            let error = AFError.responseSerializationFailed(reason: .inputDataNilOrZeroLength) // Consider a more specific AFError reason if available
                            LoaderManager.shared.hide()
                            SnackBarManager.shared.show(
                                title: "App Error", // User-friendly title
                                message: "We couldn't understand the information received. Please try again later.", // Actionable/informative message
                                type: .error
                            )
                            completion(.failure(error))
                        }
                    } catch {
                        // Scenario 2: JSON serialization itself failed
                        print("JSON serialization error: \(error)")
                        LoaderManager.shared.hide()
                        SnackBarManager.shared.show(
                            title: "Server Response Error", // More descriptive title
                            message: "We received unexpected data from the server. Please try again later.", // Explains the issue without jargon
                            type: .error
                        )
                        completion(.failure(AFError.responseSerializationFailed(reason: .jsonSerializationFailed(error: error))))
                    }

                case .failure(let error):
                    // Scenario 3: General network/Alamofire failure
                    var userMessage: String
                    let userTitle: String
                    
                    // Try to get a more specific message from the error itself
                    if let afError = error.asAFError {
                        switch afError {
                        case .sessionTaskFailed(let urlError as URLError):
                            switch urlError.code {
                            case .notConnectedToInternet:
                                userTitle = "No Internet"
                                userMessage = "It looks like you're offline. Please check your connection."
                            case .timedOut:
                                userTitle = "Connection Timed Out"
                                userMessage = "The request took too long to respond. Please try again."
                            case .cannotConnectToHost, .cannotFindHost:
                                userTitle = "Connection Problem"
                                userMessage = "We're having trouble reaching the server. Please try again later."
                            case .cancelled:
                                userTitle = "Request Canceled"
                                userMessage = "Your request was canceled." // Or "The operation was canceled."
                            default:
                                userTitle = "Network Error"
                                userMessage = "A network error occurred. Please try again. (\(urlError.localizedDescription))"
                            }
                        case .responseValidationFailed(let reason):
                            // This is often handled by your HTTPURLResponse check earlier, but good to have a fallback
                            userTitle = "Server Issue"
                            userMessage = "The server responded with an error. Please try again later."
                            if case let .unacceptableStatusCode(code) = reason {
                                userMessage = "The server returned an error: Code \(code). Please try again later."
                            }
                        default:
                            userTitle = "Request Failed"
                            userMessage = "An unexpected error occurred. Please try again."
                        }
                    } else {
                        // Generic fallback if it's not an AFError or not specifically handled
                        userTitle = "Request Failed"
                        userMessage = "An unexpected error occurred. Please try again."
                    }

                    // If there's an actual data payload in the error response, print it for debugging, but don't show to user unless it's an APIErrorResponse.
                    if let data = response.data {
                         print("Server error response data: \(String(data: data, encoding: .utf8) ?? "Unreadable error body")")
                    }

                    LoaderManager.shared.hide()
                    SnackBarManager.shared.show(
                        title: userTitle,
                        message: userMessage,
                        type: .error
                    )
                    completion(.failure(error)) // Propagate the original error for internal handling
                }
            }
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
