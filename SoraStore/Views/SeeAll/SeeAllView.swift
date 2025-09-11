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
    @StateObject private var store = ProductStore.shared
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
    
    @State private var selectedSortOption: String? = nil
    @State private var showSortModal: Bool = false
    
    @State private var showFilterbyModal: Bool = false
    @State private var offersEnabled: Bool?
    @State private var outOfStockHideEnabled: Bool?
    @State private var minPrice: Double = 0
    @State private var maxPrice: Double = 1200
    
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
                
                VStack(spacing: 0) {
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
                    
                    HStack {
                        MyMontserratText(text:localizationManager.currentLanguage == "ar" ? "\(viewModel.meta?.totalProducts ?? 0) نتيجة" : "\(viewModel.meta?.totalProducts ?? 0) Results",fontSize: w * 0.028, color: AppColors.threeText, fontWeight: .bold)
                        
                        
                        Spacer()
                         
                        HStack(spacing: 4) {
                            Image("imgSortBy")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .foregroundStyle(AppColors.threeText)
                                .frame(width: w * 0.064, height: w * 0.064)
                            
                            MyMontserratText(
                                text: "Sort by",
                                fontSize: w * 0.028,
                                color: AppColors.threeText,
                                fontWeight: .bold
                            )
                        }
                        .onTapGesture {
                            showSortModal.toggle()
                        }
                        .fullScreenCover(isPresented: $showSortModal) {
                            SortOptionsView(selectedSortOption: $selectedSortOption, completionHandle: { value in
                                viewModel.selectedSortOption = value
                                viewModel.resetProducts()
                                Task {
                                    await viewModel.fetchProductList(categoryId: categoriesId?.description ?? "")
                                }
                            })
                            .onTapGesture {
                                showSortModal.toggle()
                            }
                                .presentationBackground(AppColors.presentViewColor.opacity(0.2))
                                .transition(.opacity.animation(.easeOut(duration: 0.2)))
                                
                            
                        }

                        HStack(spacing: 4) {
                            Image("imgFilterBy")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .foregroundStyle(AppColors.threeText)
                                .frame(width: w * 0.045, height: w * 0.045)
                            
                            MyMontserratText(
                                text: "Filterby",
                                fontSize: w * 0.028,
                                color: AppColors.threeText,
                                fontWeight: .bold
                            )
                        }
                        .onTapGesture {
                            showFilterbyModal.toggle()
                        }
                        .fullScreenCover(isPresented: $showFilterbyModal) {
                            FilterOptionsView(offersEnabled: $offersEnabled, outOfStockHideEnabled: $outOfStockHideEnabled,minPrice: $minPrice,maxPrice: $maxPrice,completionHandle: { offersEnabled, outofStock, minPrice, maxPrice in
                                viewModel.offersEnabled = offersEnabled
                                viewModel.outOfStockHideEnabled = outofStock
                                viewModel.minPrice = minPrice
                                viewModel.maxPrice = maxPrice
                                viewModel.resetProducts()
                                
                                Task {
                                    await viewModel.fetchProductList(categoryId: categoriesId?.description ?? "")
                                }
                                
                            })
                            .onTapGesture {
                                showFilterbyModal.toggle()
                            }
                                .presentationBackground(AppColors.presentViewColor.opacity(0.2))
                                .transition(.opacity.animation(.easeOut(duration: 0.2)))
                        }
                    }
                    .padding(.horizontal, w * 0.055)
                }
            

            } else {
                ErrorMessageView(message: viewModel.errorCateMessage ?? "")
            }

//            // Products
//            if viewModel.isLoading && viewModel.products.isEmpty {
//                ScrollView {
//                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: screenWidth * 0.043) {
//                        ForEach(0..<8) { _ in
//                            ProductCardShimmer()
//                        }
//                    }
//                    .padding(.horizontal, screenWidth * 0.04)
//                }
//            } else
            if !viewModel.products.isEmpty {
                GeometryReader { geo in
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: screenWidth * 0.043) {
                            ForEach(viewModel.products.indices, id: \.self) { index in
                                let product = viewModel.products[index]
                                
                                Button(action: {
                                    router.navigate(to: .productDetailView(productId: product.id))
                                }) {
                                    
                                 ProductGridCard(product: product) {
                                
                                     Task {
                                         await favoriteModel.addToFavorite(product_id: product.id?.description ?? "0")
                                         if favoriteModel.addCardResponse?.status ?? false {
                                             viewModel.products[index].isfavourite?.toggle()
                                             store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: viewModel.products[index].quantity ?? 0, favourite: viewModel.products[index].isfavourite  ?? false)
                                       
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
                                                 store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: updatedQuantity, favourite: viewModel.products[index].isfavourite  ?? false)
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
                                                 
                                                 store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: updatedQuantity, favourite: viewModel.products[index].isfavourite  ?? false)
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
                                .id(product.id)
                                .onAppear {
                                    if index == viewModel.products.count - 1,
                                       viewModel.canLoadMorePages {
                                        Task {
                                            await viewModel.fetchProductList(categoryId: String(categoriesId ?? 0))
                                        }
                                    }
                                    if SessionManager.shared.isGuest {
                                        if let id = product.id?.description {
                                             let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: id) ?? 0
                                            viewModel.products[index].quantity = currentQuantity
                                            bottomValueUpdate.cartItemCount = CoreDataManager.shared.getTotalCartQuantity()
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
            } else if viewModel.products.isEmpty && !viewModel.errorMessage.isEmpty {
                EmptyProductView(colors: AppColors.primary)
                Spacer()
            }

            Spacer()
        }
        .noInternetOverlay(onRetry: {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
               if NetworkMonitor.shared.isConnected {
                   // maybe refresh your API or UI here
                   await viewModel.fetchCategorys()
                   selectedTab = categoriesName ?? ""
                   await viewModel.fetchProductList(categoryId: String(categoriesId ?? 0))
            }
        })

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
