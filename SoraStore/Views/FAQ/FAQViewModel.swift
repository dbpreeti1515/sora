//
//  FAQViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation

@MainActor
class FAQViewModel: ObservableObject {
    @Published var faqs: [FAQModel] = []
    @Published var isLoading = false
    @Published var errorMessage = ""

    func fetchFAQs() async {
//        LoaderManager.shared.show()
        errorMessage = ""

        do {
            let response: FAQResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.faq,
                method: .get,
                responseType: FAQResponseModel.self
            )
//            LoaderManager.shared.hide()
            if response.status ?? false {
                self.faqs = response.faq ?? []
            } else {
                self.errorMessage = response.message ?? ""
            }
        } catch {
//            LoaderManager.shared.hide()
            self.errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

