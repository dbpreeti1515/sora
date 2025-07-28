//
//  OrderDetailViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation

@MainActor
class OrderDetailViewModel: ObservableObject {

    // MARK: - Published Properties
    @Published var orderDetail: OrderDetailResponseModel?
    @Published var errorMessage: String = ""
    @Published var isLoading: Bool = false

    // MARK: - Fetch Order Details
    func fetchOrderDetails(orderId: String) async {
        errorMessage = ""
        LoaderManager.shared.show()
        
        let endpoint = APIConstants.Endpoints.orderDetail + orderId
        
        do {
            let response: OrderDetailResponseModel = try await NetworkService.shared.performRequest(
                endPoint: endpoint,
                method: .get,
                responseType: OrderDetailResponseModel.self
            )
           // LoaderManager.shared.hide()
            debugPrint("✅ Order detail fetch success:", response.message ?? "")
            
            if response.status ?? false {
                orderDetail = response
            } else {
                errorMessage = response.message ?? "Failed to load order details."
            }

        } catch {
           // LoaderManager.shared.hide()
            errorMessage = error.localizedDescription
            debugPrint("❌ Order detail fetch error:", error.localizedDescription)
        }
        
       // isLoading = false
    }
}
