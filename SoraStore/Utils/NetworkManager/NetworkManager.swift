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
    
    // MARK: - Image Upload Request
    // MARK: - Image Upload Request using Alamofire
       func uploadImage<T: Decodable>(
           endPoint: String,
           parameters: [String: Any]? = nil,
           imageData: Data?,
           fileName: String, // The name of the file parameter in the multipart form, e.g., "profile_image"
           responseType: T.Type,
           completion: @escaping (Result<T, AFError>) -> Void // Added completion handler
       ) {
           // Step 0: Check internet connection
           guard hasInternetConnection() else {
               let error = AFError.sessionTaskFailed(error: NSError(domain: "NetworkServiceError", code: URLError.notConnectedToInternet.rawValue, userInfo: [
                   NSLocalizedDescriptionKey: "No internet connection."
               ]))
               completion(.failure(error))
               return
           }

           // Step 1: Construct full URL
           guard let url = URL(string: AppEnvironment.baseURL + addLanguageFromQuery(endPoint)) else {
               let error = AFError.invalidURL(url: AppEnvironment.baseURL + addLanguageFromQuery(endPoint))
               completion(.failure(error))
               return
           }

           // Step 2: Create a multipart form data upload request using Alamofire
           var headers: HTTPHeaders = [
                "Content-Type": "multipart/form-data" // Alamofire automatically sets this header for multipart
           ]

           if let token = SessionManager.shared.getToken() {
               headers["Authorization"] = "Bearer \(token)"
           }

           // Use AF.upload directly for multipart form data
           AF.upload(multipartFormData: { multipartFormData in
               // Add parameters as fields to the form data
               if let params = parameters {
                   for (key, value) in params {
                       // Convert different types of parameters to Data and append
                       if let stringValue = value as? String, let data = stringValue.data(using: .utf8) {
                           multipartFormData.append(data, withName: key)
                       } else if let intValue = value as? Int, let data = "\(intValue)".data(using: .utf8) {
                           multipartFormData.append(data, withName: key)
                       }
                       // Add more type handling if needed (e.g., Bool, Double)
                   }
               }

               // Generate a unique image name for the upload if not provided
               let uniqueImageName = UUID().uuidString + ".png" // Or use "image.png", "photo.jpeg" etc.
               let mimeType = "image/png" // Or "image/jpeg" based on your image data

               // Add the image data to the form
               if let imageData = imageData {
                   // `withName` is the key for the image file on the server, e.g., "file" or "image"
                   multipartFormData.append(imageData, withName: fileName, fileName: uniqueImageName, mimeType: mimeType)
               } else {
                   // Optionally handle the case where imageData is nil
                   print("Warning: imageData is nil. No image will be uploaded.")
                   // If imageData is mandatory, you might want to call completion(.failure(...)) here
               }
           }, to: url, method: .put, headers: headers)
           .validate() // Validate success status codes (200-299)
           // Step 3: Perform the request and handle the response using a completion handler
           .responseDecodable(of: responseType.self) { response in
               // Step 4: Check if the response was successful and return/throw
               switch response.result {
               case .success(let decodedResponse):
                   completion(.success(decodedResponse))
               case .failure(let error):
                   // It's often helpful to inspect the underlying data or response
                   if let data = response.data {
                       let errorString = String(data: data, encoding: .utf8) ?? "Unable to decode error data"
                       print("Server error response: \(errorString)")
                   }
                   completion(.failure(error)) // Pass the Alamofire error to the completion handler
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
