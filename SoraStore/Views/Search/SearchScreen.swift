import SwiftUI

struct SearchScreen: View {
    @StateObject private var viewModel = SearchViewModel()
    @StateObject private var favoriteModel = ProductDetailViewModel()
    @StateObject private var store = ProductStore.shared
    @State private var searchText: String = ""
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        VStack(spacing: 8) {
            // MARK: - Header
            HeaderView(title: "View All Product")
    
//            HStack {
//                TextField("Search...", text: $searchText)
//                    .onChange(of: searchText) { _, newValue in
//                        Task {
//                            await viewModel.searchProducts(query: newValue, reset: true)
//                        }
//                    }
//                    .frame(height: 48)
//                    .padding(.leading, 16)
//                    .submitLabel(.search)
//                    .textInputAutocapitalization(.none)
//                    .foregroundColor(.black)
//
//                if !searchText.isEmpty {
//                    Button(action: {
//                        searchText = ""
//                          Task {
//                              // Call default product list when clearing search
//                              await viewModel.getProductList(reset:true) { _ in }
//                          }
//                    }) {
//                        Image(systemName: "xmark.circle.fill")
//                            .foregroundColor(.gray)
//                            .padding(.trailing, 12)
//                    }
//                    .transition(.opacity) // smooth fade in/out
//                    .animation(.easeInOut(duration: 0.2), value: searchText.isEmpty)
//                }
//            }
//            .background(
//                RoundedRectangle(cornerRadius: 24)
//                    .stroke(AppColors.primary, lineWidth: 1.5)
//                    .background(AppColors.textFieldBgColor.cornerRadius(24))
//            )
//            .padding(.horizontal)
            
            // MARK: - Content
            if viewModel.page == 1 {
                ScrollView {
                      LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                          ForEach(0..<8, id: \.self) { _ in
                              GridShimmerPlaceholderView()
                          }
                      }
                      .padding(.horizontal, 12)
                  }
            } else if let error = viewModel.errorMessage {
                ErrorMessageView(message: error)
                    .padding()
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                        ForEach(viewModel.products ?? [], id: \.id) { product in
                            ProductGridCard(product: product) {
                                Task {
                                    await favoriteModel.addToFavorite(product_id: product.id?.description ?? "")
                                    if favoriteModel.addCardResponse?.status ?? false,
                                       let index = viewModel.products?.firstIndex(where: { $0.id == product.id }) {
                                        
                                        viewModel.products?[index].isfavourite?.toggle()
                                        
                                        store.addOrUpdateProduct(
                                            productId: product.id?.description ?? "0",
                                            count: viewModel.products?[index].quantity ?? 0,
                                            favourite: viewModel.products?[index].isfavourite ?? false
                                        )
                                    }
                                }
                            } onAddProductQuantity: {
                                // Handle add quantity
                            } onRemovePrudctQuantity: {
                                // Handle remove quantity
                            }
                            .onTapGesture {
                                router.navigate(to: .productDetailView(productId: product.id))
                            }
                            .onAppear {
                                // Infinite Scroll Trigger
                                if product.id == viewModel.products?.last?.id,
                                   viewModel.canLoadMorePages,
                                   !viewModel.isLoadingProducts {
                                    Task {
                                        await viewModel.getProductList(reset: false) { _ in }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    // MARK: - Pagination Loader
                    if viewModel.canLoadMorePages && viewModel.isLoadingProducts {
                        ProgressView()
                            .padding()
                    }
                 
                }
            }
        }
        .onAppear {
            Task {
                await viewModel.getProductList(reset: true) { _ in }
            }
        }
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.white.frame(height: 0)
        }
    }
}

#Preview {
    SearchScreen()
}
