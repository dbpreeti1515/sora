//
//  NotificationViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 19/06/25.
//


import Foundation

@MainActor // Ensures all UI updates happen on the main thread
class NotificationViewModel: ObservableObject {

    // MARK: - Published Properties (State for the View)
    @Published var errorMessage: String = "" // To display any error messages
    @Published var isLoading: Bool = false    // To indicate if data is currently being fetched
    @Published var notificationResponse: NotificationResponseModel?
    
    func notificationOnAndOff(status:Bool,completion: @escaping (Bool) -> Void) async {
        errorMessage = ""
        isLoading = true
        var params = [String:Any]()
        params[APIConstants.bodyParams.kEnabled] = status
 
        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.notificationsOff,
                method: .post, // Or .post, depending on your API
                params,
                responseType: AddToCartResponse.self
            )
            debugPrint("get Notification fetch success: \(response.message)")
            isLoading = false
            // 6. Process the API response.
            if response.status {
              
                completion(true) // Signal success
            } else {
                self.errorMessage = response.message // Set error message from API
                completion(false) // Signal failure
            }

        } catch {
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("Notification fetch error: \(error.localizedDescription)")
            completion(false) // Signal failure
        }
    }
    
    func fetchNotification(completion: @escaping (Bool) -> Void) async {
        errorMessage = ""
        isLoading = true
 
        do {
            let response: NotificationResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.notificationsList,
                method: .get, // Or .post, depending on your API
                responseType: NotificationResponseModel.self
            )
            debugPrint("get Notification fetch success: \(response.message ?? "")")
            isLoading = false
            // 6. Process the API response.
            if response.status ?? false {
                notificationResponse = response
                completion(true) // Signal success
            } else {
                self.errorMessage = response.message ?? "" // Set error message from API
                completion(false) // Signal failure
            }

        } catch {
            isLoading = false
            // 7. Handle any network or decoding errors.
            self.errorMessage = error.localizedDescription
            debugPrint("Notification fetch error: \(error.localizedDescription)")
            completion(false) // Signal failure
        }
    }
}
