//
//  HomeCateListView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//
import SwiftUI


struct SimilarProductsView: View {
    @StateObject private var viewModel = SimilarProductViewModel()
    @EnvironmentObject var router: AppRouter
    @State var categoriesId: Int?
    @State var categoriesName: String?

    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0

    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height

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
                    Image("cart")
                        .resizable()
                        .scaledToFill()
                        .clipped()
                        .padding(screenWidth * 0.02)
                        .foregroundStyle(AppColors.primary)
                        .background(AppColors.primary.opacity(0.05))
                        .frame(width: screenWidth * 0.11, height: screenWidth * 0.11)
                        .clipShape(Circle())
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
                                    ProductCard1(product: product, onHeartTap: {}, onCartTap: {})
                                        .padding(.bottom, geo.size.width * 0.012)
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
            } else if viewModel.products.isEmpty && !viewModel.isLoading {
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
    SeeAllView(categoriesId: 16, categoriesName: "See All")
}
