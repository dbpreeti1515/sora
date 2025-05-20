
import SwiftUI

// Bottom Navigation Bar

struct BottomNavBar: View {
    @State private var selectedTab = 0 // Track the selected tab

    var body: some View {
        VStack {
            Spacer() // Push content to the top
            TabView(selection: $selectedTab) {
                // Home Tab
                HomeView()
                    .tabItem {
                        Image(systemName: "house.fill") // Icon for Home
                        Text("Home")
                    }
                    .tag(0)
                    .padding(.top, 5)
                    .cornerRadius(10)
                    .padding(.top, -10)
               
                CartView()
                .tabItem {
                    Image(systemName: "cart.fill") // Icon for Cart
                    Text("Cart")
                }
                .tag(1)
                .padding(.top, 5)
                .cornerRadius(10)
                .padding(.top, -10)

                
                
                CategoryView()
                    .tabItem {
                        Image(systemName: "tag") // Icon for Categories
                        Text("Categories")
                    }
                    .tag(1)
                    .padding(.top, 5)
                    .cornerRadius(10)
                    .padding(.top, -10)

                // Favorites Tab
                ContactDetailsView()
                .tabItem {
                    Image(systemName: "heart.fill") // Icon for Favorites
                    Text("Favorites")
                }
                .tag(2)
                .padding(.top, 5)
                .cornerRadius(10)
                .padding(.top, -10)

                // Profile Tab
                VStack {
                    Text("Profile View")
                }
                .tabItem {
                    Image(systemName: "person.fill") // Icon for Profile
                    Text("Profile")
                }
                .tag(3)
                .padding(.top, 5)
                .background(selectedTab == 3 ? Color.brown : Color.clear)
                .cornerRadius(10)
                .padding(.top, -10)
            }
            
//            .accentColor(Color.white) // Icon color when selected
//            .background(Color.white) // Background color of the TabView
            .edgesIgnoringSafeArea(.bottom) // To ensure the tab bar stays at the bottom
        }
    }
}
