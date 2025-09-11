//
//  PageViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation

@MainActor
class PageViewModel: ObservableObject {
    @Published var pageContent: PageContentData?
    @Published var isLoading = false
    @Published var errorMessage = ""

    func fetchPage(endpoint: String) async {
        errorMessage = ""
       // isLoading = true
//        LoaderManager.shared.show()
        do {
            let response: PageContentResponse = try await NetworkService.shared.performRequest(
                endPoint: endpoint,
                method: .get,
                responseType: PageContentResponse.self
            )
//            LoaderManager.shared.hide()
            if response.status ?? false, let data = response.data {
                pageContent = data
            } else {
                errorMessage = response.message ?? "Failed to fetch page."
            }
        } catch {
//            LoaderManager.shared.hide()
            errorMessage = error.localizedDescription
        }
        
       // isLoading = false
    }
}
