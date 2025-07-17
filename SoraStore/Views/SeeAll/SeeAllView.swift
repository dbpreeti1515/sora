//
//  HomeCateListView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//
import SwiftUI

struct SeeAllView: View {
    @StateObject private var viewModel = SeeAllViewModel()
    @State private var searchText: String = ""
    @EnvironmentObject var router: AppRouter
    @State var categoriesId:Int?
    @State var categoriesName:String?
    //let categories = ["All", "Toys", "Clothes", "Baby Essential","Cups & Mug"]
    @State private var selectedTab: String = "All" // Track selected tab
    @State private var scrollOffset: CGFloat = 0 // Track scroll offset
    @State private var lastScrollOffset: CGFloat = 0 // Previous scroll offset
 
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height

    
    var body: some View {
        HStack(alignment: .top) {
            // Search Bar with Header
            VStack(spacing: 0) { // Wrap the whole content in VStack
                // Categories scrollable buttons
                HStack{
                    BackButton()
                    Spacer()
                    HeaderTitleView(title: categoriesName ?? "New Arrivals")
                    Spacer()
                    Button(action: {
                        router.navigate(to: .cartView(fromWare: "showBackButton", index: 0))
                    }) {
                        Image("cart")
                            .resizable() // Make the image resizable
                            .scaledToFill() // Scale the image to fill the frame
                            .clipped() // Ensure the image is clipped to the frame
                            .padding(screenWidth * 0.02)
                            .foregroundStyle(AppColors.primary)
                            .background(AppColors.primary.opacity(0.05))
                            .frame(width: screenWidth * 0.11, height: screenWidth * 0.11)
                            .clipShape(Circle()) // Clip the image into a circle
                    }
                }
                // .padding(.top, geo.size.height * 0.03) // Optional padding for top
                .padding(.horizontal, screenHeight * 0.015) // Optional padding for top
            //Spacer()
            // Loading, Error, or Product List
                if (viewModel.isCateLoading) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: screenWidth * 0.03) {
                            ForEach(0..<6) { category in
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 100,height: 30)
                                    .shimmer()
                            }
                        }
                        .padding(.horizontal, screenWidth * 0.02)
                       
                    }
                    .padding(.bottom)
                } else if let categoryList = viewModel.categoryList, !categoryList.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: screenWidth * 0.03) {
                            ForEach(categoryList) { category in
                                Button(action: {
                                    Task {
                                        selectedTab = category.type ?? ""
                                        categoriesName = selectedTab
                                        categoriesId = category.id ?? 0
                                        
                                        viewModel.page = 1
                                        viewModel.canLoadMorePages = true
                                        viewModel.isLoading = true
                                        await viewModel.fetchProductList(categoryId: (category.id ?? 0).description)
                                    }
                                }) {
                                    MyMontserratText(text: category.type ?? "", fontSize: screenWidth * 0.028,
                                                     color: selectedTab == (category.type ?? "") ? Color.white : Color.black,fontWeight: selectedTab == (category.type ?? "") ? .bold : .medium)
                                    .padding(.vertical, screenHeight * 0.015)
                                    .padding(.horizontal, screenWidth * 0.04)
                                    .background(selectedTab == (category.type ?? "") ? AppColors.primary : AppColors.lightYelloColour)
                                    .cornerRadius(screenHeight * 0.020)
                                }
                            }
                        }
                        .padding(.horizontal, screenHeight * 0.02)
                        .padding(.vertical, screenHeight * 0.02)
                    }
                } else if let categoryList = viewModel.categoryList, categoryList.isEmpty {
                    ErrorMessageView(message: viewModel.errorCateMessage ?? "")
                }
                
                  if viewModel.isLoading {
                ScrollView {
                    VStack(spacing: 10) {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                            ForEach(0..<8, id: \.self) { _ in
                                ProductCardShimmer()
                                   
                            }
                        }
                    }
                    .padding(.horizontal, w * 0.04)
                }
               // .padding(.horizontal, 12)
              
            } else  if let products = viewModel.products, !products.isEmpty  {
                GeometryReader { geo in // Use GeometryReader to get the geometry
                            ScrollView {
                                VStack {
                                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                                        ForEach(products.indices, id: \.self) { index in
                                            let product = products[index]
                                            Button{
                                                router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
                                            } label: {
                                                ProductCard1(
                                                    product: product,
                                                    onHeartTap: {
                                                        print("Added to cart")
                                                    },
                                                    onCartTap: {
                                                        print("Added to cart")
                                                    }
                                                )
                                                .padding(.bottom, geo.size.width * 0.012)
                                            }
                                            .onAppear {
                                                // Check if this is the last product, and if we can and should load more
                                                if product.id == products.last?.id && viewModel.canLoadMorePages && !viewModel.isLoading {
                                                    Task {
                                                        await viewModel.fetchProductList(categoryId: (categoriesId ?? 0).description)
                                                    }
                                                }

                                            }
                                           
                                        }
                                    }
                                }
                                .padding(.horizontal, geo.size.width * 0.045)
                                .padding(.top, geo.size.width * 0.05)
                                .background(
                                    GeometryReader { proxy -> Color in
                                        let offset = -proxy.frame(in: .named("scroll")).origin.y
                                        DispatchQueue.main.async {
                                            if abs(offset - lastScrollOffset) > 10 {
                                                withAnimation(.easeInOut(duration: 0.25)) {
                                                    scrollOffset = offset
                                                }
                                                lastScrollOffset = offset
                                            }
                                        }
                                        return Color.clear
                                    }
                                )
                            }
                            .refreshable {
                                Task {
                                    viewModel.page = 1
                                    viewModel.canLoadMorePages = true
                                    viewModel.isLoading = true
                                    await viewModel.fetchProductList(categoryId: (categoriesId ?? 0).description)
                                }
                            }
                            .coordinateSpace(name: "scroll")

                    }
                } else if let products = viewModel.products, products.isEmpty {
                    Spacer()
                    ErrorMessageView(message: "Product not available for this category.")
                       
                }
                
                Spacer()
            }
        }
        .task {
           // Task {
                await viewModel.fetchCategorys()
                selectedTab = categoriesName ?? ""
                await viewModel.fetchProductList(categoryId: (categoriesId ?? 0).description)
          //  }
        }
    
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.white
                .frame(height: 0)
                .background(Color.white)
                .padding(.horizontal, 8)
        }
    }
}


#Preview {
    SeeAllView(categoriesId: 16, categoriesName: "See All")
}
