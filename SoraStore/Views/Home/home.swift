import SwiftUI
import SDWebImageSwiftUI
import SwiftUI // Assuming you have your necessary imports here
import Lottie // Assuming LottieView1 is a wrapper for Lottie animations
import UserNotifications // For setAppBadge

struct HomeView: View {
    @StateObject private var homeViewModel = HomeViewModel()
    @Binding var selectedTab: Int
    @EnvironmentObject var router: AppRouter
    @StateObject var localizationManager = LocalizationManager.shared
    @EnvironmentObject var pushManager: PushNotificationManager

    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width
    // @State private var loaderVisible = false // Can be removed if not used
    // @State private var showLoaderOverlay = true // Can be removed if not used

    @State private var hasLoaded = false
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire overlay

    var body: some View {

        VStack {
            CustomAppBar(
                logoImage: "AppLogo",
                notificationAction: { print("Notification clicked") },
                searchAction: { router.navigate(to: .searchScreen) }
            )
            .padding(.horizontal, screenWidth * 0.045)
            //.padding(.bottom, screenHeight * 0.0214)

            Spacer()
            ZStack(alignment: .center) {
              //  if (!homeViewModel.homeCategoryProducts.isEmpty ) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: screenWidth * 0.043) {
                            // Header Banner
                            BannerView(
                                viewModel: homeViewModel,
                                bannerType: "Header",
                                screenHeight: screenHeight,
                                screenWidth: screenWidth
                            )

                            // Categories
                            if let category = homeViewModel.categories, !category.isEmpty  {
                                CategoriesSection(
                                    selectedTab: $selectedTab,
                                    homeViewModel: homeViewModel
                                )
                            }
                          
                            //.padding(.bottom, -10)

                            // Home Category Products Section
//                            if homeViewModel.isLoadingHomeCategoryProductsData {
//                                // Show shimmer placeholders
//                                ForEach(0..<3, id: \.self) { _ in
//                                    ProductSectionShimmerView(
//                                        screenWidth: screenWidth,
//                                        screenHeight: screenHeight
//                                    )
//                                }
//                            } else
                            if !homeViewModel.errorMessages.isEmpty {
                                // Show error banners or fallback UI
                                fallbackSection()
                            } else if !homeViewModel.homeCategoryProducts.isEmpty {
                                
                                // Show actual sections
                                ForEach(Array(homeViewModel.homeCategoryProducts.enumerated()), id: \.element.id) { index, homeCategory in
                                    if let products = homeCategory.products, !products.isEmpty {
                                        ProductSection(
                                            title: homeCategory.type ?? "",
                                            id: homeCategory.id,
                                            products: products
                                        )
                                        .onAppear {
                                            let isLastItem = index == homeViewModel.homeCategoryProducts.count - 1
                                            print("Index: \(index), Last: \(isLastItem), CanLoadMore: \(homeViewModel.canLoadMorePages), IsLoadingMore: \(homeViewModel.isLoadingMore)")
                                            var canLoadMorePages: Bool {
                                                homeViewModel.currentPage < homeViewModel.totalPages
                                            }

                                            if isLastItem && homeViewModel.canLoadMorePages && !homeViewModel.isLoadingMore && canLoadMorePages {
                                                homeViewModel.isLoadingMore = true
                                                Task {
                                                    await homeViewModel.getHomeCategoryProducts(page: homeViewModel.currentPage + 1)
                                                    homeViewModel.isLoadingMore = false
                                                }
                                            }
                                        }
                                    }
                                    // Add middle banner after the second section
                                    if index == 2 {
                                        middleBanner()
                                    }
                                }

                                // ⏳ Show loading indicator for fetching more if it's loading additional data
                                if homeViewModel.isLoadingMore {
                                    ProgressView("Loading more...")
                                        .padding(.top, 10)
                                }
                            }
                        }
                        .padding(.bottom , screenWidth * 0.05)
                    }
//                    .opacity(!newLoader ? 1 : 0)
//                    .transition(.opacity)
             //   }
                

               
                
                
                // --- Loader Overlay ---
                if newLoader {
                    Color.white
//                        .ignoresSafeArea()
                        .opacity(overlayOpacity) // Apply opacity to the entire overlay
                        .overlay(
                            VStack {
                                LottieView1("loading_animation")
                                    .frame(width: 180, height: 180) .transition(.opacity) // This transition applies when 'newLoader' changes
                                   
                            }
                        )
                        .transition(.opacity) // This transition applies when 'newLoader' changes
                        .zIndex(1)
                }
            }
        }
        .onChange(of: localizationManager.currentLanguage) {oldValue, newLang in
            print("🔄 Language changed to \(newLang)")
            Task {
                await homeViewModel.fetchAllData()
            }
        }
        // push Notification Handle
        .onChange(of: pushManager.payload) {oldValue, newValue in
            guard let payload = newValue else { return }

            if payload.screen == "productDetail" {
                router.navigate(to: .orderDetailView(orderId: payload.orderId))
            } else if payload.screen == "notificationList" {
                router.navigate(to: .notificationView)
            }
            setAppBadge(count: 0)
            // Reset to prevent repeated navigation
            pushManager.payload = nil
        }
        // share Product
        .onOpenURL(perform: { urls in
            handleDeepLink(url: urls)
        }).refreshable {
            // 1. Ensure full opacity and loader is present at the start of refresh
            overlayOpacity = 1.0
            newLoader = true

            Task {
                await homeViewModel.fetchAllData(forceRefresh: true)

                // 2. Introduce a slightly longer, more noticeable "hold" delay
                // This gives the user time to register the completed refresh.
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
//        .refreshable {
//            // When refreshed, show the loader again
//            overlayOpacity = 1.0 // Ensure full opacity at the start
//            newLoader = true
//
//            Task {
//                await homeViewModel.fetchAllData(forceRefresh: true)
//                // After data is fetched, fade out the entire overlay
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { // Added a 0.5-second initial delay
//                    withAnimation(.easeInOut(duration: 0.9)) {
//                        overlayOpacity = 0.0
//                    }
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
//                        newLoader = false
//                    }
//                }            }
//        }
        .task {

            guard !hasLoaded else { return }
            homeViewModel.homeCategoryProducts = []
            hasLoaded = true
            newLoader = true     // Show loader initially

            overlayOpacity = 1.0 // Ensure full opacity at the start

            await homeViewModel.fetchAllData()

            // After data is fetched, initiate the fade-out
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
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(Color.white)
        }
    }

    func setAppBadge(count: Int) {
        if #available(iOS 17.0, *) {
            UNUserNotificationCenter.current().setBadgeCount(count) { error in
                if let error = error {
                    print("⚠️ Failed to set badge count: \(error.localizedDescription)")
                } else {
                    print("✅ Badge count set to \(count)")
                }
            }
        } else {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
    }

    func handleDeepLink(url: URL) {
        let path = url.path
        if path.starts(with: "/product/") {
            let productId = path.replacingOccurrences(of: "/product/", with: "")
            print("Navigate to product with ID: \(productId)")
            router.navigate(to: .productDetailView(productId: Int(productId), attributesSeletedChoosen: nil))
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
        if !(homeViewModel.middleBanners?.isEmpty ?? false) {
            BannerView(
                viewModel: homeViewModel,
                bannerType: "Middle",
                screenHeight: screenHeight,
                screenWidth: screenWidth
            )
            .padding(.top, screenHeight * 0.02)
        }
    }
}


//    struct HomeView: View {
//        @StateObject private var homeViewModel = HomeViewModel()
//        @Binding var selectedTab: Int
//        @EnvironmentObject var router: AppRouter
//        @StateObject var localizationManager = LocalizationManager.shared
//        @EnvironmentObject var pushManager: PushNotificationManager
//
//        let screenHeight = UIScreen.main.bounds.height
//        let screenWidth = UIScreen.main.bounds.width
//        @State private var loaderVisible = false
//        @State private var showLoaderOverlay = true
//
//        @State private var hasLoaded = false
//        @State private var isVisible = false
//        @State private var newLoader = true
//        var body: some View {
//
//            VStack {
//                CustomAppBar(
//                    logoImage: "AppLogo",
//                    notificationAction: { print("Notification clicked") },
//                    searchAction: { router.navigate(to: .searchScreen) }
//                )
//                .padding(.horizontal, screenWidth * 0.045)
//                .padding(.bottom, screenHeight * 0.0214)
//
//                Spacer()
//                ZStack(alignment: .center) {
//
//                        ScrollView(showsIndicators: false) {
//                            VStack(spacing: screenWidth * 0.0989) {
//                                // Header Banner
//                                BannerView(
//                                    viewModel: homeViewModel,
//                                    bannerType: "Header",
//                                    screenHeight: screenHeight,
//                                    screenWidth: screenWidth
//                                )
//
//                                // Categories
//                                CategoriesSection(
//                                    selectedTab: $selectedTab,
//                                    homeViewModel: homeViewModel
//                                )
//                                .padding(.bottom, -10)
//
//                                // Home Category Products Section
//                                // Group {
//                                if homeViewModel.isLoadingHomeCategoryProductsData {
//                                    // Show shimmer placeholders
//                                    ForEach(0..<3, id: \.self) { _ in
//                                        ProductSectionShimmerView(
//                                            screenWidth: screenWidth,
//                                            screenHeight: screenHeight
//                                        )
//                                    }
//                                } else if !homeViewModel.errorMessages.isEmpty {
//                                    // Show error banners or fallback UI
//                                    fallbackSection()
//                                } else {
//                                    // Show actual sections
//                                   // LazyVStack(spacing: screenWidth * 0.0989) {
//                                    // Ensure that homeCategoryProducts is not nil and contains elements
//                                    // if let homeCategoryProducts = Array(homeViewModel.homeCategoryProducts.enumerated()){
//
//                                    ForEach(Array(homeViewModel.homeCategoryProducts.enumerated()), id: \.element.id) { index, homeCategory in
//                                        if let products = homeCategory.products, !products.isEmpty {
//                                            ProductSection(
//                                                title: homeCategory.type ?? "", // Provide default value for optional
//                                                id: homeCategory.id,
//                                                products: products
//                                            )
//                                            .onAppear {
//
//                                                    let isLastItem = index == homeViewModel.homeCategoryProducts.count - 1
//                                                    print("Index: \(index), Last: \(isLastItem), CanLoadMore: \(homeViewModel.canLoadMorePages), IsLoadingMore: \(homeViewModel.isLoadingMore)")
//                                                var canLoadMorePages: Bool {
//                                                    homeViewModel.currentPage < homeViewModel.totalPages
//                                                }
//
//                                                    if isLastItem && homeViewModel.canLoadMorePages && !homeViewModel.isLoadingMore && canLoadMorePages {
//                                                        homeViewModel.isLoadingMore = true
//                                                        Task {
//                                                            await homeViewModel.getHomeCategoryProducts(page: homeViewModel.currentPage + 1)
//                                                            homeViewModel.isLoadingMore = false
//                                                        }
//                                                    }
//
//                                            }
//                                        }
//                                        // Add middle banner after the second section
//                                        if index == 2 {
//                                            middleBanner()
//                                        }
//                                    }
//
//
//                                    // ⏳ Show loading indicator for fetching more if it's loading additional data
//                                    if homeViewModel.isLoadingMore {
//                                        ProgressView("Loading more...")
//                                            .padding(.top, 10)
//                                    }
//
//                                }
//                            }
//                            .padding(.bottom , screenWidth * 0.05)
//                        }
//                    if newLoader {
//                        Color.white
//                            .ignoresSafeArea()
//                            .overlay(
//                                VStack {
//                                    LottieView1("loading_animation")
//                                        .frame(width: 180, height: 180)
//                                        .scaleEffect(isVisible ? 1.0 : 0.95)
//                                        .opacity(isVisible ? 1.0 : 0.0)
//                                        .animation(.easeInOut(duration: 0.5), value: isVisible)
//                                }
//                            )
//                            .transition(.opacity)
//                            .zIndex(1)
//                    }
//
//
//                }
//
//
//
//            }
//
//            .onChange(of: localizationManager.currentLanguage) {oldValue, newLang in
//                       print("🔄 Language changed to \(newLang)")
//               Task {
//                   await homeViewModel.fetchAllData()
//               }
//            }
//
//            // push Notification Handle
//            .onChange(of: pushManager.payload) {oldValue, newValue in
//                guard let payload = newValue else { return }
//
//                if payload.screen == "productDetail" {
//                    router.navigate(to: .orderDetailView(orderId: payload.orderId))
//                } else if payload.screen == "notificationList" {
//                    router.navigate(to: .notificationView)
//                }
//                setAppBadge(count: 0)
//                // Reset to prevent repeated navigation
//                pushManager.payload = nil
//            }
//            // share Product
//            .onOpenURL(perform: { urls in
//                handleDeepLink(url: urls)
//            })
//
//            // .toolbar(.hidden, for: .navigationBar)
//            .refreshable {
//                isVisible = false
//                   newLoader = true
//                    Task {
//                        await homeViewModel.fetchAllData(forceRefresh: true)
//                    }
//
//
//                   withAnimation(.easeInOut(duration: 0.4)) {
//                       isVisible = true
//                   }
//
//                   DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
//                       newLoader = false
//                   }
//
//
//            }
//            .task {
//                guard !hasLoaded else { return }
//                hasLoaded = true
//
//                isVisible = false    // Start with hidden animation
//                newLoader = true     // Show loader
//
//                await homeViewModel.fetchAllData()
//
//                DispatchQueue.main.async {
//                    withAnimation(.easeInOut(duration: 0.5)) {
//                        isVisible = true   // Animate fade-in of loader
//                    }
//                }
//
//                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
//                    withAnimation(.easeInOut(duration: 0.5)) {
//                        isVisible = false  // Animate fade-out
//                    }
//
//                    // Remove loader AFTER fade-out completes (delay 0.5s)
//                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                        newLoader = false
//                    }
//                }
//            }
//
//
//            .navigationBarBackButtonHidden()
//            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
//                Color.clear
//                    .frame(height: 0)
//                    .background(Color.white)
//            }
//
//        }
//
//        func setAppBadge(count: Int) {
//            if #available(iOS 17.0, *) {
//                UNUserNotificationCenter.current().setBadgeCount(count) { error in
//                    if let error = error {
//                        print("⚠️ Failed to set badge count: \(error.localizedDescription)")
//                    } else {
//                        print("✅ Badge count set to \(count)")
//                    }
//                }
//            } else {
//                UIApplication.shared.applicationIconBadgeNumber = count
//            }
//        }
//
//        func handleDeepLink(url: URL) {
//            let path = url.path
//            if path.starts(with: "/product/") {
//                let productId = path.replacingOccurrences(of: "/product/", with: "")
//                print("Navigate to product with ID: \(productId)")
//                // Navigate or update view accordingly
//                router.navigate(to: .productDetailView(productId: Int(productId), attributesSeletedChoosen: nil))
//            }
//        }
//        // MARK: - Reusable Banner + Brand Section
//        @ViewBuilder
//        func fallbackSection() -> some View {
//            LazyVStack(spacing: 16) {
//                BannerView(
//                    viewModel: homeViewModel,
//                    bannerType: "Middle",
//                    screenHeight: screenHeight,
//                    screenWidth: screenWidth
//                )
//                .padding(.top, screenHeight * 0.02)
//
//                BrandSection(
//                    headingText: TextUtils.HomeViewText.brands,
//                    brands: homeViewModel.brands
//                )
//            }
//        }
//
//        @ViewBuilder
//        func middleBanner() -> some View {
//            if !(homeViewModel.middleBanners?.isEmpty ?? false) {
//                BannerView(
//                    viewModel: homeViewModel,
//                    bannerType: "Middle",
//                    screenHeight: screenHeight,
//                    screenWidth: screenWidth
//                )
//                .padding(.top, screenHeight * 0.02)
//            }
//        }
//    }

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
                headingText: title?.capitalized ?? "",
                seeAllAction: {
                    router.navigate(to: .seeAllView(id: id, name: title))
                }
            )
            
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: screenWidth * 0.025) {
                    ForEach(products ?? []) { product in
                        Button {
                            router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
                        } label: {
                            ProductCard1(
                                product: product,
                                onHeartTap: { print("Added to favorites") },
                                onCartTap: { print("Added to cart") }
                            )
                        }
                    }
                }
                .padding(.horizontal, UIScreen.main.bounds.width * 0.0534)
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
    @EnvironmentObject var router: AppRouter
    @StateObject var localizationManager = LocalizationManager.shared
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
                ErrorMessageView(message: viewModel.errorMessages)
                Text(viewModel.errorMessages)
                    .padding()
                    .frame(height: screenHeight * 0.25)
            } else if !bannersToShow.isEmpty {
                Group {
                    if  bannerType == "Header" {
                        TabView(selection: $currentPage) {
                            ForEach(0..<bannersToShow.count, id: \.self) { index in
                                
                                let banner = bannersToShow[index]
                                
                                ZStack(alignment: .leading) {
                                    WebImage(url: URL(string: localizationManager.currentLanguage == "en" ?  (banner.image?.enImage ?? "") : (banner.image?.arImage ?? "")),options: [.highPriority, .retryFailed]) { image in
                                        image
                                            .resizable()
                                            .scaledToFill()
                                        
                                    } placeholder: {
                                        
                                        ProgressView()
                                            .tint(AppColors.primary)
                                            .frame(width: 42, height: 42, alignment: .center)
                                           
                                    }
                                        .indicator(.activity)
                                    
                                        .frame(maxWidth: screenWidth , maxHeight: .infinity)
                                        .cornerRadius(10)
                                        .clipShape(Rectangle())
                                    HStack {
                                        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                                            MyMontserratText(text: banner.title ?? "", fontSize: screenWidth * 0.05, fontWeight: .bold)
                                            MyMontserratText(text: banner.subtitle ?? "", fontSize: screenWidth * 0.035, fontWeight: .medium)
                                            Button(action: {
                                               // print("Banner tapped! Navigating to subcategory: \(banner.c ?? 0)")
                                                router.navigate(to: .categoryDetailview(category: banner.category))
                                                // Add your navigation logic here
                                            }) {
                                                MyMontserratText(text: "Shop Now", fontSize: screenWidth * 0.03, color: .white, fontWeight: .bold)
                                                    .padding(.horizontal, 15)
                                                    .padding(.vertical, 8)
                                                    .background(AppColors.primary)
                                                    .cornerRadius(35)
                                            }
                                        }
                                        
                                        .padding(.horizontal, screenWidth * 0.0534)
                                        
                                        Spacer(minLength: w / 3)
                                    }
                                    
                                }
                                .tag(index)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                        .frame(height: screenHeight * 0.25)
                        .edgesIgnoringSafeArea(.top)
                        
                        
                        if bannersToShow.count > 1 {
                            HStack(spacing: 5) {
                                ForEach(0..<bannersToShow.count, id: \.self) { index in
                                    Capsule() // Use Capsule for a more elongated shape
                                        .fill(index == currentPage ? AppColors.primary : Color.gray)
                                        .frame(width: index == currentPage ? 20 : 5, height: 5) // Adjust width for the selected circle
                                        .animation(.easeInOut, value: currentPage)
                                }
                            }
                        }
                        
                    } else {
                      
                        TabView(selection: $currentPage) {
                            ForEach(0..<bannersToShow.count, id: \.self) { index in
                                
                                let banner = bannersToShow[index]
                                
                                ZStack(alignment: .leading) {
                                    
                                    WebImage(url: URL(string: localizationManager.currentLanguage == "en" ?  (banner.image?.enImage ?? "") : (banner.image?.arImage ?? "")),options: [.highPriority, .retryFailed]) { image in
                                        image
                                            .resizable()
                                            .scaledToFill()
                                        
                                    } placeholder: {
                                        ProgressView()
                                            .tint(AppColors.primary)
                                            .frame(width: 42, height: 42, alignment: .center)
                                           
                                    }
                                        .indicator(.activity)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                        .cornerRadius(10)
                                        .clipShape(Rectangle())
                                    HStack {
                                        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                                            MyMontserratText(text: banner.title ?? "", fontSize: screenWidth * 0.05, fontWeight: .bold)
                                            MyMontserratText(text: banner.subtitle ?? "", fontSize: screenWidth * 0.035, fontWeight: .medium)
                                            Button(action: {
                                               // print("Banner tapped! Navigating to subcategory: \(banner.category.id ?? 0)")
                                                // Add your navigation logic here.
                                                router.navigate(to: .categoryDetailview(category: banner.category))
                                            }) {
                                                MyMontserratText(text: "Shop Now", fontSize: screenWidth * 0.03, color: .white, fontWeight: .bold)
                                                    .padding(.horizontal, 15)
                                                    .padding(.vertical, 8)
                                                    .background(AppColors.primary)
                                                    .cornerRadius(35)
                                            }
                                        }
                                        .padding(.horizontal, screenWidth * 0.0534)
                                        
                                        Spacer(minLength: w / 3)
                                        
                                    }
                                    
                                }
                                .tag(index)
                            }
                            
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                        .frame(height: screenHeight * 0.25)
                        .cornerRadius(screenWidth * 0.0534)
                        .padding(.bottom,screenWidth * 0.0374)
                        .padding(.horizontal, screenWidth * 0.0534)
                        
                        if bannersToShow.count > 1 {
                            HStack(spacing: 5) {
                                ForEach(0..<bannersToShow.count, id: \.self) { index in
                                    Capsule() // Use Capsule for a more elongated shape
                                        .fill(index == currentPage ? AppColors.primary : Color.gray)
                                        .frame(width: index == currentPage ? 20 : 5, height: 5) // Adjust width for the selected circle
                                        .animation(.easeInOut, value: currentPage)
                                }
                            }
                        }
                    }
                    
                }
                
            } else {
                //bannersLoaderView()
            }
        }
    }
}

