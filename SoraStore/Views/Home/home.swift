import SwiftUI

struct HomeView: View {
    @StateObject private var homeViewModel = HomeViewModel()
    @Binding var selectedTab: Int
    @EnvironmentObject var router: AppRouter
    @StateObject var localizationManager = LocalizationManager.shared

    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width

    var body: some View {
       // NavigationView {
            ScrollView {
               // LazyVStack(spacing: 0) {
                    // App Bar
                    CustomAppBar(
                        logoImage: "AppLogo",
                        notificationAction: { print("Notification clicked") },
                        searchAction: { router.navigate(to: .searchScreen) }
                    )
                    .padding(.horizontal, screenWidth * 0.045)
                    .padding(.vertical, screenHeight * 0.008)
                    
                    // Header Banner
                    BannerView(
                        viewModel: homeViewModel,
                        bannerType: "Header",
                        screenHeight: screenHeight,
                        screenWidth: screenWidth
                    )
                    
                    // Categories
                    CategoriesSection(
                        selectedTab: $selectedTab,
                        homeViewModel: homeViewModel
                    )

                    // Home Category Products Section
                   // Group {
                        if homeViewModel.isLoadingHomeCategoryProductsData {
                            // Show shimmer placeholders
                            ForEach(0..<3, id: \.self) { _ in
                                ProductSectionShimmerView(
                                    screenWidth: screenWidth,
                                    screenHeight: screenHeight
                                )
                            }
                        } else if !homeViewModel.errorMessages.isEmpty {
                            // Show error banners or fallback UI
                            fallbackSection()
                        } else {
                            // Show actual sections
                            //LazyVStack {
                                // Ensure that homeCategoryProducts is not nil and contains elements
                                if let homeCategoryProducts = homeViewModel.homeCategoryProducts {
                                    ForEach(Array(homeCategoryProducts.enumerated()), id: \.element.id) { index, homeCategory in
                                        ProductSection(
                                            title: homeCategory.type ?? "", // Provide default value for optional
                                            id: homeCategory.id,
                                            products: homeCategory.products
                                        )
                                        // Add middle banner after the second section
                                        if index == 1 {
                                            middleBanner()
                                        }
                                    }
                                } else {
                                    Text("No categories available")
                                        .foregroundColor(.gray)
                                        .padding()
                                }
                            //}
                        }
                  //  }
                    //.background(Color.white)
//
//                    Spacer()
//                }
                //.background(Color.white)
            }
      
           
            .onDisappear {
                homeViewModel.cancelAllTasks()
            }
           // .navigationBarHidden(true)
       // }
        .toolbar(.hidden, for: .navigationBar)
        .refreshable {
            Task {
                await homeViewModel.fetchAllData(forceRefresh: true)
            }
        }
        .task {
            Task {
                await homeViewModel.fetchAllData()
            }
        }
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(Color.white)
        }
    }

    // MARK: - Reusable Banner + Brand Section
    @ViewBuilder
    func fallbackSection() -> some View {
        LazyVStack(spacing: 16) {
            BannerView(
                viewModel: homeViewModel,
                bannerType: "Middle",
                screenHeight: screenHeight,
                screenWidth: screenWidth
            )
            .padding(.top, screenHeight * 0.02)

            BrandSection(
                headingText: TextUtils.HomeViewText.brands,
                brands: homeViewModel.brands
            )
        }
    }

    @ViewBuilder
    func middleBanner() -> some View {
        BannerView(
            viewModel: homeViewModel,
            bannerType: "Middle",
            screenHeight: screenHeight,
            screenWidth: screenWidth
        )
        .padding(.top, screenHeight * 0.02)
    }
}

struct ProductSection: View {
    var title: String?
    var id: Int?
    var products: [ProductModel]?
    @EnvironmentObject var router: AppRouter
    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width
    
    var body: some View {
        LazyVStack {
            HeadingWithSeeAll(
                headingText: title ?? "",
                seeAllAction: {
                    router.navigate(to: .homeCateListView(id: id, name: title))
                }
            )
            .padding(.top, screenHeight * 0.015)
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: screenWidth * 0.025) {
                    ForEach(products ?? []) { product in
                        Button {
                            router.navigate(to: .productDetailView(productId: product.id))
                        } label: {
                            ProductCard1(
                                product: product,
                                onHeartTap: { print("Added to favorites") },
                                onCartTap: { print("Added to cart") }
                            )
                        }
                    }
                }
                .padding(.horizontal, screenWidth * 0.04)
            }
        }
    }
}

struct BannerView: View {
    @ObservedObject var viewModel: HomeViewModel
    let bannerType: String
    let screenHeight: CGFloat
    let screenWidth: CGFloat
    @State private var currentPage = 0
    
    private var bannersToShow: [Banner1] {
        if bannerType == "Header" {
            return viewModel.headerBanners ?? []
        } else if bannerType == "Middle" {
            return viewModel.middleBanners ?? []
        }
        return []
    }

