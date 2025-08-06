import SwiftUI
struct BottomNavBar: View {
    @State private var selectedTab: Int = 0
    @EnvironmentObject var router: AppRouter
    @StateObject private var localizationManager = LocalizationManager.shared
    @StateObject private var bageValueModel = BottomViewModel.shared
  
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
                            #if os(iOS)
                            let impactMed = UIImpactFeedbackGenerator(style: .medium)
                            impactMed.impactOccurred()
                            #endif
                        } label: {
                            HStack(spacing: w * 0.015) {
                                if i == 2 {
                                    ZStack(alignment: .topTrailing) {
                                        Image(selectedTab == i ? tabs[i].selectedIcon : tabs[i].unselectedIcon)
                                            .renderingMode(.template)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: w * 0.05, height: w * 0.05)
                                            .foregroundColor(selectedTab == i ? .white : .gray)
                                        
                                        if bageValueModel.cartItemCount > 0 {
                                            Text("\(bageValueModel.cartItemCount)")
                                                .font(localizationManager.currentLanguage == "ar"
                                                      ? .custom("Rubik", size: w * 0.0214)
                                                      : .custom("Montserrat", size: w * 0.0214))
                                                .fontWeight(.bold)
                                                .foregroundColor(selectedTab == i ? AppColors.primary : Color.white)
                                                .frame(width: 17, height: 17)
                                                .background(
                                                    Circle().fill(selectedTab == i ? Color.white : AppColors.primary)
                                                )
                                                .overlay(
                                                    Circle()
                                                        .stroke(
                                                            selectedTab == i ? AppColors.primary : Color.white,
                                                            lineWidth: selectedTab == i ? 1 : 0
                                                        )
                                                )
                                                .offset(x: 6, y: -4)
                                        }
                                    }
                                    
                                } else {
                                    Image(selectedTab == i ? tabs[i].selectedIcon : tabs[i].unselectedIcon)
                                        .renderingMode(.template)
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: w * 0.05, height: w * 0.05)
                                        .foregroundColor(selectedTab == i ? .white : .gray)
                                }
                          
                                if selectedTab == i {
//                                    MyMontserratText(text:tabs[i].title, fontSize:w*0.032, color:.white, fontWeight:.bold)
                                    Text(Bundle.localizedString(forKey: tabs[i].title))
            
                                        .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.032): .custom("Montserrat", size: w*0.032))
                                    
                                        .fontWeight(.bold)
                                        .foregroundColor(Color.white)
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
                .padding(.bottom, 12)
                .background(Color.white.shadow(radius: 1))
                .edgesIgnoringSafeArea(.bottom)
            }
            // TabView's own tab bar is hidden
            .toolbar(.visible, for: .tabBar)
            .animation(.easeInOut(duration: 0.25), value: selectedTab)
            .edgesIgnoringSafeArea([.bottom])
        //}
    }
    
    

    @ViewBuilder
    private func HomeTab() -> some View {
      
            HomeView(selectedTab: $selectedTab)
                 .tabItem { EmptyView() }.tag(0)
    }

    @ViewBuilder
    private func CategoryTab() -> some View {
    
            CategoryView()
            .tabItem { EmptyView() }.tag(1)
    }

    @ViewBuilder
    private func CartTab() -> some View {
            CartView(fromWare: "bottomBar", selectedTab: $selectedTab)
                    .tabItem { EmptyView() }.tag(2)
    }

    @ViewBuilder
    private func FavoriteTab() -> some View {
                        Favorite()
                    .tabItem { EmptyView() }.tag(3)
    }

    @ViewBuilder
    private func ProfileTab() -> some View {
        userProfile(selectedTab: $selectedTab)
                       .tabItem { EmptyView() }.tag(4)
    }
}

