import SwiftUI



import SwiftUI

// Assuming all other necessary views and models are defined.

struct HomeView: View {
    @ObservedObject var caroselViewModel = CaroselViewModel() // Keep if still used
    @StateObject private var homeViewModel = HomeViewModel()

    @Binding var selectedTab: Int
    @State private var isPushed = false

    @StateObject var localizationManager = LocalizationManager.shared

    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width

    // Assuming 'brands' is a static array for BrandSection.
    // If fetched, move it to HomeViewModel.
//    let brands: [String] = ["Brand A", "Brand B", "Brand C", "Brand D", "Brand E"] // Example brands


    var body: some View {
        NavigationView {
            ScrollView {
                VStack {
                    CustomAppBar(
                        logoImage: "AppLogo",
                        notificationAction: { print("Notification clicked") },
                        searchAction: { print("Search clicked") }
                    )
                    .padding(.horizontal, screenWidth * 0.045)
                    .padding(.vertical, screenHeight * 0.008)

                    BannerView(viewModel: homeViewModel, bannerType: "Header", screenHeight: screenHeight, screenWidth: screenWidth)

                    CategoriesSection(selectedTab: $selectedTab, homeViewModel: homeViewModel)

                    // --- Dynamic Product Sections Area ---
                    // Use a VStack here to ensure all dynamic sections and injected views are arranged vertically
                    VStack {
                        if homeViewModel.isLoadingHomeCategoryProductsData {
                            // Show multiple shimmer sections while loading
                            ForEach(0..<3, id: \.self) { _ in // Display a fixed number of shimmer sections
                                ProductSectionShimmerView(screenWidth: screenWidth, screenHeight: screenHeight)
                            }
                        } else if let errorMessage = homeViewModel.homeCategoryProductsErrorMessage, !errorMessage.isEmpty {
                            
                            BannerView(viewModel: homeViewModel, bannerType: "Middle", screenHeight: screenHeight, screenWidth: screenWidth).padding(.horizontal, w*0.0).padding(.top, h*0.02)
                                  BrandSection(headingText: TextUtils.HomeViewText.brands, brands: homeViewModel.brands)
//
                        } else if homeViewModel.homeCategoryProducts.isEmpty {
                            BannerView(viewModel: homeViewModel, bannerType: "Middle", screenHeight: screenHeight, screenWidth: screenWidth).padding(.horizontal, w*0.0).padding(.top, h*0.02)
                                  BrandSection(headingText: TextUtils.HomeViewText.brands, brands: homeViewModel.brands)
                        
                        } else {
                            // Loop through dynamically fetched product categories
                            ForEach(homeViewModel.homeCategoryProducts.indices, id: \.self) { index in
                                let homeCategory = homeViewModel.homeCategoryProducts[index]

                                ProductSection(
                                    title: homeCategory.type, // Use dynamic title from HomeCategoryModel
                                    products: homeCategory.products // Use dynamic products from HomeCategoryModel
                                )

                                // Insert Middle Banner after the second product category (index 1)
                                if index == 1 {
                                    BannerView(viewModel: homeViewModel, bannerType: "Middle", screenHeight: screenHeight, screenWidth: screenWidth).padding(.horizontal, w*0.0).padding(.top, h*0.02)
                                }

                                // Insert Brand Section after the fourth product category (index 3)
                                if index == 3 {
                                    
                                    BrandSection(headingText: TextUtils.HomeViewText.brands, brands: homeViewModel.brands)

//                                                        BrandSection(headingText: TextUtils.HomeViewText.brands, brands: brands)
                                }
                            }
                        }
                    } // End of Dynamic Product Sections Area
                    .background(Color.white) // Apply background if you want this section to have its own background

                    // You no longer need these hardcoded sections here as they are now dynamic
                    // ProductSection(title: TextUtils.HomeViewText.newarrival, products: products)
                    // ProductSection(title: TextUtils.HomeViewText.clothings, products: cloth)
                    // BannerView(viewModel: homeViewModel, bannerType: "Middle", screenHeight: screenHeight, screenWidth: screenWidth)
                    // ProductSection(title: TextUtils.HomeViewText.towels, products: towel)
                    // ProductSection(title: TextUtils.HomeViewText.soraDeals, products: cloth)
                    // BrandSection(headingText: TextUtils.HomeViewText.brands, brands: brands)
                    // ProductSection(title: TextUtils.HomeViewText.cupmug, products: cup)
                    // ProductSection(title: TextUtils.HomeViewText.discountProduct, products: cloth)

                    
                    
                    Spacer()
                } // End of main VStack within ScrollView
                .background(Color.white)
            } // End of ScrollView
            .onAppear {
                Task {
                    await homeViewModel.fetchAllData() // Fetch all data on appear
                }
                if localizationManager.currentLanguage == "en" {
                    localizationManager.changeLanguage(to: "en")
                } else {
                    localizationManager.changeLanguage(to: "ar")
                }
            }
            .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.clear
                    .frame(height: 0)
                    .background(Color.white)
            }
        } // End of NavigationView
        .toolbar(.hidden, for: .navigationBar)
        .refreshable {
            Task {
                await homeViewModel.fetchAllData(forceRefresh: true) // Force refresh on pull-to-refresh
            }
        }
    }
}
//struct HomeView: View {
//    @ObservedObject var caroselViewModel = CaroselViewModel()
//    @StateObject private var homeViewModel = HomeViewModel()
//
//    @Binding var selectedTab: Int // Make selectedTab a Binding
//    @State private var isPushed = false
//    
//    @StateObject var localizationManager = LocalizationManager.shared
//
//    let screenHeight = UIScreen.main.bounds.height
//    let screenWidth = UIScreen.main.bounds.width
//
// 
//    var body: some View {
//        NavigationView{
//            ScrollView {
//                VStack {
//                    CustomAppBar(
//                        logoImage: "AppLogo",
//                        notificationAction: { print("Notification clicked") },
//                        searchAction: { print("Search clicked") }
//                    )
//                    .padding(.horizontal, screenWidth * 0.045)
//                    .padding(.vertical, screenHeight * 0.008)
//                    BannerView(viewModel: homeViewModel, bannerType: "Header", screenHeight: screenHeight, screenWidth: screenWidth)
//
//              
//
//                                     
//                    CategoriesSection(selectedTab: $selectedTab, homeViewModel: homeViewModel)
//                    
//                    ProductSection(title: TextUtils.HomeViewText.newarrival, products: products)
//                  
//                    
//                    ProductSection(title: TextUtils.HomeViewText.clothings, products: cloth)
//
//                    BannerView(viewModel: homeViewModel, bannerType: "Middle", screenHeight: screenHeight, screenWidth: screenWidth)
//                    ProductSection(title: TextUtils.HomeViewText.towels, products: towel)
//                    ProductSection(title: TextUtils.HomeViewText.soraDeals, products: cloth)
//                    
//                    BrandSection(headingText: TextUtils.HomeViewText.brands, brands: brands)
//                    ProductSection(title: TextUtils.HomeViewText.cupmug, products: cup)
//                    ProductSection(title: TextUtils.HomeViewText.discountProduct, products: cloth)
//                    
//                }
//                
//                .background(Color.white)
//            }
//            .onAppear {
//                Task {
//                    await homeViewModel.fetchAllData()
//
//                    
//                }
//                if localizationManager.currentLanguage == "en" {
//                    localizationManager.changeLanguage(to: "en")
//                } else {
//                    localizationManager.changeLanguage(to: "ar")
//                }
//            }
//            .navigationBarBackButtonHidden(true)
//            .navigationBarHidden(true).safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
//                Color.clear
//                    .frame(height: 0)
//                    .background(Color.white)
//            }
//            
//        }
//        .toolbar(.hidden, for: .navigationBar).refreshable {
//            Task{
//                await homeViewModel.fetchAllData(forceRefresh: true)
//            }
//        }
//    }
//}
struct ProductSection: View {
    var title: String
    var products: [ProductModel]
    @EnvironmentObject var router: AppRouter
    var body: some View {
        VStack {
            
            
            HeadingWithSeeAll(
                headingText: title,
                seeAllAction: {
                    router.navigate(to: .categoryDetailview(category: nil))
                    
                }
            ).padding(.top,h*0.015)
                
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: w*0.025) {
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
        VStack {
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



//struct BrandSection: View {
//    let headingText: String
//    let brands: [Brand]
//    
//    var body: some View {
//        VStack {
//            HeadingWithSeeAll(
//                headingText: headingText,
//                seeAllAction: {
//                    // Action when 'See All' is tapped
//                    print("See All tapped!")
//                }
//            )
//            
//            // Horizontal ScrollView for brands
//            ScrollView(.horizontal, showsIndicators: false) {
//                HStack(spacing: 16) {
//                    ForEach(brands) { brand in
//                        BrandItem(brand: brand) {
//                            // Handle brand item tap
//                            print("\(brand.brand) tapped!")
//                        }
//                    }
//                }
//                .padding(.horizontal, 15)
//            }
//        }
//    }
//}
//
//
//struct BrandItem: View {
//    let brand: Brand
//    let action: () -> Void // Action closure
//
//    var body: some View {
//        VStack(spacing: 10) {
//            Button(action: {
//                action() // Execute the action when tapped
//            }) {
//       
//                    // Single background image for all brands
//                    Image(brand.iconName) // Replace with actual icon image names
//                        .resizable()
//                        .scaledToFill()
//                        .frame(width: w*0.18, height: h*0.08) // Fixed size for the circle background
////                        .clipShape(Circle())  // Ensure it's circular
//                        .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 2)) // Border with opacity
//                        .shadow(radius: 7) // Add shadow for better visual
//                
//            }
//            
//            
//            
//            MyMontserratText(text: brand.brand, fontSize: w*0.03,fontWeight: .bold)
//
//
//        }
//        .frame(width: w * 0.26    , height: h * 0.14) // ✅ Fixed width and height
//        
//        
//        
//              .background(Color.white) // Ensure a white background behind the card
//              .cornerRadius(15) // Apply corner radius to the outermost container
//              .shadow(color: Color.black.opacity(0.05), radius: 9, x: 1, y: 5)
//
////              .shadow(color: Color.gray.opacity(0.2), radius: 7) // Optional: Add shadow for card effect
//              .overlay(
//                
//                  RoundedRectangle(cornerRadius: 17) // Apply rounded corners to the border
//                    .stroke(Color.gray.opacity(0.2), lineWidth: 1.8)
//                  // Apply border to the container
//              )
//    }
//}





class BannerViewModel: ObservableObject {
    @Published var banners: [Banner] = [
        Banner(title: "Effortless Style, Timeless Elegance",
               subtitle: "Limited Time Sale! Get up to 30% off on selected items.",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.temBannerImage1,
               //               ProductimageName: ImageUtils.HomeViewImages.child, // Your product image name here
               buttonActionURL: "https://www.example.com"),
        
        Banner(title: "Effortless Style, Timeless Elegance",
               subtitle: "Limited Time Sale! Get up to 30% off on selected items.",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.temBannerImage1,
               //               ProductimageName: ImageUtils.HomeViewImages.child, // Another image name here
               buttonActionURL: "https://www.example.com"),
        
        Banner(title: "Amazing Deals on Shoes",
               subtitle: "Get up to 40% off on your favorite footwear.",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.tempBannerImage2,
               //               ProductimageName: ImageUtils.HomeViewImages.child, // Another image name here
               buttonActionURL: "https://www.example.com"),
        Banner(title: "Amazing Deals on Shoes",
               subtitle: "Get up to 40% off on your favorite footwear.",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.tempBannerImage2,
               //               ProductimageName: ImageUtils.HomeViewImages.child, // Another image name here
               buttonActionURL: "https://www.example.com")
        
        
    ]
    
}

class CaroselViewModel: ObservableObject {
    @Published var banners: [Banner] = [
        Banner(title: "Adorable Plus Toys",
               subtitle: "Up to 30% Off",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.card3,
               //               ProductimageName: ImageUtils.HomeViewImages.bannerToy, // Your product image name here
               buttonActionURL: "https://www.example.com"),
        
     
        
    ]
    
}

struct Banner {
    let title: String
    let subtitle: String
    let buttonText: String
    let imageName: String
    let buttonActionURL: String
}

























//    var body: some View {
//
//
//        GeometryReader { geometry in
//            TabView {
//                // Loop through the banners
//                ForEach(viewModel.banners, id: \.imageName) { banner in
//                    GeometryReader { geometry in
//
//                        ZStack {
//                            // Background image (main banner image)
//                            Image(banner.imageName) // Your image name here
//                                .resizable()
//                                .scaledToFill()
//                                .frame(width: geometry.size.width, height: geometry.size.height) // Adjust to take full height
//                                .cornerRadius(10)
//                            //  .background(Color.black)
//                                .clipShape(Rectangle())
//
//
//                            HStack(spacing: 0) {
//                                // Left part: Text and Button (60% width)
//                                VStack(alignment: .leading, spacing: 10) {
//                                    Text(banner.title)
//                                        .font(TextStyle.Small12.font)
//                                        .fontWeight(TextStyle.Small15.weight)
//                                        .foregroundColor(Color.black)
//                                        .padding(.trailing, geometry.size.height * 1 )
//                                        .padding(.top, geometry.size.height * 0.15)
//                                        .multilineTextAlignment(.leading)
//                                        .padding(.leading , geometry.size.width * 0.05)
//                                    Text(banner.subtitle)
//                                        .font(.system(size: 10))
//                                        .foregroundColor(.black)
//                                        .padding(.top, geometry.size.height * 0.0)
//                                        .padding(.trailing, geometry.size.height * 1)
//                                        .padding(.leading , geometry.size.width * 0.05)
//
//                                    Button(action: {
//                                        // Open the URL when the button is clicked
//                                        if let url = URL(string: banner.buttonActionURL) {
//                                            UIApplication.shared.open(url)
//                                        }
//                                    }) {
//                                        Text(banner.buttonText)
//                                            .font(.system(size: 9, weight: .bold))
//                                            .foregroundColor(.white)
//                                            .padding(.horizontal, 15)
//                                            .padding(.vertical, 8)
//                                            .background(Color.black) // Button color
//                                            .cornerRadius(35)
//
//                                    }
//                                    .padding(.top, 5)
//                                    .padding(.leading , geometry.size.width * 0.05)
//                                    //                                                .padding(.trailing, geometry.size.height * 0.1)
//                                    Spacer()
//                                }
//
//
//
//                            }
//                        }
//                    }
//                    .frame(height: geometry.size.height) // Set dynamic height for the entire banner
//                    //                                .background(Color.red) // Set background color
//                }
//            }
//        }
//        .padding(5)
//        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//        .frame(height: screenHeight * 0.26) // Adjust overall frame size of the TabView
//        .edgesIgnoringSafeArea(.top) // Ensure it ignores top safe area to use full screen
//
//    }


struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        // Create a state for selectedTab in the preview
        HomeView(selectedTab: .constant(0))  // Default value of 0 for selectedTab
    }
}

//struct HomeView: View {
//    // Observed object to observe BannerViewModel
//    @ObservedObject var viewModel = BannerViewModel()
//    @ObservedObject var caroselViewModel = CaroselViewModel() // Corrected initialization here
//    let h = UIScreen.main.bounds.height
//    let w = UIScreen.main.bounds.width
//    @State private var selectedTab = 1
//    @State private var isPushed = false
//  
//    var body: some View {
//        GeometryReader { geometry in
//
//            NavigationView{
//                ScrollView {
//                    VStack() {
//                        CustomAppBar(
//                            logoImage: "AppLogo", // Replace with your logo image name
//                            notificationAction: {
//                                // Action when the bell icon is clicked
//                                print("Notification clicked")
//                            },
//                            searchAction: {
//                                // Action when the search icon is clicked
//                                print("Search clicked")
//                            }
//                            
//
//                        ).padding(.horizontal,w*0.045).padding(.vertical,h*0.008)
//                        GeometryReader { geometry in
//                            TabView {
//                                // Loop through the banners
//                                ForEach(viewModel.banners, id: \.imageName) { banner in
//                                    GeometryReader { geometry in
//                                     
//                                        ZStack {
//                                            // Background image (main banner image)
//                                            Image(banner.imageName) // Your image name here
//                                                .resizable()
//                                                .scaledToFill()
//                                                .frame(width: geometry.size.width, height: geometry.size.height) // Adjust to take full height
//                                                .cornerRadius(10)
//                                            //  .background(Color.black)
//                                                .clipShape(Rectangle())
//                                            
//                                            
//                                            HStack(spacing: 0) {
//                                                // Left part: Text and Button (60% width)
//                                                VStack(alignment: .leading, spacing: 10) {
//                                                    Text(banner.title)
//                                                        .font(TextStyle.Small12.font)
//                                                        .fontWeight(TextStyle.Small15.weight)
//                                                        .foregroundColor(Color.black)
//                                                        .padding(.trailing, geometry.size.height * 1 )
//                                                        .padding(.top, geometry.size.height * 0.15)
//                                                        .multilineTextAlignment(.leading)
//                                                        .padding(.leading , geometry.size.width * 0.05)
//                                                    Text(banner.subtitle)
//                                                        .font(.system(size: 10))
//                                                        .foregroundColor(.black)
//                                                        .padding(.top, geometry.size.height * 0.0)
//                                                        .padding(.trailing, geometry.size.height * 1)
//                                                        .padding(.leading , geometry.size.width * 0.05)
//                                                    
//                                                    Button(action: {
//                                                        // Open the URL when the button is clicked
//                                                        if let url = URL(string: banner.buttonActionURL) {
//                                                            UIApplication.shared.open(url)
//                                                        }
//                                                    }) {
//                                                        Text(banner.buttonText)
//                                                            .font(.system(size: 9, weight: .bold))
//                                                            .foregroundColor(.white)
//                                                            .padding(.horizontal, 15)
//                                                            .padding(.vertical, 8)
//                                                            .background(Color.black) // Button color
//                                                            .cornerRadius(35)
//
//                                                    }
//                                                    .padding(.top, 5)
//                                                    .padding(.leading , geometry.size.width * 0.05)
//                                                    //                                                .padding(.trailing, geometry.size.height * 0.1)
//                                                    Spacer()
//                                                }
//                                                
//                                                
//                                                
//                                            }
//                                        }
//                                    }
//                                    .frame(height: geometry.size.height) // Set dynamic height for the entire banner
//                                    //                                .background(Color.red) // Set background color
//                                }
//                            }
//                        }
//                        .padding(5)
//                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//                        .frame(height: geometry.size.height * 0.26) // Adjust overall frame size of the TabView
//                        .edgesIgnoringSafeArea(.top) // Ensure it ignores top safe area to use full screen
//                        
//                        
//                        VStack(alignment: .leading) {
//                            //Spacer(minLength: 16)
//                            
//                            HeadingWithSeeAll(
//                                headingText: TextUtils.HomeViewText.categories,
//                                seeAllAction: {
//                                    // Action when 'See All' is tapped
//                                    print("See All tapped!")
//                                }
//                            )
//
//
//                         
//                            ScrollView(.horizontal, showsIndicators: false) {
//                                HStack(spacing: 20) {
//                                    ForEach(categories) { category in
//                                        // Pass the action closure to the CategoryItem
//                                        CategoryItem(category: category) {
//                                            // Perform a specific action when a category is tapped
//                                            print("\(category.name) tapped!")
//                                            // You can add more custom actions here
//                                        }
//                                    }
//                                }
//                                .padding(.horizontal, 15)
//                            }
//                            
//                            Spacer(minLength: 30)
//                            
//                            
//                            
//                            HeadingWithSeeAll(
//                                headingText: TextUtils.HomeViewText.newarrival,
//                                seeAllAction: {
//                                    // Action when 'See All' is tapped
//                                    print("See All tapped!")
//                                }
//                            )
//
//                            Spacer(minLength: 20)
//                            
//                        }
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 15) {
//                                ForEach(products) { product in
//                                    ProductCard(
//                                        product: product,
//                                                            onHeartTap: {
//                                                                print(" added csdfsdfto cart")
//
//                                                            },
//                                                            onCartTap: {
//                                                                print(" added to cart")
//                                                            }
//                                                        )
//
//                                }
//                            }
//                            .padding(.horizontal, w*0.05)
//                            
//                        }
//                        Spacer(minLength: 30)
//                        
//                        
//                        
//                        HeadingWithSeeAll(
//                            headingText: TextUtils.HomeViewText.clothings,
//                            seeAllAction: {
//                                // Action when 'See All' is tapped
//                                print("See All tapped!")
//                            }
//                        )
//                        
//
//                        Spacer(minLength: 20)
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 15) {
//                                ForEach(cloth) { clothItem in // Corrected this part
//                                    ProductCard(
//                                        product: clothItem,
//                                                            onHeartTap: {
//                                                                print(" added csdfsdfto cart")
//
//                                                            },
//                                                            onCartTap: {
//                                                                print(" added to cart")
//                                                            }
//                                                        )
////
//                                }
//                            }
//                            .padding(.horizontal, 15)
//                        }
//                        Spacer(minLength: 30)
//
//                        GeometryReader { geometry in
//                            TabView {
//                                // Loop through the banners
//                                ForEach(viewModel.banners, id: \.imageName) { banner in
//                                    GeometryReader { geometry in
//                                     
//                                        ZStack {
//                                            // Background image (main banner image)
//                                            Image(banner.imageName) // Your image name here
//                                                .resizable()
//                                                .scaledToFill()
//                                                .frame(width: geometry.size.width, height: geometry.size.height) // Adjust to take full height
//                                                .cornerRadius(10)
//                                            //  .background(Color.black)
//                                                .clipShape(Rectangle())
//                                            
//                                            
//                                            HStack(spacing: 0) {
//                                                // Left part: Text and Button (60% width)
//                                                VStack(alignment: .leading, spacing: 10) {
//                                                    Text(banner.title)
//                                                        .font(TextStyle.Small12.font)
//                                                        .fontWeight(TextStyle.Small15.weight)
//                                                        .foregroundColor(Color.black)
//                                                        .padding(.trailing, geometry.size.height * 1 )
//                                                        .padding(.top, geometry.size.height * 0.15)
//                                                        .multilineTextAlignment(.leading)
//                                                        .padding(.leading , geometry.size.width * 0.05)
//                                                    Text(banner.subtitle)
//                                                        .font(.system(size: 10))
//                                                        .foregroundColor(.black)
//                                                        .padding(.top, geometry.size.height * 0.0)
//                                                        .padding(.trailing, geometry.size.height * 1)
//                                                        .padding(.leading , geometry.size.width * 0.05)
//                                                    
//                                                    Button(action: {
//                                                        // Open the URL when the button is clicked
//                                                        if let url = URL(string: banner.buttonActionURL) {
//                                                            UIApplication.shared.open(url)
//                                                        }
//                                                    }) {
//                                                        Text(banner.buttonText)
//                                                            .font(.system(size: 9, weight: .bold))
//                                                            .foregroundColor(.white)
//                                                            .padding(.horizontal, 15)
//                                                            .padding(.vertical, 8)
//                                                            .background(Color.black) // Button color
//                                                            .cornerRadius(35)
//
//                                                    }
//                                                    .padding(.top, 5)
//                                                    .padding(.leading , geometry.size.width * 0.05)
//                                                    //                                                .padding(.trailing, geometry.size.height * 0.1)
//                                                    Spacer()
//                                                }
//                                                
//                                                
//                                                
//                                            }
//                                        }
//                                    }
//                                    .frame(height: geometry.size.height) // Set dynamic height for the entire banner
//                                    //                                .background(Color.red) // Set background color
//                                }
//                            }
//                        }
//                        .padding(5)
//                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//                        .frame(height: geometry.size.height * 0.26) // Adjust overall frame size of the TabView
//                        .edgesIgnoringSafeArea(.top) // Ensure it ignores top safe area to use full screen
//                        
//                        
//                        Spacer(minLength: 30)
//                        
//                        
//                        
//                        
//                        HeadingWithSeeAll(
//                            headingText: TextUtils.HomeViewText.towels,
//                            seeAllAction: {
//                                // Action when 'See All' is tapped
//                                print("See All tapped!")
//                            }
//                        )
//             
//                        Spacer(minLength: 20)
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 15) {
//                                ForEach(towel) { towelItem in // Corrected this part
//                                    ProductCard(
//                                        product: towelItem,
//                                                            onHeartTap: {
//                                                                print(" added csdfsdfto cart")
//
//                                                            },
//                                                            onCartTap: {
//                                                                print(" added to cart")
//                                                            }
//                                                        )
////
////                                    }
//                                }
//                            }
//                            .padding(.horizontal, 15)
//                        }
//                        Spacer(minLength: 30)
//                        
//                        
//                        
//                        HeadingWithSeeAll(
//                            headingText: TextUtils.HomeViewText.soraDeals,
//                            seeAllAction: {
//                                // Action when 'See All' is tapped
//                                print("See All tapped!")
//                            }
//                        )
//             
//          
//                        Spacer(minLength: 20)
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 15) {
//                                ForEach(cloth) { clothItem in // Corrected this part
//                                    ProductCard(
//                                        product: clothItem,
//                                                            onHeartTap: {
//                                                                print(" added csdfsdfto cart")
//
//                                                            },
//                                                            onCartTap: {
//                                                                print(" added to cart")
//                                                            }
//                                                        )
////
//                                }
//                            }
//                            .padding(.horizontal, 15)
//                        }
//                        Spacer(minLength: 30)
//                        HeadingWithSeeAll(
//                            headingText: TextUtils.HomeViewText.brands,
//                            seeAllAction: {
//                                // Action when 'See All' is tapped
//                                print("See All tapped!")
//                            }
//                        )
//         
//                        Spacer(minLength: 20)
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 16) {
//                                ForEach(brands) { brand in
//                                    BrandItem(brand: brand) {
//                                        // Handle brand item tap
//                                        print("\(brand.brand) tapped!")
//                                    }
//                                }
//                            }
//                            .padding(.horizontal, 15)
//                        }
//                        Spacer(minLength: 30)
//                        HeadingWithSeeAll(
//                            headingText: TextUtils.HomeViewText.cupmug,
//                            seeAllAction: {
//                                // Action when 'See All' is tapped
//                                print("See All tapped!")
//                            }
//                        )
//                 
//                        Spacer(minLength: 20)
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 15) {
//                                ForEach(cup) { cupItem in // Corrected this part
//                                    ProductCard(
//                                        product: cupItem,
//                                                            onHeartTap: {
//                                                                print(" added csdfsdfto cart")
//
//                                                            },
//                                                            onCartTap: {
//                                                                print(" added to cart")
//                                                            }
//                                                        )
//
//                                }
//                            }
//                            .padding(.horizontal, 15)
//                        }
//                        Spacer(minLength: 30)
//                        
//                        
//                        HeadingWithSeeAll(
//                            headingText: TextUtils.HomeViewText.discountProduct,
//                            seeAllAction: {
//                                // Action when 'See All' is tapped
//                                print("See All tapped!")
//                            }
//                        )
//           
//                        Spacer(minLength: 20)
//                        
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 15) {
//                                ForEach(cloth) { clothItem in // Corrected this part
//                                    ProductCard(
//                                        product: clothItem,
//                                                            onHeartTap: {
//                                                                print(" added csdfsdfto cart")
//
//                                                            },
//                                                            onCartTap: {
//                                                                print(" added to cart")
//                                                            }
//                                                        )
////
//                                }
//                            }
//                            .padding(.horizontal, 15)
//                        }
//                        
//                    }
//                  
//                }
//                .navigationBarBackButtonHidden(true) // Hide the back button
//                .navigationBarHidden(true)
//                .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
//                            Color.clear
//                                .frame(height: 0)
//                                .background(Color.white)
//                        }
//                
//                .background(Color.white)
//                
//                
//            }
//        }
//    }
//    
    
    // Preview for HomeView
//    struct HomeView_Previews: PreviewProvider {
//        static var previews: some View {
//            HomeView()
//        }
////            .navigationBarHidden(true)
//    }
////        .navigationBarHidden(true)



//                        TabView {
//                            // Loop through the banners from the viewModel
//                            ForEach(caroselViewModel.banners, id: \.imageName) { banner in
//                                GeometryReader { geometry in
//                                    Image(banner.imageName) // Your image name here
//                                        .resizable()
//                                        .scaledToFill()
//                                        .frame(height: 190) // Adjust the height as needed
//                                        .cornerRadius(10)
//                                        .clipShape(Rectangle())
//                                    HStack(spacing: 0) {
//                                        // Left part: Text and Button (70% width)
//                                        VStack(alignment: .leading,spacing: 0) {
//                                            Spacer(minLength: 2)
//
//                                            Text(banner.title)
//                                                .font(TextStyle.black30.font)
//                                                .fontWeight(.bold)
//                                                .foregroundColor(Color.black)
//                                                .padding(.horizontal, 10)
//                                                .padding(.vertical, 10)
//                                                .multilineTextAlignment(.leading)
//                                                .lineLimit(nil) // Allow unlimited lines
//                                                .fixedSize(horizontal: false, vertical: true) // Allow vertical expansion
//
//                                            Text(banner.subtitle)
//                                                .font(TextStyle.Small12.font)
//                                                .foregroundColor(.black)
//                                            //                                                   .padding(.top, 5)
//                                                .padding(.horizontal, 10)
//                                                .multilineTextAlignment(.leading)
//                                                .lineLimit(nil) // Allow unlimited lines
//                                                .fixedSize(horizontal: false, vertical: true) // Allow vertical expansion
//                                            Button(action: {
//                                                // Open the URL when the button is clicked
//                                                if let url = URL(string: banner.buttonActionURL) {
//                                                    UIApplication.shared.open(url)
//                                                }
//                                            }) {
//                                                Text(banner.buttonText)
//                                                    .font(.custom("Montserrat", size: 9)) // Set the font size and family
//                                                    .fontWeight(.bold) // Set the font weight to bold
//                                                    .foregroundColor(.white) // Set the text color to white
//                                                    .padding(.horizontal, 15) // Add horizontal padding inside the button
//                                                    .padding(.vertical, 8) // Add vertical padding to make the button compact
//                                                    .background(Color(red: 0.698, green: 0.318, blue: 0.231)) // Set background color (brown)
//                                                    .cornerRadius(35) // Make the corners rounded
//                                                    .frame(width: 120, height: 40) // Set a fixed width and height to make the button small
//                                            }
//                                            .padding(.top, 5)
//
//                                            //                                           .padding(.top, 5)
//
//                                            Spacer()
//                                        }
//                                        .frame(width: geometry.size.width * 0.6) // 70% width
//                                        //                                       .padding(10)
//
//                                        // Right part: Product image (30% width)
//                                        //                                        Image(banner.ProductimageName)
//                                        //                                            .resizable()
//                                        //                                            .scaledToFit()
//                                        //                                            .frame(width: geometry.size.width * 0.35, height: geometry.size.height * 0.90)
//                                        //                                            .clipShape(Rectangle())
//                                    }
//                                }
//
//                                .frame(height: 210) // Set height for the entire banner
//                            }
//
//                        }
//                        .padding(.horizontal , 10)
//                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
//                        //                       .padding(.horizontal, 5)
//                        .frame(height: 210)
//                        .edgesIgnoringSafeArea(.top)
//



















//                    GeometryReader { geometry in
//                        TabView {
//                            // Loop through the banners
//                            ForEach(viewModel.banners, id: \.imageName) { banner in
//                                GeometryReader { geometry in
//
//                                    ZStack {
//                                        // Background image (main banner image)
//                                        Image(banner.imageName) // Your image name here
//                                            .resizable()
//                                            .scaledToFill()
//                                            .frame(width: geometry.size.width, height: geometry.size.height) // Adjust to take full height
//                                            .cornerRadius(10)
//                                        //  .background(Color.black)
//                                            .clipShape(Rectangle())
//
//
//                                        HStack(spacing: 0) {
//                                            // Left part: Text and Button (60% width)
//                                            VStack(alignment: .leading, spacing: 10) {
//                                                Text(banner.title)
//                                                    .font(TextStyle.Small12.font)
//                                                    .fontWeight(TextStyle.Small15.weight)
//                                                    .foregroundColor(Color.black)
//                                                    .padding(.trailing, geometry.size.height * 1 )
//                                                    .padding(.top, geometry.size.height * 0.15)
//                                                    .multilineTextAlignment(.leading)
//                                                    .padding(.leading , geometry.size.width * 0.05)
//                                                Text(banner.subtitle)
//                                                    .font(.system(size: 10))
//                                                    .foregroundColor(.black)
//                                                    .padding(.top, geometry.size.height * 0.0)
//                                                    .padding(.trailing, geometry.size.height * 1)
//                                                    .padding(.leading , geometry.size.width * 0.05)
//
//                                                Button(action: {
//                                                    // Open the URL when the button is clicked
//                                                    if let url = URL(string: banner.buttonActionURL) {
//                                                        UIApplication.shared.open(url)
//                                                    }
//                                                }) {
//                                                    Text(banner.buttonText)
//                                                        .font(.system(size: 9, weight: .bold))
//                                                        .foregroundColor(.white)
//                                                        .padding(.horizontal, 15)
//                                                        .padding(.vertical, 8)
//                                                        .background(Color.black) // Button color
//                                                        .cornerRadius(35)
//
//                                                }
//                                                .padding(.top, 5)
//                                                .padding(.leading , geometry.size.width * 0.05)
//                                                //                                                .padding(.trailing, geometry.size.height * 0.1)
//                                                Spacer()
//                                            }
//
//
//
//                                        }
//                                    }
//                                }
//                                .frame(height: geometry.size.height) // Set dynamic height for the entire banner
//                                //                                .background(Color.red) // Set background color
//                            }
//                        }
//                    }
//                    .padding(5)
//                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//                    .frame(height: screenHeight * 0.26) // Adjust overall frame size of the TabView
//                    .edgesIgnoringSafeArea(.top) // Ensure it ignores top safe area to use full screen
//struct BannerView: View {
//    @ObservedObject var viewModel = BannerViewModel()
//
//    let screenHeight = UIScreen.main.bounds.height
//    let screenWidth = UIScreen.main.bounds.width
//    @State private var currentPage = 0 // To track the current page
//
//    var body: some View {
//        VStack {
//            TabView(selection: $currentPage) {
//                // Loop through the banners
//                ForEach(viewModel.banners, id: \.imageName) { banner in
//                    ZStack (alignment: .leading){
//                        Image(banner.imageName)
//                            .resizable()
////                            .scaledToFill()
//                            .frame(maxWidth: .infinity, maxHeight: .infinity)
//                            .cornerRadius(10)
//                            .clipShape(Rectangle())
//
//                        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
//                            MyMontserratText(text: banner.title, fontSize: screenWidth * 0.05, fontWeight: .bold)
//                            MyMontserratText(text: banner.subtitle, fontSize: screenWidth * 0.035, fontWeight: .medium)
//
//                            Button(action: {
//                                if let url = URL(string: banner.buttonActionURL) {
//                                    UIApplication.shared.open(url)
//                                }
//                            }) {
//                                MyMontserratText(text: banner.buttonText, fontSize: screenWidth * 0.03, color: .white, fontWeight: .bold)
//                                    .padding(.horizontal, 15)
//                                    .padding(.vertical, 8)
//                                    .background(AppColors.primary)
//                                    .cornerRadius(35)
//                            }
//                        }
//                        .frame(width: screenWidth * 0.5)
//                        .padding(.horizontal, screenWidth * 0.05)
//                    }
////                    .frame(height: screenHeight * 0.24)
//                    .tag(viewModel.banners.firstIndex(where: { $0.imageName == banner.imageName }) ?? 0)
//
//                }
//            }
//            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//            .frame(height: screenHeight * 0.25)
//            .edgesIgnoringSafeArea(.top)
//
//            // Bottom Indicator
//            // Bottom Indicator
//            HStack(spacing: 5) {
//                ForEach(0..<viewModel.banners.count, id: \.self) { index in
//                    Capsule() // Use Capsule for a more elongated shape
//                        .fill(index == currentPage ? Color.black : Color.gray)
//                        .frame(width: index == currentPage ? 20 : 8, height: 8) // Adjust width for the selected circle
//                }
//            }
//            .padding(.bottom, 10)
//
//        }
//    }
//}
//struct BannerView: View {
//    // 1. Remove the ViewModel and accept a banners array
//    let banners: [Banner1]
//
//    let screenHeight = UIScreen.main.bounds.height
//    let screenWidth = UIScreen.main.bounds.width
//    @State private var currentPage = 0
//
//    var body: some View {
//        VStack {
//            TabView(selection: $currentPage) {
//                // 2. Loop through the passed-in banners array
//                ForEach(banners.indices, id: \.self) { index in
//                    let banner = banners[index]
//                    ZStack(alignment: .leading) {
//                        // 3. Use AsyncImage to load the image from the URL
//                        AsyncImage(url: URL(string: banner.image)) { image in
//                            image
//                                .resizable()
//                                .aspectRatio(contentMode: .fill)
//                        } placeholder: {
//                            // Optional: Show a placeholder while the image loads
//                            Rectangle().fill(Color.gray.opacity(0.3))
//                        }
//                        .frame(maxWidth: .infinity, maxHeight: .infinity)
//                        .cornerRadius(10)
//                        .clipShape(Rectangle())
//
//                        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
//                            MyMontserratText(text: banner.title, fontSize: screenWidth * 0.05, fontWeight: .bold)
//                            MyMontserratText(text: banner.subtitle, fontSize: screenWidth * 0.035, fontWeight: .medium)
//
//                            // 4. NOTE: Your Banner1 model doesn't have button text or a URL.
//                            // You will need to add this data to your model or handle the action differently.
//                            Button(action: {
//                                // Example action: use the subcategoriesId or type
//                                print("Banner tapped! Navigating to subcategory: \(banner.subcategoriesId)")
//                            }) {
//                                MyMontserratText(text: "Shop Now", fontSize: screenWidth * 0.03, color: .white, fontWeight: .bold)
//                                    .padding(.horizontal, 15)
//                                    .padding(.vertical, 8)
//                                    .background(AppColors.primary)
//                                    .cornerRadius(35)
//                            }
//                        }
//                        .frame(width: screenWidth * 0.5)
//                        .padding(.horizontal, screenWidth * 0.05)
//                    }
//                    .tag(index)
//                }
//            }
//            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//            .frame(height: screenHeight * 0.25)
//
//            // Bottom Indicator
//            HStack(spacing: 5) {
//                ForEach(0..<banners.count, id: \.self) { index in
//                    Capsule()
//                        .fill(index == currentPage ? Color.black : Color.gray)
//                        .frame(width: index == currentPage ? 30 : 10, height: 5)
//                        .animation(.easeInOut, value: currentPage)
//                }
//            }
//            .padding(.bottom, 10)
//        }
//    }
//}
//struct BannerView: View {
//    @ObservedObject var viewModel = BannerViewModel()
//
//    let screenHeight = UIScreen.main.bounds.height
//    let screenWidth = UIScreen.main.bounds.width
//    @State private var currentPage = 0 // To track the current page
//
//    var body: some View {
//        VStack {
//            TabView(selection: $currentPage) {
//                // Loop through the banners
//                ForEach(viewModel.banners.indices, id: \.self) { index in
//                    ZStack (alignment: .leading){
//                        Image(viewModel.banners[index].imageName)
//                            .resizable()
//                            .frame(maxWidth: .infinity, maxHeight: .infinity)
//                            .cornerRadius(10)
//                            .clipShape(Rectangle())
//
//                        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
//                            MyMontserratText(text: viewModel.banners[index].title, fontSize: screenWidth * 0.05, fontWeight: .bold)
//                            MyMontserratText(text: viewModel.banners[index].subtitle, fontSize: screenWidth * 0.035, fontWeight: .medium)
//
//                            Button(action: {
//                                if let url = URL(string: viewModel.banners[index].buttonActionURL) {
//                                    UIApplication.shared.open(url)
//                                }
//                            }) {
//                                MyMontserratText(text: viewModel.banners[index].buttonText, fontSize: screenWidth * 0.03, color: .white, fontWeight: .bold)
//                                    .padding(.horizontal, 15)
//                                    .padding(.vertical, 8)
//                                    .background(AppColors.primary)
//                                    .cornerRadius(35)
//                            }
//                        }
//                        .frame(width: screenWidth * 0.5)
//                        .padding(.horizontal, screenWidth * 0.05)
//                    }
//                    .tag(index) // Assign the tag based on the index to bind to currentPage
//                }
//            }
//            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
//            .frame(height: screenHeight * 0.25)
//            .edgesIgnoringSafeArea(.top)
//
//            // Bottom Indicator
//            HStack(spacing: 5) {
//                ForEach(0..<viewModel.banners.count, id: \.self) { index in
//                    Capsule() // Use Capsule for a more elongated shape
//                        .fill(index == currentPage ? Color.black : Color.gray)
//                        .frame(width: index == currentPage ? 30 : 10, height: 5) // Adjust width for the selected circle
//                }
//            }
//            .padding(.bottom, 10)
//        }
//    }
//}
//
//    @EnvironmentObject var router: AppRouter
//    var body: some View {
//        HeadingWithSeeAll(
//            headingText: TextUtils.HomeViewText.categories,
//            seeAllAction: {
//
//                selectedTab = 1
//
// }
//        )
//
//        ScrollView(.horizontal, showsIndicators: false) {
//            HStack(spacing: 20) {
//                ForEach(categories) { category in
//
//
//                    CategoryItem(category: category) {
//
//                        router.navigate(to: .categoryDetailview(category: nil))
////                        print("\(category.name) tapped!")
//                    }
//                }
//            }
//            .padding(.horizontal, 15)
//        }
//    }
//}
