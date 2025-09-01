import SwiftUI
import SDWebImageSwiftUI
import SwiftUI // Assuming you have your necessary imports here
import Lottie // Assuming LottieView1 is a wrapper for Lottie animations
import UserNotifications // For setAppBadge

struct HomeView: View {
    @StateObject private var homeViewModel = HomeViewModel()
    @StateObject private var viewModel = GlobalApisViewModel()
    @Binding var selectedTab: Int
    @EnvironmentObject var router: AppRouter
    @StateObject var localizationManager = LocalizationManager.shared
    @EnvironmentObject var pushManager: PushNotificationManager
    @StateObject private var store = ProductStore.shared

  

    @State private var hasLoaded = false
    @State private var loaderUI = false
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire overlay
    @State private var refreshID = UUID()
    var body: some View {

        VStack {
            CustomAppBar(
                logoImage: "AppLogo",
                notificationAction: { print("Notification clicked") },
                searchAction: { router.navigate(to: .searchScreen) }
            )
            .padding(.horizontal, w * 0.045)
            //.padding(.bottom, screenHeight * 0.0214)

            Spacer()
            ZStack(alignment: .center) {
              //  if (!homeViewModel.homeCategoryProducts.isEmpty ) {
                if (loaderUI) {
                    
                    ScrollView(showsIndicators: true) {
                       
                        LazyVStack(spacing: w * 0.043) {
                            // Header Banner
                            if let headerBanners = homeViewModel.headerBanners, !headerBanners.isEmpty  {
                                BannerView(
                                    viewModel: homeViewModel,
                                    bannerType: "Header",
                                    screenHeight: h,
                                    screenWidth: w
                                )
                            }
                         

                            // Categories
                            if let category = homeViewModel.categories, !category.isEmpty  {
                                CategoriesSection(
                                    selectedTab: $selectedTab,
                                    homeViewModel: homeViewModel
                                )
                            }
 
                             if !homeViewModel.homeCategoryProducts.isEmpty {
                                
                                // Show actual sections
                                ForEach(Array(homeViewModel.homeCategoryProducts.enumerated()), id: \.element.id) { index, homeCategory in
                                  
                                        if index == 2 {
                                            middleBanner()
                                        }
                                        if let products = homeCategory.products, !products.isEmpty {
                                            ProductSection(
                                                title: homeCategory.type ?? "",
                                                id: homeCategory.id,
                                                products: products,
                                                index: index,
                                                homeViewModel: homeViewModel,
                                                globalView: viewModel
                                            )
                                            
                                            .onAppear {
                                          
                                                
                                                let isLastItem = index == homeViewModel.homeCategoryProducts.count - 1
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
                                    
                                }
                              //   middleBanner()
                                // ⏳ Show loading indicator for fetching more if it's loading additional data
                                if homeViewModel.isLoadingMore {
                                    ProgressView("Loading more...")
                                        .padding(.top, 10)
                                }
                            }
                        }
                        .padding(.bottom , w * 0.05)
                        
                        if (homeViewModel.headerBanners?.isEmpty ?? true) &&
                           (homeViewModel.categories?.isEmpty ?? true) &&
                            (homeViewModel.homeCategoryProducts.isEmpty) &&
                            (homeViewModel.middleBanners?.isEmpty ?? true) && !homeViewModel.errorMessages.isEmpty  {
                            EmptyStateHomeView()
                        }
                    }
                }
                
                // --- Loader Overlay ---
                if newLoader {
                    Color.white
                         .ignoresSafeArea()
                         .opacity(overlayOpacity) // Apply opacity to the entire overlay
                        .overlay(
                            VStack {
                                LottieView1("loading_animation")
                                   //  .offset(x:25)
                                    .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                   // .background(Color.red)
                            }
                        )
                       
                        .transition(.opacity) // This transition applies when 'newLoader' changes
                        .zIndex(1)
                    
                }
            }
        }
        .id(refreshID)
        .noInternetOverlay(onRetry: {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
               if NetworkMonitor.shared.isConnected {
                   // maybe refresh your API or UI here
                     apiCall()
               }
        })
        .onChange(of: localizationManager.currentLanguage) { oldValue, newLang in
            // 1. Ensure full opacity and loader is present at the start of refresh
            apiCall()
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
          
            apiCall()
        }

        .task {
            if SessionManager.shared.isLoggedIn {
                await viewModel.getCartCount()
            } else if SessionManager.shared.isGuest {
                BottomViewModel.shared.cartItemCount = CoreDataManager.shared.getTotalCartQuantity()
            }
            guard !hasLoaded else { return }
            homeViewModel.homeCategoryProducts = []
            hasLoaded = true
            newLoader = true     // Show loader initially
            loaderUI = false
            overlayOpacity = 1.0 // Ensure full opacity at the start
            await homeViewModel.fetchAllData()
            await homeViewModel.getAllImages()
            // After data is fetched, initiate the fade-out
            // This gives the user time to register the completed refresh.
            DispatchQueue.main.asyncAfter(deadline: .now() +  0.9) { // Matches fade-out duration
                loaderUI = true
                withAnimation(.easeInOut(duration: 0.1)) {
                    overlayOpacity = 1.0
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
    

    func apiCall() {
        BottomViewModel.shared.cartItemCount = 0
        overlayOpacity = 1.0
         newLoader = true
         loaderUI = false
         // Clear data
         resetData()
         
         // Force UI reload (optional if you want a hard reset)
         withAnimation(.easeInOut) {
             refreshID = UUID()
         }
         
         Task {
          
             await viewModel.getCartCount()
             await homeViewModel.fetchAllData(forceRefresh: true)
             await homeViewModel.getAllImages()
             store.removeProductAll()
            
             if SessionManager.shared.isLoggedIn {
                 await viewModel.getCartCount()
             } else if SessionManager.shared.isGuest {
                 BottomViewModel.shared.cartItemCount = CoreDataManager.shared.getTotalCartQuantity()
             }
            
             // Delay for loader animation
             DispatchQueue.main.asyncAfter(deadline: .now() +  0.9) {
                 loaderUI = true
                 withAnimation(.easeInOut(duration: 0.1)) {
                     overlayOpacity = 0
                     newLoader = false
                 }
             }
         }
    }
    
    func resetData() {
        homeViewModel.homeCategoryProducts.removeAll()
        homeViewModel.categories?.removeAll()
        homeViewModel.headerBanners?.removeAll()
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

    @ViewBuilder
    func middleBanner() -> some View {
        if !(homeViewModel.middleBanners?.isEmpty ?? false) {
            BannerView(
                viewModel: homeViewModel,
                bannerType: "Middle",
                screenHeight: h,
                screenWidth: w
            )
            .padding(.top, h * 0.02)
        }
    }
}


struct ProductSection: View {
    var title: String?
    var id: Int?
    var products: [ProductModel]?
    var index: Int
    @EnvironmentObject var router: AppRouter
    @ObservedObject var homeViewModel: HomeViewModel
    @ObservedObject var globalView: GlobalApisViewModel
    @StateObject private var favoriteModel = ProductDetailViewModel()
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    @StateObject private var store = ProductStore.shared

    
    var body: some View {
        LazyVStack {
            HeadingWithSeeAll(
                headingText: title?.capitalized ?? "",
                seeAllAction: {
                    router.navigate(to: .seeAllView(id: id, name: title))
                }
            )
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: w * 0.025) {
                    if let products = products {
                        ForEach(Array(products.enumerated()), id: \.element.id) { newIndex, product in
                            
                            Button {
                                router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
                            } label: {
                                ProductCard1(product: product) {
                                    Task {
                                        await favoriteModel.addToFavorite(product_id: product.id?.description ?? "0")
                                        if favoriteModel.addCardResponse?.status ?? false {
                                            homeViewModel.homeCategoryProducts[index].products?[newIndex].isfavourite?.toggle()
                                        }
                                    }
                                    
                                } onAddProductQuantity: {
                                   
                                    if SessionManager.shared.isLoggedIn {
                                        let currentQuantity = homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity
                                        let updatedQuantity = (currentQuantity ?? 0) + 1
                                        
                                        Task {
                                            await favoriteModel.addToCartNew(
                                                product_id: product.id?.description ?? "0",
                                                quantity: "\(updatedQuantity)"
                                            )

                                            if favoriteModel.addCardResponse?.status ?? false {
                                                homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity = updatedQuantity
                                                bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount +  1
                                            }
                                        }
                                    } else if SessionManager.shared.isGuest {
                                    guard let id = product.id?.description else {
                                        debugPrint("Invalid product")
                                            return
                                        }

                                        let productId = id
                                        let price = product.price ?? "0"
                                        let filteredPrice = price.filter { "0123456789.".contains($0) }
                                        let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) ?? 0
                                        let newQuantity = currentQuantity + 1

                                        // Update local quantity
                                        homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity = newQuantity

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
                                            debugPrint("First time adding")
                                        }
                                    }
                                  
                                } onRemovePrudctQuantity: {
                                    if SessionManager.shared.isLoggedIn {
                                        if let product = homeViewModel.homeCategoryProducts[index].products?[safe: newIndex] {
                                            let updatedQuantity = max((product.quantity ?? 0) - 1, 0)

                                            Task {
                                                await favoriteModel.addToCartNew(
                                                    product_id: product.id?.description ?? "0",
                                                    quantity: "\(updatedQuantity)"
                                                )

                                                if favoriteModel.addCardResponse?.status ?? false {
                                                    homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity = updatedQuantity
                                                   // if updatedQuantity != 0 {
                                                        bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount - 1
                                                   // }
                                                }
                                            }
                                        }
                                    } else if SessionManager.shared.isGuest {
                                        guard let id = product.id?.description else {
                                            debugPrint("Invalid product")
                                                return
                                            }

                                            let productId = id
                                            let price = product.price ?? "0"
                                            let filteredPrice = price.filter { "0123456789.".contains($0) }
                                            let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) ?? 0
                                            let updatedLocal = max((currentQuantity) - 1, 0)
                                                if updatedLocal == 0 {
                                                  let status =  CoreDataManager.shared.deleteCardProduct(productId: productId)
                                                    homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity = 0
                                                    if status {
                                                        bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount - 1
                                                    }
                                                } else {
                                                    let newQuantity = currentQuantity - 1

                                                    // Update local quantity
                                                    homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity = newQuantity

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
                                                        debugPrint("First time adding")
                                                    }
                                                }
                                      }
                                  
                                }

                            }
                            .onAppear {
                            
                                if SessionManager.shared.isGuest {
                                    if let id = product.id?.description {
                                        if CoreDataManager.shared.isProductAvailableLocally(productId: id) {
                                               let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: id) ?? 0
                                                homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity = currentQuantity
                                                homeViewModel.homeCategoryProducts[index].products?[newIndex].isfavourite = false
                                               bottomValueUpdate.cartItemCount =  CoreDataManager.shared.getTotalCartQuantity()
                                        }
                                    }
                                } else if SessionManager.shared.isLoggedIn {
                                    Task {
                                        await globalView.getCartCount()
                                    }
                                    
                                   // await viewModel.getCartCount()
                                    if let id = product.id?.description {
                                        if store.hasProduct(productId: id) {
                                            // Get current store values
                                            let currentQuantity = store.getProductCount(productId: id)
                                            let isFavFromStore = store.isFavourite(productId: id)
                                            
                                            // Make sure product.quantity is never nil
                                           // let serverQuantity = product.quantity ?? 0
                                           // let serverFav = product.isfavourite ?? false
                                            
                                            // Always keep the higher quantity
                                           // let finalQuantity = max(serverQuantity, currentQuantity)
                                           // homeViewModel.homeCategoryProducts[index].products?[newIndex].quantity = currentQuantity
                                            
                                            // Favourite is true if either store OR server says so
                                           // let finalFavStatus = isFavFromStore || serverFav
                                            homeViewModel.homeCategoryProducts[index].products?[newIndex].isfavourite = isFavFromStore
                                        } else {
                                            debugPrint("❌ Product not found")
                                        }
                                    }
                                }
                            }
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
    @State private var timer: Timer?
    @State private var imageOpacity: Double = 0.0
    
    private var bannersToShow: [Banner1] {
        if bannerType == "Header" {
            return viewModel.headerBanners ?? []
        } else if bannerType == "Middle" {
            return viewModel.middleBanners ?? []
        }
        return []
    }

    fileprivate func bannersLoaderView() -> some View {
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

    // Start the timer to scroll automatically
    func startAutoScroll() {
        timer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { _ in
            // Increase currentPage and reset to 0 if it's the last page
            withAnimation {
                currentPage = (currentPage + 1) % bannersToShow.count
            }
        }
    }

    var body: some View {
        LazyVStack {
            if viewModel.isLoading {
                bannersLoaderView()
            } else if !viewModel.errorMessages.isEmpty {
//                ErrorMessageView(message: viewModel.errorMessages)
//                Text(viewModel.errorMessages)
//                    .padding()
//                    .frame(height: screenHeight * 0.25)
            } else if !bannersToShow.isEmpty {
                Group {
                    if bannerType == "Header" {
                        TabView(selection: $currentPage) {
                            ForEach(0..<bannersToShow.count, id: \.self) { index in
                                let banner = bannersToShow[index]
                                ZStack(alignment: .leading) {
                                  
                                    WebImage(url: URL(string: localizationManager.currentLanguage == "en" ?  (banner.image?.enImage ?? "") : (banner.image?.arImage ?? "")),options: [.highPriority, .retryFailed]) { image in
                                        image
                                            .resizable()
                                            .scaledToFill()
                                            .opacity(imageOpacity)
                                              .onAppear {
                                                  withAnimation(.easeInOut(duration: 0.5)) {
                                                      imageOpacity = 1.0
                                                  }
                                              }
                                    } placeholder: {
                                        Image("placeholder_image2")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(maxWidth: screenWidth, maxHeight: .infinity)
                                            .padding(10)
                                    }
                                    .indicator(.activity)
                                    .scaledToFill()
                                    .frame(maxWidth: screenWidth, maxHeight: .infinity)
                               

                                    HStack {
                                        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                                            MyMontserratText(text: banner.title ?? "", fontSize: screenWidth * 0.05, fontWeight: .bold)
                                            MyMontserratText(text: banner.subtitle ?? "", fontSize: screenWidth * 0.035, fontWeight: .medium)
                                            Button(action: {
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
                                         Spacer(minLength: screenWidth / 3)
                                    }
                                }
                                .tag(index)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                        .frame(height: screenHeight * 0.25)
                        .edgesIgnoringSafeArea(.top)
                        .onAppear {
                            startAutoScroll()  // Start the auto scroll timer when the view appears
                        }
                        .onDisappear {
                            timer?.invalidate()  // Stop the timer when the view disappears
                        }

                        if bannersToShow.count > 1 {
                            HStack(spacing: 5) {
                                ForEach(0..<bannersToShow.count, id: \.self) { index in
                                    Capsule()
                                        .fill(index == currentPage ? AppColors.primary : Color.gray)
                                        .frame(width: index == currentPage ? 20 : 5, height: 5)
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
                                            .onAppear {
                                                withAnimation(.easeInOut(duration: 0.5)) {
                                                    imageOpacity = 1.0
                                                }
                                            }
                                    } placeholder: {
                                        Image("placeholder_image2")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(maxWidth: screenWidth, maxHeight: .infinity)
                                            .padding(10)
                                    }
                                    .indicator(.activity)
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .cornerRadius(10)
                                    .clipShape(Rectangle())

                                    HStack {
                                        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
                                            MyMontserratText(text: banner.title ?? "", fontSize: screenWidth * 0.05, fontWeight: .bold)
                                            MyMontserratText(text: banner.subtitle ?? "", fontSize: screenWidth * 0.035, fontWeight: .medium)
                                            Button(action: {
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
                                        Spacer(minLength: screenWidth / 3)
                                    }
                                }
                                .tag(index)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                        .frame(height: screenHeight * 0.25)
                        .cornerRadius(screenWidth * 0.0534)
                        .padding(.bottom, screenWidth * 0.0374)
                        .padding(.horizontal, screenWidth * 0.0534)
                        .onAppear {
                            startAutoScroll()  // Start the auto scroll timer when the view appears
                        }
                        .onDisappear {
                            timer?.invalidate()  // Stop the timer when the view disappears
                        }

                        if bannersToShow.count > 1 {
                            HStack(spacing: 5) {
                                ForEach(0..<bannersToShow.count, id: \.self) { index in
                                    Capsule()
                                        .fill(index == currentPage ? AppColors.primary : Color.gray)
                                        .frame(width: index == currentPage ? 20 : 5, height: 5)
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
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: UIScreen.main.bounds.width * 0.025) {
                                ForEach(0..<5) { _ in
                                    HomeCategoryCardShimmerView()
                                }
                            }
                            .padding(.horizontal, 15)
                        }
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


struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView(selectedTab: .constant(0))
           
    }
}
