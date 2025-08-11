//
//  HomeCateListView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//
import SwiftUI


struct SimilarProductsView: View {
    @StateObject private var viewModel = SimilarProductViewModel()
    @StateObject private var favoriteModel = ProductDetailViewModel()
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    @EnvironmentObject var router: AppRouter
    @State var categoriesId: Int?
    @State var categoriesName: String?

    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0

    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height
    @State private var offsetY: CGFloat = -4
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                BackButton()
                Spacer()
                HeaderTitleView(title: categoriesName ?? "New Arrivals")
                Spacer()
                Button(action: {
                    router.navigate(to: .cartView(fromWare: "showBackButton", index: 0))
                }) {
                    CartMenu(bottomValueUpdate: bottomValueUpdate, offsetY: $offsetY)
                }
            }
            .padding(.horizontal, screenHeight * 0.015)


            // Products
            if viewModel.isLoading && viewModel.products.isEmpty {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: screenWidth * 0.043) {
                        ForEach(0..<8) { _ in
                            ProductCardShimmer()
                        }
                    }
                    .padding(.horizontal, screenWidth * 0.04)
                }
            } else if !viewModel.products.isEmpty {
                GeometryReader { geo in
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: screenWidth * 0.043) {
                            ForEach(viewModel.products.indices, id: \.self) { index in
                                let product = viewModel.products[index]
                                Button(action: {
                                    router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
                                }) {
                                    ProductGridCard(product: product) {
                                        Task {
                                            await favoriteModel.addToFavorite(product_id: product.id?.description ?? "0")
                                            if favoriteModel.addCardResponse?.status ?? false {
                                                viewModel.products[index].isfavourite?.toggle()
                                               
                                            }
                                        }
                                    } onAddProductQuantity: {
                                        offsetY = -80
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                                        if SessionManager.shared.isLoggedIn {
                                            let currentQuantity =  viewModel.products[index].quantity
                                            let updatedQuantity = (currentQuantity ?? 0) + 1
                                           
                                            Task {
                                                await favoriteModel.addToCartNew(
                                                    product_id: product.id?.description ?? "0",
                                                    quantity: "\(updatedQuantity)"
                                                )

                                                if favoriteModel.addCardResponse?.status ?? false {
                                                    viewModel.products[index].quantity = updatedQuantity
                                                    bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount +  1
                                                 
                                                }
                                            }
                                        } else if SessionManager.shared.isGuest {
                                            guard let id = product.id?.description else {
                                                    print("Invalid product")
                                                    return
                                                }

                                                let productId = id
                                                let price = product.price ?? "0"
                                                let filteredPrice = price.filter { "0123456789.".contains($0) }
                                                let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) ?? 0
                                                let newQuantity = currentQuantity + 1

                                                // Update local quantity
                                               viewModel.products[index].quantity = newQuantity

                                                // Add/update Core Data
                                                CoreDataManager.shared.addOrUpdateCartItem(
                                                    productId: productId,
                                                    quantity: newQuantity,
                                                    price: filteredPrice,
                                                    attribute: nil
                                                )

                                                // Update cart count
                                                bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount + 1

                                                if currentQuantity == 0 {
                                                    print("First time adding")
                                                }
                                        }
                                        
                                     
                                            offsetY = -4
                                        }
                                    } onRemovePrudctQuantity: {
                                        offsetY = -80
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                                        if SessionManager.shared.isLoggedIn {
                                            let updatedQuantity = max((product.quantity ?? 0) - 1, 0)
                                          
                                            Task {
                                                await favoriteModel.addToCartNew(
                                                   product_id: product.id?.description ?? "0",
                                                   quantity: "\(updatedQuantity)"
                                                )
                                                
                                                if favoriteModel.addCardResponse?.status ?? false {
                                                    viewModel.products[index].quantity = updatedQuantity
                                                    if updatedQuantity != 0 {
                                                        bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount - 1
                                                    }
                                                }
                                            }
                                        } else if SessionManager.shared.isGuest {
                                            guard let id = product.id?.description else {
                                                    print("Invalid product")
                                                    return
                                                }

                                                let productId = id
                                                let price = product.price ?? "0"
                                                let filteredPrice = price.filter { "0123456789.".contains($0) }
                                                let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) ?? 0
                                                let updatedLocal = max((currentQuantity) - 1, 0)
                                                    if updatedLocal == 0 {
                                                      let status =  CoreDataManager.shared.deleteCardProduct(productId: productId)
                                                        viewModel.products[index].quantity = 0
                                                        if status {
                                                            bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount - 1
                                                        }
                                                    } else {
                                                        let newQuantity = currentQuantity - 1

                                                        // Update local quantity
                                                        viewModel.products[index].quantity = newQuantity

                                                        // Add/update Core Data
                                                        CoreDataManager.shared.addOrUpdateCartItem(
                                                            productId: productId,
                                                            quantity: newQuantity,
                                                            price: filteredPrice,
                                                            attribute: nil
                                                        )

                                                        // Update cart count
                                                        bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount - 1

                                                        if currentQuantity == 0 {
                                                            print("First time adding")
                                                        }
                                                    }
                                             }
                                         
                                                offsetY = -4
                                            }
                                    }
                                    .padding(.bottom, geo.size.width * 0.012)
                                }
                                .onAppear {
                                    if SessionManager.shared.isGuest {
                                        if let id = product.id?.description {
                                             let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: id) ?? 0
                                            viewModel.products[index].quantity = currentQuantity
                                        }
                                    }
                                }
                              
                            }
                        }
                        .padding(.horizontal, geo.size.width * 0.045)
                        .padding(.top, geo.size.width * 0.05)
                    }
                }
                .refreshable {
                    Task {
                        await viewModel.fetchSimilarProductsList(id: categoriesId?.description ?? "0")
                    }
                }
            } else if !viewModel.errorMessage.isEmpty {
                Spacer()
                ErrorMessageView(message: "msgSimilarProduct")
            }

            Spacer()
        }
        .task {
          
            await viewModel.fetchSimilarProductsList(id: categoriesId?.description ?? "0")
        }
       
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top) {
            Color.white.frame(height: 0)
        }
    }
}

#Preview {
    SimilarProductsView()
}
