//
//  Favorite.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 21/05/25.
//

import SwiftUI


struct Favorite: View {
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width

    // 1. Initialize the FavoriteProductsViewModel as a StateObject
    @StateObject private var viewModel = FavoriteProductsViewModel()

    @EnvironmentObject var router: AppRouter

    var body: some View {
  
            VStack {
                HeaderTitleView(title: "Favorite")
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
                            FavoriteEmptyStateView()
                        } else if let products = viewModel.favoriteProducts, !products.isEmpty {
                            // Display favorite products in a grid
                        
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                                ForEach(products) { product in // Use product.id for identifiable ForEach
                                    Button(action: {
                                        router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil)) // Or .productDetailView(product: product)
                                    }) {
                                        ProductCard1(
                                            product: product,
                                            onHeartTap: { print("Heart tapped for \(String(describing: product.name))") },
                                            onCartTap: { print("Cart tapped for \(product.name ?? "")") }
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal, w * 0.04)
                        } else if let products = viewModel.favoriteProducts, products.isEmpty  {
                            // No favorite products found
                            FavoriteEmptyStateView()
                        }
                    }
                    .padding(.bottom , w * 0.05)
                }
            }
         
        .navigationBarBackButtonHidden(true) // Hide the back button
        .navigationBarHidden(true)
   
        .task {
            await fetchFavoriteProducts()
        }
        // 3. Add pull-to-refresh functionality
        .refreshable {
            Task {
                await fetchFavoriteProducts(forceRefresh: true)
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
}

#Preview {
    Favorite()
}
