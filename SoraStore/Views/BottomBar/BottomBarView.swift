
import SwiftUI
struct BottomNavBar: View {
    @State private var selectedTab: Int = 0 // Initialize with the default tab (e.g., 0 for Home)

    private let w = UIScreen.main.bounds.width
    private let h = UIScreen.main.bounds.height

    let tabs = [
        (selectedIcon: ImageUtils.BottomBarIcons.homeSelected, unselectedIcon: ImageUtils.BottomBarIcons.homeUnselected, title: "Home"),
        (selectedIcon: ImageUtils.BottomBarIcons.categoriesSelected, unselectedIcon: ImageUtils.BottomBarIcons.categoriesUnselected, title: "Categories"),
        (selectedIcon: ImageUtils.BottomBarIcons.cartSelected, unselectedIcon: ImageUtils.BottomBarIcons.cartUnselected, title: "Cart"),
        (selectedIcon: ImageUtils.BottomBarIcons.favoritesSelected, unselectedIcon: ImageUtils.BottomBarIcons.favoritesUnselected, title: "Favorites"),
        (selectedIcon: ImageUtils.BottomBarIcons.profileSelected, unselectedIcon: ImageUtils.BottomBarIcons.profileUnselected, title: "Profile"),
    ]

    var body: some View {
        // Use TabView as the main container for your tab content
        TabView(selection: $selectedTab) {
            // Each content view for a tab
            HomeView(selectedTab: $selectedTab)
                .tabItem { /* This is where the standard TabView items go, but we're making a custom one */ }
                .tag(0) // Assign a tag matching your selectedTab index

            CategoryView()
                .tabItem {
                    
                }
                .tag(1)

            CartView(fromWare: "bottomBar", selectedTab: $selectedTab)
                .tabItem { }
                .tag(2)

            Favorite()
                .tabItem { }
                .tag(3)

            userProfile()
                .tabItem {
                    
                }
                .tag(4)
        }
        // Overlay your custom tab bar on top of the TabView content
        .overlay(alignment: .bottom) {
            HStack {
                ForEach(0..<tabs.count, id: \.self) { i in
                    Spacer()
                    Button {
                        selectedTab = i // This will change the TabView's selection
                    } label: {
                        HStack(spacing: w * 0.015) {
                            // Ensure your image assets are available in your project
                            Image(selectedTab == i ? tabs[i].selectedIcon : tabs[i].unselectedIcon)
                                .renderingMode(.template)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: w * 0.05, height: w * 0.05)
                                .foregroundColor(selectedTab == i ? .white : .gray)
                            if selectedTab == i {
                                MyMontserratText(text:tabs[i].title, fontSize:w*0.035, color:.white, fontWeight:.bold)
                            }
                        }
                        .padding(.vertical, h * 0.012)
                        .padding(.horizontal, w * 0.025)
                        .background(
                            RoundedRectangle(cornerRadius: h * 0.02)
                                .fill(selectedTab == i ? AppColors.primary : Color.clear)
                        )
                    }
                    Spacer()
                }
            }
            .frame(height: h * 0.1)
            .background(Color(UIColor.systemBackground).shadow(radius: 1))
            .edgesIgnoringSafeArea(.bottom) // Only ignore safe area for the custom bar itself
        }
        // TabView's own tab bar is hidden
        .toolbar(.hidden, for: .tabBar)
        .animation(.easeInOut, value: selectedTab)
        .edgesIgnoringSafeArea([.bottom])
 // Animate tab changes
    }
}
//struct BottomNavBar: View {
////    @Binding var selectedTab: Int
//    @State private var selectedTab: Int = 0 // Initialize with the default tab (e.g., 0 for Home)
//
//    private let w = UIScreen.main.bounds.width
//    private let h = UIScreen.main.bounds.height
//
//    let tabs = [
//        (selectedIcon: ImageUtils.BottomBarIcons.homeSelected, unselectedIcon: ImageUtils.BottomBarIcons.homeUnselected, title: "Home"),
//        (selectedIcon: ImageUtils.BottomBarIcons.categoriesSelected, unselectedIcon: ImageUtils.BottomBarIcons.categoriesUnselected, title: "Categories"),
//        (selectedIcon: ImageUtils.BottomBarIcons.cartSelected, unselectedIcon: ImageUtils.BottomBarIcons.cartUnselected, title: "Cart"),
//        (selectedIcon: ImageUtils.BottomBarIcons.favoritesSelected, unselectedIcon: ImageUtils.BottomBarIcons.favoritesUnselected, title: "Favorites"),
//        (selectedIcon: ImageUtils.BottomBarIcons.profileSelected, unselectedIcon: ImageUtils.BottomBarIcons.profileUnselected, title: "Profile"),
//    ]
//
//    var body: some View {
//        VStack(spacing: 0) {
//            Group {
//                         switch selectedTab {
//                         case 0:
//                             AnyView(HomeView(selectedTab: $selectedTab)) // Wrap in AnyView
//                         case 1:
//                             AnyView(CategoryView())  // Wrap in AnyView
//                         case 2:
//                             AnyView(CartView(fromWare: "bottomBar"))  // Wrap in AnyView
//                         case 3:
//                             AnyView(Favorite())  // Wrap in AnyView
//                         case 4:
//                             AnyView(userProfile())  // Wrap in AnyView
//                         default:
//                             AnyView(HomeView(selectedTab: $selectedTab))  // Wrap in AnyView
//                         }
//                     }
////            Group {
////                switch selectedTab {
////                case 0: HomeView( selectedTab: $selectedTab)
////                case 1: CategoryView()
////                case 2: CartView()
////                case 3: Favorite()
////                case 4: userProfile()
////                default: HomeView()
////                }
////            }
//            Spacer()
//
//            HStack {
//                ForEach(0..<tabs.count, id: \.self) { i in
//                    Spacer()
//                    Button {
//                        selectedTab = i
//                    } label: {
//                        HStack(spacing: w * 0.015) {
//                            Image(selectedTab == i ? tabs[i].selectedIcon : tabs[i].unselectedIcon)
//                                .renderingMode(.template)
//                                .resizable()
//                                .aspectRatio(contentMode: .fit)
//                                .frame(width: w * 0.05, height: w * 0.05)
//                                .foregroundColor(selectedTab == i ? .white : .gray)
//                            if selectedTab == i {
//                                MyMontserratText(text:tabs[i].title   ,fontSize:w*0.035,color:.white,fontWeight:.bold)
//                            }
//                        }
//                        .padding(.vertical, h * 0.012)
//                        .padding(.horizontal, w * 0.025)
//                        .background(
//                            RoundedRectangle(cornerRadius: h * 0.02)
//                                .fill(selectedTab == i ? AppColors.primary : Color.clear)
//                        )
//                    }
//                    Spacer()
//                }
//            }
//            .frame(height: h * 0.1)
//            .background(Color(UIColor.systemBackground).shadow(radius: 1))
//        }
//        .edgesIgnoringSafeArea([.bottom, .top])
//        .animation(.easeInOut, value: selectedTab)
//    }
//}