    fileprivate func  bannersLoaderView() -> some View {
        return TabView(selection: $currentPage) {
            ForEach(0..<1) { _ in
                BannerShimmerView(height: screenHeight, width: screenWidth)
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .frame(height: screenHeight * 0.25)
        .clipped()
        .padding(.bottom, screenHeight * 0.0254)
    }
    
    var body: some View {
        LazyVStack {
            if viewModel.isLoading {
                bannersLoaderView()
                
            } else if  !viewModel.errorMessages.isEmpty {
                Text(viewModel.errorMessages)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(height: screenHeight * 0.25)
            } else if !bannersToShow.isEmpty {
                TabView(selection: $currentPage) {
                    ForEach(bannersToShow, id: \.id) { bannerData in
                        
                        let banner = bannerData
                        
                        ZStack(alignment: .leading) {
                            ImageView(urlString: banner.image ?? "")
                                .frame(maxWidth: screenWidth * 0.995, maxHeight: .infinity)
                                .cornerRadius(10)
                                .clipShape(Rectangle())
                            
                            VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                                MyMontserratText(text: banner.title ?? "", fontSize: screenWidth * 0.05, fontWeight: .bold)
                                MyMontserratText(text: banner.subtitle ?? "", fontSize: screenWidth * 0.035, fontWeight: .medium)

                                Button(action: {
                                    print("Banner tapped! Navigating to subcategory: \(banner.subcategoriesId ?? 0)")
                                    // Add your navigation logic here
                                }) {
                                    MyMontserratText(text: "Shop Now", fontSize: screenWidth * 0.03, color: .white, fontWeight: .bold)
                                        .padding(.horizontal, 15)
                                        .padding(.vertical, 8)
                                        .background(AppColors.primary)
                                        .cornerRadius(35)
                                }
                            }
                            .frame(width: screenWidth * 0.5)
                            .padding(.horizontal, screenWidth * 0.05)
                        }
                        //.tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: screenHeight * 0.25)
                .clipped()

                HStack(spacing: 5) {
                    ForEach(0..<bannersToShow.count, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ? Color.black : Color.gray)
                            .frame(width: index == currentPage ? 30 : 10, height: 5)
                            .animation(.easeInOut, value: currentPage)
                    }
                }
                .padding(.bottom, 10)
            } else {
                bannersLoaderView()
//                Text("No \(bannerType.lowercased()) banners available.")
//                    .foregroundColor(.gray)
//                    .padding()
//                    .frame(height: screenHeight * 0.25)
            }
        }
    }
}

struct HeadingWithSeeAll: View {
    let headingText: String
    let seeAllAction: () -> Void
    
    var body: some View {
        HStack {
            MyMontserratText(
                text: headingText,
                fontSize: UIScreen.main.bounds.width * 0.048,
                fontWeight: .black
            )
            
            Spacer()
            
            Button(action: seeAllAction) {
                MyMontserratText(
                    text: TextUtils.HomeViewText.seeAll,
                    fontSize: UIScreen.main.bounds.width * 0.027,
                    color: .gray,
                    fontWeight: .bold
                )
            }
        }
        .padding(.horizontal, UIScreen.main.bounds.width * 0.045)
    }
}

struct CategoriesSection: View {
    @Binding var selectedTab: Int
    @ObservedObject var homeViewModel: HomeViewModel
    @EnvironmentObject var router: AppRouter

    var body: some View {
        if homeViewModel.isLoadingCategoryData {
            HeadingWithSeeAll(
                headingText: TextUtils.HomeViewText.categories,
                seeAllAction: {
                    selectedTab = 1
                }
            )
            AnyView(
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: UIScreen.main.bounds.width * 0.025) {
                        ForEach(0..<5) { _ in
                            HomeCategoryCardShimmerView()
                        }
                    }
                    .padding(.horizontal, 15)
                }
            )
        } else if !homeViewModel.errorMessages.isEmpty {
            // Handle error state for categories
        }  else {
            HeadingWithSeeAll(
                headingText: TextUtils.HomeViewText.categories,
                seeAllAction: {
                    selectedTab = 1
                }
            )
           // AnyView(
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: UIScreen.main.bounds.width * 0.025) {
                        ForEach(homeViewModel.categories ?? []) { category in
                            HomeCategoryCardView(category: category) {
                                router.navigate(to: .categoryDetailview(category: category))
                            }
                        }
                    }
                    .padding(.top ,8)
                    .padding(.horizontal, UIScreen.main.bounds.width * 0.04)
                }
           // )
        }
    }
}

struct BrandSection: View {
    let headingText: String
    let brands: [Brand1]?

    var body: some View {
        VStack {
            HeadingWithSeeAll(
                headingText: headingText,
                seeAllAction: {
                    print("See All tapped!")
                }
            )
            .padding(.top, UIScreen.main.bounds.height * 0.015)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: UIScreen.main.bounds.width * 0.025) {
                    ForEach(brands ?? []) { brand in
                        BrandItem(brand: brand) {
                            print("\(brand.name ?? "") tapped!")
                        }
                    }
                }
                .padding(.horizontal, UIScreen.main.bounds.width * 0.04)
            }
        }
    }
}

struct BrandItem: View {
    let brand: Brand1
    let action: () -> Void

    var body: some View {
        VStack {
            Button(action: {
                action()
            }) {
                AsyncImage(url: URL(string: brand.logo ?? "")) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else if phase.error != nil {
                        Color.gray
                            .overlay(Text("Error").foregroundColor(.white))
                    } else {
                        ProgressView()
                    }
                }
                .frame(width: UIScreen.main.bounds.width * 0.18, height: UIScreen.main.bounds.height * 0.08)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 2))
                .shadow(radius: 7)
            }

            MyMontserratText(
                text: brand.name ?? "",
                fontSize: UIScreen.main.bounds.width * 0.03,
                fontWeight: .bold
            )
            .frame(width: UIScreen.main.bounds.width * 0.2)
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 9, x: 1, y: 5)
        .frame(width: UIScreen.main.bounds.width * 0.26, height: UIScreen.main.bounds.height * 0.14)
        .overlay(
            RoundedRectangle(cornerRadius: 17)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1.8)
        )
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(selectedTab: .constant(0))
            .environmentObject(AppRouter()) // Provide a mock router for previews
    }
}