struct HeadingWithSeeAll: View {
    let headingText: String
    let seeAllAction: () -> Void
    
    var body: some View {
        HStack(spacing: UIScreen.main.bounds.width * 0.0428) {
            // Heading Text ("New Arrival")
            MyMontserratText(
                text: headingText,
                fontSize: UIScreen.main.bounds.width * 0.048, // Directly using the value
                fontWeight: .black
            )
            
            Spacer()
            
            Button {
                seeAllAction()
            }label:  {
                MyMontserratText(
                    text: TextUtils.HomeViewText.seeAll,
                    fontSize: UIScreen.main.bounds.width * 0.037, // Directly using the value
                    color: AppColors.primary,
                    fontWeight: .semibold
                )
            }
        }
        .padding(.horizontal, UIScreen.main.bounds.width * 0.0534) // Horizontal padding based on screen width}
    }
}

struct CategoriesSection: View {
    @Binding var selectedTab: Int
    @ObservedObject var homeViewModel: HomeViewModel
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(spacing: 10) {
                if homeViewModel.isLoadingCategoryData {
                    
                    HeadingWithCateSeeAll(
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
                    
                    HeadingWithCateSeeAll(
                        headingText: TextUtils.HomeViewText.categories,
                        seeAllAction: {
                            selectedTab = 1
                        }
                    )
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: w * 0.0427) {
                            ForEach(homeViewModel.categories ?? []) { category in
                                HomeCategoryCardView(category: category) {
                                    router.navigate(to: .categoryDetailview(category: category))
                                }
                            }
                        }
                        .padding(.horizontal, w * 0.0534)
                    }
                    
                }
            }
        }
        
        
    }
}

struct HeadingWithCateSeeAll: View {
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
            Button {
                seeAllAction()
            }label:  {
                MyMontserratText(
                    text: TextUtils.HomeViewText.seeAll,
                    fontSize: UIScreen.main.bounds.width * 0.037, // Directly using the value
                    color: AppColors.primary,
                    fontWeight: .semibold
                )
            }
        }
        .padding(.horizontal, 20) // Horizontal padding based on screen width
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