// Bottom Navigation Bar
//struct BottomNavBar: View {
//    @State private var selectedTab = 0
//    let tabs = [
//        (selectedIcon: ImageUtils.BottomBarIcons.homeSelected, unselectedIcon: ImageUtils.BottomBarIcons.homeUnselected, title: "Home"),
//        (selectedIcon: ImageUtils.BottomBarIcons.categoriesSelected, unselectedIcon: ImageUtils.BottomBarIcons.categoriesUnselected, title: "Categories"),
//        (selectedIcon: ImageUtils.BottomBarIcons.cartSelected, unselectedIcon: ImageUtils.BottomBarIcons.cartUnselected, title: "Cart"),
//        (selectedIcon: ImageUtils.BottomBarIcons.favoritesSelected, unselectedIcon: ImageUtils.BottomBarIcons.favoritesUnselected, title: "Favorites"),
//        (selectedIcon: ImageUtils.BottomBarIcons.profileSelected, unselectedIcon: ImageUtils.BottomBarIcons.profileUnselected, title: "Profile"),
//    ]
//
//
//
//    var body: some View {
//        VStack(spacing: 0) {
//            Group {
//                switch selectedTab {
//                case 0: HomeView()
//                case 1: CategoryView()
//                case 2: CartView()
//                case 3: Favorite()
//                case 4: userProfile()
//                default: HomeView()
//                }
//            }
//            Spacer()
//
//            HStack {
//                ForEach(0..<tabs.count, id: \.self) { i in
//                    Spacer()
//                    Button {
//                        selectedTab = i
//                    } label: {
//                        HStack(spacing: 6) {
//                            Image(selectedTab == i ? tabs[i].selectedIcon : tabs[i].unselectedIcon)
//                                                           .renderingMode(.template)
//                                                           .resizable()
//                                                           .aspectRatio(contentMode: .fit)
//                                                           .frame(width: 18, height: 18)
//                                                           .foregroundColor(selectedTab == i ? .white : .gray)
//
//                            if selectedTab == i {
//                                Text(tabs[i].title)
//                                    .foregroundColor(.white)
//                                    .fontWeight(.medium)
//                                    .font(.system(size: 12))
//                                    .transition(.opacity)
//                            }
//                        }
//                        .padding(.vertical, 10)  // Increased vertical padding for height
//                        .padding(.horizontal, 10)
//                        .background(
//                            RoundedRectangle(cornerRadius: 15)
//                                .fill(selectedTab == i ? AppColors.primary : Color.clear)
//                        )
//                    }
//                    Spacer()
//                }
//            }
//            .frame(height: 80) // Set fixed height for the bottom bar
//            .background(Color(UIColor.systemBackground).shadow(radius: 1))
//        }
//        .edgesIgnoringSafeArea(.bottom)
//        .animation(.easeInOut, value: selectedTab)
//    }
//}

