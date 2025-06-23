//
//  ProductDetailViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Combine

@MainActor
class ProductDetailViewModel: ObservableObject {
    @Published var productDetail: ProductDetail?
    @Published var isLoading = false
    @Published var errorMessage = ""

    func fetchProductDetail(id: Int) async {
        isLoading = true
        errorMessage = ""
        debugPrint("Product id \(id)")
        do {
            let response: ProductDetailResponse = try await NetworkService.shared.performRequest(
                endPoint: "\(APIConstants.Endpoints.productDetails)\(id)",
                method: .get,
                responseType: ProductDetailResponse.self
            )

            if response.status {
                productDetail = response.data
            } else {
                errorMessage = response.message
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
