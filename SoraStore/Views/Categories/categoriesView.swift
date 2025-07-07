import SwiftUI
// MARK: - Category Data Model
struct Categorys: Identifiable, Hashable {
    let id = UUID() // Unique ID for ForEach
    let name: String
    let icon: String // Assuming this is an image asset name (String)
    let backgroundImage: String // Assuming this is an image asset name (String)
    let accentColor: Color // New property for the accent color
}


extension Color {
    func toHex() -> String {
          let uiColor = UIColor(self)  // Convert Color to UIColor
          let components = uiColor.cgColor.components!
          let red = components[0]
          let green = components[1]
          let blue = components[2]
          
          // Convert to hex
          let r = Int(red * 255)
          let g = Int(green * 255)
          let b = Int(blue * 255)
          
          // Return hex string
          return String(format: "#%02X%02X%02X", r, g, b)
      }
    // Example colors based on the screenshot, adjust to your actual AppColors
     static let primary = Color(red: 0.7, green: 0.4, blue: 0.3) // Example primary color
     static let backgroundLight = Color(red: 0.96, green: 0.96, blue: 0.96) // Light gray background

     // Specific category colors from the screenshot (approximate)
    static let categoryYellow = Color(hex: "#FADA7A")
    static let categoryPurple = Color(hex: "#B7B1F2")
    static let categoryPink = Color(hex: "#FDB7EA")
    static let categoryLightGreen = Color(hex: "#D0E8C5")
    static let categoryLightBlue = Color(hex: "#FFE3E3")
    static let categoryLightGray = Color(hex:"#C6E7FF")
    static let categoryDarkGray = Color(hex: "#EDDFE0")
    static let categoryDarkPurple = Color(hex: "#E5D9F2")
    static let categoryDarkPink = Color(hex: "#E0E5B6")
    static let categoryBrown = Color(hex: "#F7C8E0")
}



struct CategoryView: View {
    // MARK: - Your Categories Array with Colors
    @EnvironmentObject var router: AppRouter
    @State private var showingCategoryDetail: Categorys? = nil
    private let w = UIScreen.main.bounds.width
    var body: some View {
        NavigationView {
            VStack {
                HeaderTitleView(title: "Categories")
                ScrollView {
                    
                    VStack(spacing: 15) {
                        ForEach(categories) { category in
                           
                            Button {
                                router.navigate(to: .categoryDetailview(categorys: category))
                               // CategoryDetailView(categoryName: category.name, colorName:  category.accentColor)
                            
                            }  label: {
                                CategoryCardView(category: category)
                            }
                            
                        }
                        
                    }
                    .padding(.bottom , w * 0.05)
                }
            }
           
            .navigationBarHidden(true)
           // .navigationBarBackButtonHidden(true)
               // .background(ignoresSafeAreaEdges: .top)
               // .navigationTitle("Categories")
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                            Color.clear
                                .frame(height: 0)
                                .background(Color.white)
                        }
                .frame(alignment: .center)

        }
        .navigationBarBackButtonHidden(true)
    
    }
}

struct CategoryCardView: View {
    let category: Categorys
    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width
    
    var body: some View {
        HStack {
            // Category Title
            MyMontserratText(text: category.name,fontSize: screenWidth *  0.054, color: .black, fontWeight: .bold, maxLines: 2).padding(.leading , screenWidth *  0.064)
            

            Spacer() // Pushes content to the sides

            // Icon with Circular Background
            ZStack {
                Image("imgIconBg")
                    .resizable()
                    .scaledToFit()
                    .padding(.bottom, 5)
                    
                    .opacity(0.05)
               
                ZStack {
                    Circle()
                        .fill(Color.white) // Lighter shade for icon background
                        .frame(width: screenWidth * 0.17, height: screenWidth * 0.17) // Size of the circular background

                    Image(category.icon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: screenWidth * 0.0958, height: screenWidth * 0.0958) // Size of the icon
                        .foregroundColor(.white) // Icon color
                }
                .padding(.trailing, -screenWidth * 0.0535) // Padding from the right edge of the card
            }
            
          
        }
        .frame(height: screenWidth * 0.267) // Fixed height for the card
        .background(
            category.accentColor
        )
        .cornerRadius(screenWidth * 0.0535) // Rounded corners for the card
        .padding(.horizontal) // Horizontal padding from the screen edges
       // .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 5) // Subtle shadow
    }
}

// New CategoryDetailView
//struct CategoryDetailView: View {
//    var categoryName: String
//    
//    var body: some View {
//        VStack {
//            Text("Detail View for \(categoryName)")
//                .font(.largeTitle)
//                .padding()
//            
//            // You can add more content for each category's detail here
//        }
//        .navigationTitle(categoryName)
////        .frame(alignment: .center)
//    }
//}

#Preview {
    CategoryView()
}
