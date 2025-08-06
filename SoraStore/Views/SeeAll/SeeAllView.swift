//
//  HomeCateListView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//
import SwiftUI

import SwiftUI

struct SeeAllView: View {
    @StateObject private var viewModel = SeeAllViewModel()
    @StateObject private var favoriteModel = ProductDetailViewModel()
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    @State private var searchText: String = ""
    @EnvironmentObject var router: AppRouter
    @State var categoriesId: Int?
    @State var categoriesName: String?
    @State private var selectedTab: String = "All"
    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0

    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height
    @State private var offsetY: CGFloat = -8
    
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

            // Category Tabs
            if viewModel.isCateLoading {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: screenWidth * 0.03) {
                        ForEach(0..<6) { _ in
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 100, height: 30)
                                .shimmer()
                        }
                    }
                    .padding(.horizontal, screenWidth * 0.02)
                }
                .padding(.bottom)
            } else if let categoryList = viewModel.categoryList, !categoryList.isEmpty {
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: screenWidth * 0.03) {
                            ForEach(categoryList) { category in
                                Button(action: {
                                    if categoriesId == category.id ?? 0 {
                                        
                                    } else {
                                        Task {
                                            selectedTab = category.type ?? ""
                                            categoriesName = selectedTab
                                            categoriesId = category.id ?? 0

                                            // 👇 Scroll to the selected category type
                                            withAnimation {
                                                proxy.scrollTo(category.type ?? "", anchor: .center)
                                            }

                                            viewModel.resetProducts()
                                            await viewModel.fetchProductList(categoryId: String(category.id ?? 0))
                                        }
                                    }
                                    
                                }) {
                                    MyMontserratText(
                                        text: category.type ?? "",
                                        fontSize: screenWidth * 0.028,
                                        color: selectedTab == (category.type ?? "") ? .white : .black,
                                        fontWeight: selectedTab == (category.type ?? "") ? .bold : .medium
                                    )
                                    .padding(.vertical, screenHeight * 0.015)
                                    .padding(.horizontal, screenWidth * 0.04)
                                    .background(
                                        selectedTab == (category.type ?? "") ? AppColors.primary : AppColors.lightYelloColour
                                    )
                                    .cornerRadius(screenHeight * 0.020)
                                }
                                .id(category.type ?? "") // 👈 Use type as ID for scrollTo
                            }
                        }
                        .padding(.horizontal, screenHeight * 0.02)
                        .padding(.vertical, screenHeight * 0.02)
                    }
                    .onAppear {
                        // 👇 Scroll to pre-selected tab on appear
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            withAnimation {
                                proxy.scrollTo(selectedTab, anchor: .center)
                            }
                        }
                    }
                }


            } else {
                ErrorMessageView(message: viewModel.errorCateMessage ?? "")
            }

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
                                     let currentQuantity =  viewModel.products[index].quantity
                                     let updatedQuantity = (currentQuantity ?? 0) + 1
                                     offsetY = -80
                                     Task {
                                         await favoriteModel.addToCartNew(
                                             product_id: product.id?.description ?? "0",
                                             quantity: "\(updatedQuantity)"
                                         )

                                         if favoriteModel.addCardResponse?.status ?? false {
                                             viewModel.products[index].quantity = updatedQuantity
                                             bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount +  1
                                             withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                                                 offsetY = -4
                                             }
                                         }
                                     }
                                 } onRemovePrudctQuantity: {
                                     
                                         let updatedQuantity = max((product.quantity ?? 0) - 1, 0)
                                        offsetY = -80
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
                                             withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                                                 offsetY = -4
                                             }
                                         }
                                 }
                                 .padding(.bottom, geo.size.width * 0.012)
                                }
                                .onAppear {
                                    if index == viewModel.products.count - 1,
                                       viewModel.canLoadMorePages {
                                        Task {
                                            await viewModel.fetchProductList(categoryId: String(categoriesId ?? 0))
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
                        viewModel.resetProducts()
                        await viewModel.fetchProductList(categoryId: String(categoriesId ?? 0))
                    }
                }
            } else if viewModel.products.isEmpty && !viewModel.isLoading {
                Spacer()
                ErrorMessageView(message: "Product not available for this category.")
            }

            Spacer()
        }
        .task {
            await viewModel.fetchCategorys()
            selectedTab = categoriesName ?? ""
            await viewModel.fetchProductList(categoryId: String(categoriesId ?? 0))
        }
       
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top) {
            Color.white.frame(height: 0)
        }
    }
}

#Preview {
    SeeAllView(categoriesId: 16, categoriesName: "See All")
}
