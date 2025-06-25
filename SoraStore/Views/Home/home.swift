import SwiftUI

// Assuming all other necessary views and models are defined.

struct HomeView: View {
    @StateObject private var homeViewModel = HomeViewModel()
    @Binding var selectedTab: Int
    @EnvironmentObject var router: AppRouter
    @StateObject var localizationManager = LocalizationManager.shared

    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 0) {
                    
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
                    Group {
                        if homeViewModel.isLoadingHomeCategoryProductsData {
                            // Show shimmer placeholders
                            ForEach(0..<3, id: \.self) { _ in
                                ProductSectionShimmerView(
                                    screenWidth: screenWidth,
                                    screenHeight: screenHeight
                                )
                            }
                        } else if let error = homeViewModel.homeCategoryProductsErrorMessage, !error.isEmpty {
                            // Show error banners or fallback UI
                            fallbackSection()
                        } else if homeViewModel.homeCategoryProducts.isEmpty {
                            // No data, fallback
                            fallbackSection()
                        } else {
                            // Show actual sections
                            LazyVStack {
                                ForEach(homeViewModel.homeCategoryProducts.indices, id: \.self) { index in
                                    let homeCategory = homeViewModel.homeCategoryProducts[index]
                                    ProductSection(
                                        title: homeCategory.type,
                                        id: homeCategory.id,
                                        products: homeCategory.products
                                    )
                                    // Add middle banner after second section
                                    if index == 1 {
                                        middleBanner()
                                    }
                                }
                            }
                        }
                    }
                    .background(Color.white)

                    Spacer()
                }
                .background(Color.white)
            }
            .onAppear {
               // if $homeViewModel.shouldFetchData {
                    Task {
                        await homeViewModel.fetchAllData()
                    }
              //  }
            }
            .onDisappear {
                homeViewModel.cancelAllTasks()
            }
            .navigationBarHidden(true)
        }
        .toolbar(.hidden, for: .navigationBar)
        .refreshable {
            Task {
                await homeViewModel.fetchAllData(forceRefresh: true)
            }
        }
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
    var title: String
    var id:Int
    
    var products: [ProductModel]
    @EnvironmentObject var router: AppRouter
    var body: some View {
        LazyVStack {
            HeadingWithSeeAll(
                headingText: title,
                seeAllAction: {
                   // router.navigate(to: .categoryDetailview(category: nil))
                    router.navigate(to: .homeCateListView(id: id, name: title))
                }
            ).padding(.top,h*0.015)
                
            ScrollView(.horizontal, showsIndicators: false) {
                
                LazyHStack(spacing: w*0.025) {
                    ForEach(products) { product in
                        
                        Button{
                            router.navigate(to: .productDetailView(productId: product.id))
                        }label:{
                            ProductCard1(
                                product: product,
                                onHeartTap: { print("Added to favorites") },
                                onCartTap: { print("Added to cart") }
                            )
                        }
                    }
                }
                .padding(.horizontal, w * 0.04)
            }
        }
    }
}

struct BannerView: View {
    // 1. Accept the HomeViewModel as an ObservedObject
    @ObservedObject var viewModel: HomeViewModel
    // 2. Accept a bannerType string to filter internally
    let bannerType: String

    let screenHeight: CGFloat // Passed from HomeView
    let screenWidth: CGFloat // Passed from HomeView
    @State private var currentPage = 0

    // Computed property to get the correct banners based on bannerType
    private var bannersToShow: [Banner1] {
        if bannerType == "Header" {
            return viewModel.headerBanners
        } else if bannerType == "Middle" {
            return viewModel.middleBanners
        }
        return [] // Should not happen if bannerType is always "Header" or "Middle"
    }

