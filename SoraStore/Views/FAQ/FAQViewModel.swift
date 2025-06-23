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
        isLoading = true
        errorMessage = ""

        do {
            let response: FAQResponseModel = try await NetworkService.shared.performRequest(
                endPoint: APIConstants.Endpoints.faq,
                method: .get,
                responseType: FAQResponseModel.self
            )

            if response.status {
                self.faqs = response.faqs
            } else {
                self.errorMessage = response.message
            }
        } catch {
            self.errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

