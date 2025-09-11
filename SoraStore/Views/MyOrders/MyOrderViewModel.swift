//
//  MyOrderViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation

@MainActor
class MyOrderViewModel: ObservableObject {

    // MARK: - Published Properties
    @Published var myOrderModel: MyOrderResponseModel?
    @Published var errorMessage: String = ""
    @Published var isLoading: Bool = false

    // MARK: - Fetch Orders
    func fetchMyOrder() async {
        errorMessage = ""
       // isLoading = true

        do {
            let response: MyOrderResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.myOrders,
                method: .get,
                responseType: MyOrderResponseModel.self
            )

            debugPrint("✅ My Orders fetched successfully: \(response.message ?? "")")

            if response.status ?? false {
                myOrderModel = response
            } else {
                myOrderModel = response
                errorMessage = response.message ?? "Failed to load your orders."
            }

        } catch {
            errorMessage = error.localizedDescription
            debugPrint("❌ My Orders fetch error: \(error.localizedDescription)")
        }

       // isLoading = false
    }
}
