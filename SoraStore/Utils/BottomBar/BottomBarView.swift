import SwiftUI
struct BottomNavBar: View {
    @State private var selectedTab: Int = 0
    @EnvironmentObject var router: AppRouter

    private let w = UIScreen.main.bounds.width
    private let h = UIScreen.main.bounds.height

    let tabs = [
        (selectedIcon: ImageUtils.BottomBarIcons.homeSelected, unselectedIcon: ImageUtils.BottomBarIcons.homeUnselected, title: "Home"),
        (selectedIcon: ImageUtils.BottomBarIcons.categoriesSelected, unselectedIcon: ImageUtils.BottomBarIcons.categoriesUnselected, title: "Categories"),
        (selectedIcon: ImageUtils.BottomBarIcons.cartSelected, unselectedIcon: ImageUtils.BottomBarIcons.cartUnselected, title: "Cart"),
        (selectedIcon: ImageUtils.BottomBarIcons.favoritesSelected, unselectedIcon: ImageUtils.BottomBarIcons.favoritesUnselected, title: "Favorite"),
        (selectedIcon: ImageUtils.BottomBarIcons.profileSelected, unselectedIcon: ImageUtils.BottomBarIcons.profileUnselected, title: "Settings"),
    ]

    var body: some View {
        // Wrap the entire TabView in a single NavigationStack to keep navigation consistent across tabs
        // NavigationStack(path: $router.path) {
            TabView(selection: $selectedTab) {
                // Home Tab Content
                HomeTab()

                // Categories Tab Content
                CategoryTab()

                // Cart Tab Content
                CartTab()

                // Favorite Tab Content
                FavoriteTab()

                // Profile/Settings Tab Content
                ProfileTab()
            }
            // Custom bottom navigation bar overlay
            .preferredColorScheme(.light)
            .overlay(alignment: .bottom) {
                HStack {
                    ForEach(0..<tabs.count, id: \.self) { i in
                        Spacer()
                        Button {
                            selectedTab = i // Switch to selected tab
                        } label: {
                            HStack(spacing: w * 0.015) {
                                Image(selectedTab == i ? tabs[i].selectedIcon : tabs[i].unselectedIcon)
                                    .renderingMode(.template)
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: w * 0.05, height: w * 0.05)
                                    .foregroundColor(selectedTab == i ? .white : .gray)
                                if selectedTab == i {
                                    MyMontserratText(text:tabs[i].title, fontSize:w*0.032, color:.white, fontWeight:.bold)
                                }
                            }
                            .padding(.vertical, h * 0.012)
                            .padding(.horizontal, w * 0.025)
                            .background(
                                RoundedRectangle(cornerRadius: h * 0.01)
                                    .fill(selectedTab == i ? Color(hex: SessionManager.shared.tabBarViewColor ?? "#8A4C3D") : Color.clear)
                            )
                        }
                        Spacer()
                    }
                }
                .frame(height: h * 0.1)
                .background(Color(UIColor.systemBackground).shadow(radius: 1))
                .edgesIgnoringSafeArea(.bottom)
            }
            // TabView's own tab bar is hidden
            .toolbar(.visible, for: .tabBar)
            .animation(.easeInOut, value: selectedTab)
            .edgesIgnoringSafeArea([.bottom])
       }

    
    

    @ViewBuilder
    private func HomeTab() -> some View {
        NavigationStack(path: $router.path) {
            HomeView(selectedTab: $selectedTab)
                         .navigationDestination(for: AppRoute.self) { route in
                             router.view(for: route)
                         }
                 }
                 .tabItem { EmptyView() }.tag(0)
    }

    @ViewBuilder
    private func CategoryTab() -> some View {
        NavigationStack(path: $router.path) {
            CategoryView()
                .navigationDestination(for: AppRoute.self) { route in
                    router.view(for: route)
                }
        }
        .tabItem { EmptyView() }.tag(1)
    }

    @ViewBuilder
    private func CartTab() -> some View {
        NavigationStack(path: $router.path) {
            CartView(fromWare: "bottomBar", selectedTab: $selectedTab)
                            .navigationDestination(for: AppRoute.self) { route in
                                router.view(for: route)
                            }
                    }
                    .tabItem { EmptyView() }.tag(2)
    }

    @ViewBuilder
    private func FavoriteTab() -> some View {
        NavigationStack(path: $router.path) {
                        Favorite()
                            .navigationDestination(for: AppRoute.self) { route in
                                router.view(for: route)
                            }
                    }
                    .tabItem { EmptyView() }.tag(3)
    }

    @ViewBuilder
    private func ProfileTab() -> some View {
        NavigationStack(path: $router.path) {
                        userProfile()
                            .navigationDestination(for: AppRoute.self) { route in
                                router.view(for: route)
                            }
                    }
                    .tabItem { EmptyView() }.tag(4)
    }
}

