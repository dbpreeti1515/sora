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
 
    
    var body: some View {
  
            VStack {
                HeaderTitleView(title: "Favorite")
                if SessionManager.shared.isLoggedIn {
                    ZStack{
                        
                        ScrollView {
                            VStack {
                                // Conditional UI based on ViewModel state
                                if viewModel.isLoading {
                                    // Show loading indicator (e.g., Shimmer or ProgressView)
                                    VStack(spacing: 10) {
                                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                                            ForEach(0..<8, id: \.self) { _ in
                                                ProductCardShimmer()
                                                   
                                            }
                                        }
                                    }
                                    .padding(.horizontal, w * 0.04)
                                } else if !viewModel.errorMessage.isEmpty {
                                    // Show error message
                                    Spacer()
                                        .frame(height: 50)
                                    FavoriteEmptyStateView()
                                } else if let products = viewModel.favoriteProducts, !products.isEmpty {
                                    // Display favorite products in a grid
                                
                                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                                        ForEach(products) { product in // Use product.id for identifiable ForEach
                                            productCardView(product: product)
                                        }
                                    }
                                    .padding(.horizontal, w * 0.04)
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
                                        LottieView1("loading_animation")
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
         
        .navigationBarBackButtonHidden(true) // Hide the back button
        .navigationBarHidden(true)
   
        .task {
            if SessionManager.shared.isLoggedIn {
              //  guard !hasLoaded else { return }
                      //self.hasLoaded = true
                      overlayOpacity = 1.0
                      newLoader = true
                      await fetchFavoriteProducts()
                      
                      
                      DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                          withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                              overlayOpacity = 0.0 // Start the fade-out animation
                          }

                          // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                          // This duration should match or be slightly longer than the 'withAnimation' duration.
                          DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                              newLoader = false // Remove the loader entirely
                          }
                      }
            }
       
        }
        // 3. Add pull-to-refresh functionality
        .refreshable {
            if SessionManager.shared.isLoggedIn {
                overlayOpacity = 1.0
                newLoader = true
                Task {
                    await fetchFavoriteProducts(forceRefresh: true)
                }
                
      
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                    withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                        overlayOpacity = 0.0 // Start the fade-out animation
                    }

                    // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                    // This duration should match or be slightly longer than the 'withAnimation' duration.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                        newLoader = false // Remove the loader entirely
                    }
                }
            }
        }
    }

    // Helper function to call the ViewModel's fetch method
    func fetchFavoriteProducts(forceRefresh: Bool = false) async {
        await viewModel.getFavoriteProducts(forceRefresh: forceRefresh) { status in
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
            router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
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
    Favorite()
}