    var body: some View {
        LazyVStack {
            if viewModel.isLoading {
                TabView(selection: $currentPage) {
                                   ForEach(0..<1) { _ in // Show one shimmer card, or more if desired
                                       BannerShimmerView(height: screenHeight, width: screenWidth)
                                   }
                               }
                               .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never)) // Hide indicators for shimmer
                               .frame(height: screenHeight * 0.25)
                               .clipped().padding(.bottom,h*0.0254)
                
            
            } else if let errorMessage = viewModel.errorMessage {
                // Display error message
                Text(errorMessage)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
                    .frame(height: screenHeight * 0.25)
            } else if !bannersToShow.isEmpty {
                // Display banners if available
                TabView(selection: $currentPage) {
                    ForEach(bannersToShow.indices, id: \.self) { index in
                        let banner = bannersToShow[index]
                        ZStack(alignment: .leading) {
                            
                            
                            ImageView(
                                urlString: banner.image
                            )    .frame(maxWidth: screenWidth*0.995, maxHeight: .infinity)
                                .cornerRadius(10)
                                .clipShape(Rectangle())
                            
                            VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                                MyMontserratText(text: banner.title, fontSize: screenWidth * 0.05, fontWeight: .bold)
                                MyMontserratText(text: banner.subtitle, fontSize: screenWidth * 0.035, fontWeight: .medium)

                                Button(action: {
                                    print("Banner tapped! Navigating to subcategory: \(banner.subcategoriesId)")
                                    // Add your navigation logic here based on banner.type or subcategoriesId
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
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: screenHeight * 0.25)
                .clipped() // Ensures content doesn't spill outside the frame

                // Bottom Indicator (only show if banners are present)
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
                // Empty state: No banners and no error
                Text("No \(bannerType.lowercased()) banners available.")
                    .foregroundColor(.gray)
                    .padding()
                    .frame(height: screenHeight * 0.25)
            }
        }
    }
}


struct HeadingWithSeeAll: View {
    let headingText: String
    let seeAllAction: () -> Void
    
    var body: some View {
        HStack {
            // Heading Text ("New Arrival")
            MyMontserratText(
                text: headingText,
                fontSize: UIScreen.main.bounds.width * 0.048, // Directly using the value
                fontWeight: .black
            )
            
            Spacer()
            
            // See All Button with Action
            Button(action: seeAllAction) {
                MyMontserratText(
                    text: TextUtils.HomeViewText.seeAll,
                    fontSize: UIScreen.main.bounds.width * 0.027, // Directly using the value
                    color: .gray,
                    fontWeight: .bold
                )
            }
        }
        .padding(.horizontal, UIScreen.main.bounds.width * 0.045) // Horizontal padding based on screen width
    }
}
// Inside your CategoriesSection

struct CategoriesSection: View {
    @Binding var selectedTab: Int
    @ObservedObject var homeViewModel: HomeViewModel // Accept the ViewModel directly

    @EnvironmentObject var router: AppRouter

    var body: some View {
        

        // Use if/else if/else with AnyView to manage the states
        if homeViewModel.isLoadingCategoryData {
            HeadingWithSeeAll(
                headingText: TextUtils.HomeViewText.categories,
                seeAllAction: {
                    selectedTab = 1
                }
            )
            AnyView(
                           ScrollView(.horizontal, showsIndicators: false) {
                               HStack(spacing: UIScreen.main.bounds.width * 0.025) { // Match spacing from loaded state
                                   // Display multiple shimmer cards during loading
                                   ForEach(0..<5) { _ in // Display 5 shimmer cards as placeholders
                                       HomeCategoryCardShimmerView()
                                   }
                               }
                               .padding(.horizontal, 15) // Match padding from loaded state
                           }
                       )
            
        } else if !homeViewModel.categoryErrorMessage.isEmpty {
            

        } else if  homeViewModel.categories.isEmpty {

        } else {
            
            HeadingWithSeeAll(
                headingText: TextUtils.HomeViewText.categories,
                seeAllAction: {
                    selectedTab = 1
                }
            )
            // This is the implicit else for the loaded state
            AnyView( // Wrap in AnyView for consistent type
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: w*0.025) {
                        ForEach(homeViewModel.categories) { category in
                            HomeCategoryCardView(category: category) {
                                router.navigate(to: .categoryDetailview(category: nil))
                            }
                        }
                    }
                    .padding(.horizontal, w*0.04)
                }
            )
        }
    }
}//    @Binding var selectedTab: Int // Bind the selectedTab from BottomNavBar



struct BrandSection: View {
    let headingText: String
    let brands: [Brand1]  // Use Brand1 from your API model

    var body: some View {
        VStack {
            HeadingWithSeeAll(
                headingText: headingText,
                seeAllAction: {
                    print("See All tapped!")
                }
            ).padding(.top,h*0.015)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: w*0.025) {
                    ForEach(brands) { brand in
                        BrandItem(brand: brand) {
                            print("\(brand.name) tapped!")  // brand.brand -> brand.name
                        }
                    }
                }
                .padding(.horizontal, w * 0.04)
            }
        }
    }
}

struct BrandItem: View {
    let brand: Brand1
    let action: () -> Void

    var body: some View {
        VStack() {
            Button(action: {
                action()
            }) {
                AsyncImage(url: URL(string: brand.logo)) { phase in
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
                .frame(width: w * 0.18, height: h * 0.08)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 2))
                .shadow(radius: 7)
            }

            MyMontserratText(
                text: brand.name,
                fontSize: w * 0.03,
                fontWeight: .bold
            )  .frame(width: w * 0.2)
        }
       
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 9, x: 1, y: 5) .frame(width: w * 0.26, height: h * 0.14)
        .overlay(
            RoundedRectangle(cornerRadius: 17)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1.8)
        )
    }
}




struct Banner {
    let title: String
    let subtitle: String
    let buttonText: String
    let imageName: String
    let buttonActionURL: String
}



struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(selectedTab: .constant(0))
            .environmentObject(AppRouter()) // Provide a mock router for previews
    }
}

