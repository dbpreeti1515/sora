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
        NavigationView {
            ScrollView {
                VStack {
                    HStack {
                        MyMontserratText(text: "Favorite", fontSize: w * 0.1, fontWeight: .bold)
                        Spacer()
                    }
                    .padding(.horizontal, w * 0.04)

                    // Conditional UI based on ViewModel state
                    if viewModel.isLoading {
                        // Show loading indicator (e.g., Shimmer or ProgressView)
                        VStack(spacing: 10) {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                                ForEach(0..<8, id: \.self) { _ in
                                    ProductCardShimmer()
                                       
                                }
                            }
                        }
                        .padding(.horizontal, w * 0.04)
                    } else if !viewModel.errorMessage.isEmpty {
                        // Show error message
//                        ErrorMessageView(message: viewModel.errorMessage)
//                            .padding()
                    } else if let products = viewModel.favoriteProducts, !products.isEmpty {
                        // Display favorite products in a grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(products) { product in // Use product.id for identifiable ForEach
                                Button(action: {
                                    router.navigate(to: .productDetailView(productId: product.id)) // Or .productDetailView(product: product)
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
                    } else {
                        // No favorite products found
                        ContentUnavailableView("No Favorites Yet", systemImage: "heart.fill", description: Text("Start adding products to your wishlist!"))
                            .padding()
                    }
                }
            }
            // 2. Call `getFavoriteProducts` when the view appears or app becomes active
            .onAppear(perform: {
                Task {
                    await fetchFavoriteProducts()
                }
             
            })
            // 3. Add pull-to-refresh functionality
            .refreshable {
                Task {
                    await fetchFavoriteProducts(forceRefresh: true)
                }
            }
            .navigationBarBackButtonHidden(true) // Hide the back button
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.clear
                    .frame(height: 0)
                    .background(Color.white)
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
//struct Favorite: View {
//    let h = UIScreen.main.bounds.height
//    let w = UIScreen.main.bounds.width
//    @EnvironmentObject var router: AppRouter
//    var body: some View {
//        NavigationView {
//            ScrollView{
//                VStack{
//                    HStack {
//                        
//                        
//                        MyMontserratText(text: "Favorite",fontSize: w*0.1,fontWeight: .bold)
//
//                        
//                        Spacer()
//                        
//           
//                    }
//                    .padding(.horizontal, w * 0.04)
//                    ScrollView {
//                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
//                            ForEach(products, id: \.name) { product in
//                                
//                                
//                                Button(action:{
//                                    router.navigate(to: .productDetailView)
//                                }){
//                                    ProductCard(
//                                        product: product,
//                                        onHeartTap: { print("Added to favorites") },
//                                        onCartTap: { print("Added to cart") }
//                                    )}
//                            }
//                        }
//                        .padding(.horizontal, w * 0.04)
//                    }
//                    
//                }
//            }
//            .navigationBarBackButtonHidden(true) // Hide the back button
//            .navigationBarHidden(true)
//            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
//                        Color.clear
//                            .frame(height: 0)
//                            .background(Color.white)
//                    }
//            
//        }
//    }
//}

#Preview {
    Favorite()
}
