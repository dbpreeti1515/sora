//
//  GlobalApisViewModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/08/25.
//

import Combine


@MainActor
class GlobalApisViewModel: ObservableObject {
    
    @MainActor
    func getCartCount() async {
        let endUrl = "\(APIConstants.Endpoints.getcount)"
       
        do {
            let response: GlobalResponseMode = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: GlobalResponseMode.self
            )

            if response.status == true {
                BottomViewModel.shared.cartItemCount = response.data ?? 0
            } else {
                print("API responded with status = false")
            }
        } catch {
            print("Network error while fetching cart count: \(error.localizedDescription)")
        }

     
    }
}
