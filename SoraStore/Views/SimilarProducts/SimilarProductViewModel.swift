import Combine


@MainActor
class SimilarProductViewModel: ObservableObject {
    @Published var products: [ProductModel] = []
   // @Published var meta: MetaModel?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil


    func fetchSimilarProductsList(id: String) async {
      
        isLoading = true
    
        errorMessage = nil

        let endUrl = "\(APIConstants.Endpoints.productDetails)\(id)"
        products.removeAll()
        LoaderManager.shared.show()
        do {
            let response: ProductDetailResponse = try await NetworkService.shared.performRequest(
                endPoint: endUrl,
                method: .get,
                responseType: ProductDetailResponse.self
            )
            LoaderManager.shared.hide()
            if response.status == true {
                let newProducts = response.data?.similarProducts ?? []
                products.append(contentsOf: newProducts)
             
            } else {
                errorMessage = response.message ?? "Something went wrong"
                products = []
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    
    }

  
}
