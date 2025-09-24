//
//  Favorite.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 21/05/25.
//

import SwiftUI


struct Favorite: View {

    // 1. Initialize the FavoriteProductsViewModel as a StateObject
    @StateObject private var viewModel = FavoriteProductsViewModel()
    @StateObject private var favoriteModel = ProductDetailViewModel()
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    @StateObject private var store = ProductStore.shared

    @EnvironmentObject var router: AppRouter
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false
    @State private var refreshID = UUID()
    @Binding var selectedTab: Int
    
    var body: some View {
  
            VStack {
                HeaderTitleView(title: "Favorite")
                if SessionManager.shared.isLoggedIn {
                    ZStack{
                        
                        ScrollView {
                            VStack {
//                                // Conditional UI based on ViewModel state
//                                if viewModel.isLoading {
//                                    // Show loading indicator (e.g., Shimmer or ProgressView)
//                                    VStack(spacing: 10) {
//                                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
//                                            ForEach(0..<8, id: \.self) { _ in
//                                                ProductCardShimmer()
//                                                   
//                                            }
//                                        }
//                                    }
//                                    .padding(.horizontal, w * 0.04)
//                                } else
                                
                                if !viewModel.errorMessage.isEmpty {
                                    // Show error message
                                    Spacer()
                                        .frame(height: 50)
                                    FavoriteEmptyStateView()
                                } else if let products = viewModel.favoriteProducts, !products.isEmpty {
                                    // Display favorite products in a grid
                                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                                        ForEach(Array(products.enumerated()), id: \.element.id) { index, product in
                                            productCardView(product: product)
                                                .background(
                                                    GeometryReader { geoProxy in
                                                        Color.clear.onAppear {
                                                            let minY = geoProxy.frame(in: .global).minY
                                                            let screenHeight = UIScreen.main.bounds.height
                                                            if index == products.count - 1,
                                                               let meta = viewModel.meta,
                                                               minY < screenHeight,
                                                               viewModel.currentPage < (meta.totalPages ?? 1),
                                                               !viewModel.isLoading {
                                                                Task {
                                                                    await viewModel.loadNextPage { _ in }
                                                                }
                                                            }
                                                        }
                                                    }
                                                )
                                                .id(product.id)
                                        }
                                    }
                                    .padding(.horizontal, w * 0.04)
                                    // ⏳ Show loading more indicator at bottom
                                    if viewModel.isLoading && !(viewModel.favoriteProducts?.isEmpty ?? false) {
                                        ProgressView()
                                            .padding(.top, 10)
                                    }
                                    
                                } else if let products = viewModel.favoriteProducts, products.isEmpty  {
                                    // No favorite products found
                                    Spacer()
                                        .frame(height: 50)
                                    FavoriteEmptyStateView()
                                }
                                
                            }
                            .padding(.bottom , w * 0.05)
                        }

                        
                        if newLoader {
                            Color.white
                                .ignoresSafeArea()
                                .opacity(overlayOpacity) // Apply opacity to the entire overlay
                                .overlay(
                                    VStack {
                                        LottieView1(localizationManager.currentLanguage == "ar" ? "loaderArabic" : "loading_animation")
                                            .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                           
                                    }
                                )
                                .transition(.opacity) // This transition applies when 'newLoader' changes
                                .zIndex(1)
                        }
                    }
                } else if SessionManager.shared.isGuest {
                    ScrollView(showsIndicators: false) {
                        LoginRequiredView {
                            router.navigate(to: .changeAccount)
                        }
                    }
                }
               
            }
            .id(refreshID)
            .environmentObject(localizationManager)
            .noInternetOverlay(onRetry: {
                try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
                   if NetworkMonitor.shared.isConnected {
                       // maybe refresh your API or UI here
                        apiCall()
                   }
            })

        .navigationBarBackButtonHidden(true) // Hide the back button
        .navigationBarHidden(true)
   
        .task {
            apiCall()
       
        }
        // 3. Add pull-to-refresh functionality
        .refreshable {
            apiCall()
        }
    }
    
    func apiCall() {
        if SessionManager.shared.isLoggedIn {
            overlayOpacity = 1.0
            newLoader = true
            Task {
                await fetchFavoriteProducts()
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { // Increased initial delay
                withAnimation(.easeInOut(duration: 0.1)) { // Adjusted fade-out duration
                    overlayOpacity = 0.0 // Start the fade-out animation
                    newLoader = false
                }
            }
        }
    }

    // Helper function to call the ViewModel's fetch method
    func fetchFavoriteProducts(forceRefresh: Bool = false) async {
        await viewModel.resetAndReload { status in
            if status {
                debugPrint("Favorite products fetch success.")
            } else {
                debugPrint("Favorite products fetch failed.")
            }
        }
    }
    
    @ViewBuilder
    func productCardView(product: ProductModel) -> some View {
        Button(action: {
            NavigationCallbackManager.shared.onMyOrderCompletion = {
                         selectedTab = 0
              }
            router.navigate(to: .productDetailView(productId: product.id))
        }) {
            ProductGridCard(product: product) {
                Task {
                    await favoriteModel.addToFavorite(product_id: product.id?.description ?? "0")
                    if favoriteModel.addCardResponse?.status ?? false,
                       let index =  viewModel.favoriteProducts?.firstIndex(where: { $0.id == product.id }) {
                        viewModel.favoriteProducts?[index].isfavourite?.toggle()
                        store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: viewModel.favoriteProducts?[index].quantity ?? 0, favourite: false)
                        viewModel.favoriteProducts?.remove(at: index)
                    }
                }
            } onAddProductQuantity: {
                let currentQuantity = product.quantity ?? 0
                let updatedQuantity = currentQuantity + 1
                
                Task {
                    await favoriteModel.addToCartNew(
                        product_id: product.id?.description ?? "0",
                        quantity: "\(updatedQuantity)"
                    )
                    
                    if favoriteModel.addCardResponse?.status ?? false,
                       let index = viewModel.favoriteProducts?.firstIndex(where: { $0.id == product.id }) {
                        viewModel.favoriteProducts?[index].quantity = updatedQuantity
                        bottomValueUpdate.cartItemCount += 1
                        store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: updatedQuantity, favourite: false)
                    }
                }
            } onRemovePrudctQuantity: {
                let updatedQuantity = max((product.quantity ?? 0) - 1, 0)
                
                Task {
                    await favoriteModel.addToCartNew(
                        product_id: product.id?.description ?? "0",
                        quantity: "\(updatedQuantity)"
                    )
                    
                    if favoriteModel.addCardResponse?.status ?? false,
                       let index = viewModel.favoriteProducts?.firstIndex(where: { $0.id == product.id }) {
                        viewModel.favoriteProducts?[index].quantity = updatedQuantity
                        
                        store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: updatedQuantity, favourite: false)
                        if updatedQuantity != 0 {
                            bottomValueUpdate.cartItemCount -= 1
                        }
                    }
                }
            }
            
        }
    }
}

#Preview {
    Favorite(selectedTab: .constant(0))
}