//struct BottomNavBar: View {
//    @State private var selectedTab = 0
//
//    init() {
//        let appearance = UITabBarAppearance()
//        appearance.configureWithDefaultBackground()
//
//        let primaryUIColor = UIColor(AppColors.primary)
//
//        appearance.stackedLayoutAppearance.normal.iconColor = primaryUIColor.withAlphaComponent(0.6)
//        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: primaryUIColor.withAlphaComponent(0.6)]
//
//        appearance.stackedLayoutAppearance.selected.iconColor = primaryUIColor
//        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: primaryUIColor]
//
//        UITabBar.appearance().standardAppearance = appearance
//        if #available(iOS 15.0, *) {
//            UITabBar.appearance().scrollEdgeAppearance = appearance
//        }
//    }
//
//    var body: some View {
//        VStack {
//            Spacer()
//            TabView(selection: $selectedTab) {
//                HomeView()
//                    .tabItem {
//                        Image(systemName: "house.fill")
//                        if selectedTab == 0 {
//                            MyMontserratText(text: "Home", color: AppColors.primary)
//                        }
//                    }
//                    .tag(0)
//
//                CartView()
//                    .tabItem {
//                        Image(systemName: "cart.fill")
//                        if selectedTab == 1 {
//                            Text("Cart")
//                        }
//                    }
//                    .tag(1)
//
//                CategoryView()
//                    .tabItem {
//                        Image(systemName: "tag")
//                        if selectedTab == 2 {
//                            Text("Categories")
//                        }
//                    }
//                    .tag(2)
//
//                Favorite()
//                    .tabItem {
//                        Image(systemName: "heart.fill")
//                        if selectedTab == 3 {
//                            Text("Favorites")
//                        }
//                    }
//                    .tag(3)
//
//                userProfile()
//                    .tabItem {
//                        Image(systemName: "person.fill")
//                        if selectedTab == 4 {
//                            Text("Profile")
//                        }
//                    }
//                    .tag(4)
//            }
//            .id(selectedTab)   // Force refresh on tab change
//            .edgesIgnoringSafeArea(.bottom)
//        }
//    }
//}

//#Preview {
//  
//    BottomNavBar(selectedTab: $0)
//}
