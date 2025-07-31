import Foundation

@MainActor
class NotificationViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var notificationResponse: NotificationResponseModel?
    @Published var errorMessage: String = ""
    @Published var isLoading: Bool = false

    // MARK: - Toggle Notification ON/OFF
    func notificationOnAndOff(status: Bool, completion: @escaping (Bool) -> Void) async {
        errorMessage = ""
        isLoading = true
       
        let params: [String: Any] = [
            APIConstants.bodyParams.kEnabled: status
        ]

        do {
            let response: AddToCartResponse = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.notificationsOff,
                method: .post,
                params,
                responseType: AddToCartResponse.self
            )
           
            debugPrint("✅ Notification toggle success:", response.message ?? "")
            
            if response.status ?? false {
                completion(true)
            } else {
                errorMessage = response.message ?? ""
                completion(false)
            }
        } catch {
            errorMessage = error.localizedDescription
            debugPrint("❌ Notification toggle error:", error.localizedDescription)
            completion(false)
        }
        isLoading = false
        
    }

    // MARK: - Fetch Notification List
    func fetchNotification(completion: @escaping (Bool) -> Void) async {
        errorMessage = ""
        isLoading = true
        LoaderManager2.shared.show()
        do {
            let response: NotificationResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.notificationsList,
                method: .get,
                responseType: NotificationResponseModel.self
            )

            debugPrint("✅ Notification fetch success:", response.message ?? "")

            if response.status ?? false {
                notificationResponse = response
                completion(true)
            } else {
                errorMessage = response.message ?? "Failed to load notifications."
                completion(false)
            }
        } catch {
            errorMessage = error.localizedDescription
            debugPrint("❌ Notification fetch error:", error.localizedDescription)
            completion(false)
        }
        LoaderManager2.shared.hide()
        isLoading = false
    }
}
