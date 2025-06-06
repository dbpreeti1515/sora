import SwiftUI

// Your Banner Model
struct Banner {
    let title: String
    let subtitle: String
    let buttonText: String
    let imageName: String
    //    let ProductimageName: String
    let buttonActionURL: String
}

// BannerViewModel for managing the banner data
class BannerViewModel: ObservableObject {
    @Published var banners: [Banner] = [
        Banner(title: "Effortless Style, Timeless Elegance",
               subtitle: "Limited Time Sale! Get up to 30% off on selected items.",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.card1,
               //               ProductimageName: ImageUtils.HomeViewImages.child, // Your product image name here
               buttonActionURL: "https://www.example.com"),
        
        Banner(title: "Effortless Style, Timeless Elegance",
               subtitle: "Limited Time Sale! Get up to 30% off on selected items.",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.card2,
               //               ProductimageName: ImageUtils.HomeViewImages.child, // Another image name here
               buttonActionURL: "https://www.example.com"),
        
        Banner(title: "Amazing Deals on Shoes",
               subtitle: "Get up to 40% off on your favorite footwear.",
               buttonText: "Explore Now",
               imageName: ImageUtils.HomeViewImages.card3,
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
        
        //        Banner(title: "Amazing Deals ",
        //                      subtitle: "Get up to 40% off",
        //                      buttonText: "Shop Now",
        //                      imageName: ImageUtils.HomeViewImages.banner,
        //               ProductimageName: ImageUtils.HomeViewImages.child, // Another image name here
        //                      buttonActionURL: "https://www.example.com")
        
    ]
    
}

// HomeView - Main View
struct HomeView: View {
    // Observed object to observe BannerViewModel
    @ObservedObject var viewModel = BannerViewModel()
    @ObservedObject var caroselViewModel = CaroselViewModel() // Corrected initialization here
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
    @State private var selectedTab = 1
    @State private var isPushed = false
  
    var body: some View {
        GeometryReader { geometry in

            NavigationView{
                ScrollView {
                 
                    VStack(spacing: 0) {
                        CustomAppBar(
                            logoImage: "AppLogo", // Replace with your logo image name
                            notificationAction: {
                                // Action when the bell icon is clicked
                                print("Notification clicked")
                            },
                            searchAction: {
                                // Action when the search icon is clicked
                                print("Search clicked")
                            }
                            
                        ).padding(10)
                        
                        GeometryReader { geometry in
                            TabView {
                                // Loop through the banners
                                ForEach(viewModel.banners, id: \.imageName) { banner in
                                    GeometryReader { geometry in
                                        ZStack {
                                            // Background image (main banner image)
                                            Image(banner.imageName) // Your image name here
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: geometry.size.width, height: geometry.size.height) // Adjust to take full height
                                                .cornerRadius(10)
                                            //  .background(Color.black)
                                                .clipShape(Rectangle())
                                            
                                            
                                            HStack(spacing: 0) {
                                                // Left part: Text and Button (60% width)
                                                VStack(alignment: .leading, spacing: 10) {
                                                    Text(banner.title)
                                                        .font(TextStyle.Small12.font)
                                                        .fontWeight(TextStyle.Small15.weight)
                                                        .foregroundColor(Color.black)
                                                        .padding(.trailing, geometry.size.height * 1 )
                                                        .padding(.top, geometry.size.height * 0.15)
                                                        .multilineTextAlignment(.leading)
                                                        .padding(.leading , geometry.size.width * 0.05)
                                                    Text(banner.subtitle)
                                                        .font(.system(size: 10))
                                                        .foregroundColor(.black)
                                                        .padding(.top, geometry.size.height * 0.0)
                                                        .padding(.trailing, geometry.size.height * 1)
                                                        .padding(.leading , geometry.size.width * 0.05)
                                                    
                                                    Button(action: {
                                                        // Open the URL when the button is clicked
                                                        if let url = URL(string: banner.buttonActionURL) {
                                                            UIApplication.shared.open(url)
                                                        }
                                                    }) {
                                                        Text(banner.buttonText)
                                                            .font(.system(size: 9, weight: .bold))
                                                            .foregroundColor(.white)
                                                            .padding(.horizontal, 15)
                                                            .padding(.vertical, 8)
                                                            .background(Color.black) // Button color
                                                            .cornerRadius(35)

                                                    }
                                                    .padding(.top, 5)
                                                    .padding(.leading , geometry.size.width * 0.05)
                                                    //                                                .padding(.trailing, geometry.size.height * 0.1)
                                                    Spacer()
                                                }
                                                
                                                
                                                
                                            }
                                        }
                                    }
                                    .frame(height: geometry.size.height) // Set dynamic height for the entire banner
                                    //                                .background(Color.red) // Set background color
                                }
                            }
                        }
                        .padding(5)
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                        .frame(height: geometry.size.height * 0.26) // Adjust overall frame size of the TabView
                        .edgesIgnoringSafeArea(.top) // Ensure it ignores top safe area to use full screen
                        
                        
                        // Home screen content
                        
                        VStack(alignment: .leading) {
                            //Spacer(minLength: 16)
                            HStack {
                                Text(TextUtils.HomeViewText.categories)
                                    .font(TextStyle.Small18.font)
                                    .foregroundColor(TextStyle.Small18.color)
                                
                                Spacer()
                                
                                Text(TextUtils.HomeViewText.seeAll)
                                    .font(TextStyle.Small10.font)
                                    .foregroundColor(TextStyle.Small10.color)
                                    .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                    .kerning(TextStyle.Small10.letterSpacing)
                                    .opacity(0.5)
                                    .onTapGesture(count: 1, perform: {
                                       // CategoryView()
                                    })
                                // letter spacing
                            }
                            
                            .padding(.horizontal, 16)
                         
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 20) {
                                    ForEach(categories) { category in
                                        // Pass the action closure to the CategoryItem
                                        CategoryItem(category: category) {
                                            // Perform a specific action when a category is tapped
                                            print("\(category.name) tapped!")
                                            // You can add more custom actions here
                                        }
                                    }
                                }
                                .padding(.horizontal, 15)
                            }
                            
                            Spacer(minLength: 30)
                            HStack {
                                Text(TextUtils.HomeViewText.newarrival)
                                    .font(TextStyle.Small18.font)
                                    .foregroundColor(TextStyle.Small18.color)
                                
                                
                                Spacer()
                                
                                Text(TextUtils.HomeViewText.seeAll)
                                    .font(TextStyle.Small10.font)
                                    .foregroundColor(TextStyle.Small10.color)
                                    .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                    .kerning(TextStyle.Small10.letterSpacing)      // letter spacing
                            } .padding(.horizontal, 15)
                            Spacer(minLength: 20)
                        }
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(products) { product in
                                    NewArrivalItem(product: product) {
                                        // Handle "Add to Cart" action here
                                        print("\(product.name) added to cart")
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                            
                        }
                        Spacer(minLength: 30)
                        
                        HStack {
                            Text(TextUtils.HomeViewText.clothings)
                                .font(TextStyle.Small18.font)
                                .foregroundColor(TextStyle.Small18.color)
                            
                            Spacer()
                            
                            Text(TextUtils.HomeViewText.seeAll)
                                .font(TextStyle.Small10.font)
                                .foregroundColor(TextStyle.Small10.color)
                                .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                .kerning(TextStyle.Small10.letterSpacing)      // letter spacing
                        }
                        .padding(.horizontal, 15)
                        Spacer(minLength: 20)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(cloth) { clothItem in // Corrected this part
                                    ClothItem(cloth: clothItem) { // Corrected this part
                                        // Handle "Add to Cart" action here
                                        print("\(clothItem.name) added to cart")
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                        }
                        Spacer(minLength: 30)
                        // Carousel using TabView
                        TabView {
                            // Loop through the banners from the viewModel
                            ForEach(caroselViewModel.banners, id: \.imageName) { banner in
                                GeometryReader { geometry in
                                    Image(banner.imageName) // Your image name here
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 190) // Adjust the height as needed
                                        .cornerRadius(10)
                                        .clipShape(Rectangle())
                                    HStack(spacing: 0) {
                                        // Left part: Text and Button (70% width)
                                        VStack(alignment: .leading,spacing: 0) {
                                            Spacer(minLength: 2)
                                            
                                            Text(banner.title)
                                                .font(TextStyle.black30.font)
                                                .fontWeight(.bold)
                                                .foregroundColor(Color.black)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 10)
                                                .multilineTextAlignment(.leading)
                                                .lineLimit(nil) // Allow unlimited lines
                                                .fixedSize(horizontal: false, vertical: true) // Allow vertical expansion
                                            
                                            Text(banner.subtitle)
                                                .font(TextStyle.Small12.font)
                                                .foregroundColor(.black)
                                            //                                                   .padding(.top, 5)
                                                .padding(.horizontal, 10)
                                                .multilineTextAlignment(.leading)
                                                .lineLimit(nil) // Allow unlimited lines
                                                .fixedSize(horizontal: false, vertical: true) // Allow vertical expansion
                                            Button(action: {
                                                // Open the URL when the button is clicked
                                                if let url = URL(string: banner.buttonActionURL) {
                                                    UIApplication.shared.open(url)
                                                }
                                            }) {
                                                Text(banner.buttonText)
                                                    .font(.custom("Montserrat", size: 9)) // Set the font size and family
                                                    .fontWeight(.bold) // Set the font weight to bold
                                                    .foregroundColor(.white) // Set the text color to white
                                                    .padding(.horizontal, 15) // Add horizontal padding inside the button
                                                    .padding(.vertical, 8) // Add vertical padding to make the button compact
                                                    .background(Color(red: 0.698, green: 0.318, blue: 0.231)) // Set background color (brown)
                                                    .cornerRadius(35) // Make the corners rounded
                                                    .frame(width: 120, height: 40) // Set a fixed width and height to make the button small
                                            }
                                            .padding(.top, 5)
                                            
                                            //                                           .padding(.top, 5)
                                            
                                            Spacer()
                                        }
                                        .frame(width: geometry.size.width * 0.6) // 70% width
                                        //                                       .padding(10)
                                        
                                        // Right part: Product image (30% width)
                                        //                                        Image(banner.ProductimageName)
                                        //                                            .resizable()
                                        //                                            .scaledToFit()
                                        //                                            .frame(width: geometry.size.width * 0.35, height: geometry.size.height * 0.90)
                                        //                                            .clipShape(Rectangle())
                                    }
                                }
                                
                                .frame(height: 210) // Set height for the entire banner
                            }
                            
                        }
                        .padding(.horizontal , 10)
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                        //                       .padding(.horizontal, 5)
                        .frame(height: 210)
                        .edgesIgnoringSafeArea(.top)
                        
                        
                        Spacer(minLength: 30)
                        
                        HStack {
                            Text(TextUtils.HomeViewText.towels)
                                .font(TextStyle.Small18.font)
                                .foregroundColor(TextStyle.Small18.color)
                            
                            Spacer()
                            
                            Text(TextUtils.HomeViewText.seeAll)
                                .font(TextStyle.Small10.font)
                                .foregroundColor(TextStyle.Small10.color)
                                .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                .kerning(TextStyle.Small10.letterSpacing)      // letter spacing
                        }
                        .padding(.horizontal, 15)
                        Spacer(minLength: 20)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(towel) { towelItem in // Corrected this part
                                    TowelItem(towel: towelItem) { // Corrected this part
                                        // Handle "Add to Cart" action here
                                        print("\(towelItem.name) added to cart")
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                        }
                        Spacer(minLength: 30)
                        
                        HStack {
                            Text(TextUtils.HomeViewText.soraDeals)
                                .font(TextStyle.Small18.font)
                                .foregroundColor(TextStyle.Small18.color)
                            
                            Spacer()
                            
                            Text(TextUtils.HomeViewText.seeAll)
                                .font(TextStyle.Small10.font)
                                .foregroundColor(TextStyle.Small10.color)
                                .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                .kerning(TextStyle.Small10.letterSpacing)      // letter spacing
                        }
                        .padding(.horizontal, 15)
                        Spacer(minLength: 20)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(cloth) { clothItem in // Corrected this part
                                    ClothItem(cloth: clothItem) { // Corrected this part
                                        // Handle "Add to Cart" action here
                                        print("\(clothItem.name) added to cart")
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                        }
                        Spacer(minLength: 30)
                        
                        HStack {
                            Text(TextUtils.HomeViewText.brands)
                                .font(TextStyle.Small18.font)
                                .foregroundColor(TextStyle.Small18.color)
                            
                            Spacer()
                            
                            Text(TextUtils.HomeViewText.seeAll)
                                .font(TextStyle.Small10.font)
                                .foregroundColor(TextStyle.Small10.color)
                                .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                .kerning(TextStyle.Small10.letterSpacing)      // letter spacing
                        }
                        .padding(.horizontal, 15)
                        Spacer(minLength: 20)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(brands) { brand in
                                    BrandItem(brand: brand) {
                                        // Handle brand item tap
                                        print("\(brand.brand) tapped!")
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                        }
                        Spacer(minLength: 30)
                        
                        HStack {
                            Text(TextUtils.HomeViewText.cupmug)
                                .font(TextStyle.Small18.font)
                                .foregroundColor(TextStyle.Small18.color)
                            
                            Spacer()
                            
                            Text(TextUtils.HomeViewText.seeAll)
                                .font(TextStyle.Small10.font)
                                .foregroundColor(TextStyle.Small10.color)
                                .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                .kerning(TextStyle.Small10.letterSpacing)      // letter spacing
                        }
                        .padding(.horizontal, 15)
                        Spacer(minLength: 20)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(cup) { cupItem in // Corrected this part
                                    CupItem(cup: cupItem) { // Corrected this part
                                        // Handle "Add to Cart" action here
                                        print("\(cupItem.name) added to cart")
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                        }
                        Spacer(minLength: 30)
                        
                        HStack {
                            Text(TextUtils.HomeViewText.discountProduct)
                                .font(TextStyle.Small18.font)
                                .foregroundColor(TextStyle.Small18.color)
                            
                            Spacer()
                            
                            Text(TextUtils.HomeViewText.seeAll)
                                .font(TextStyle.Small10.font)
                                .foregroundColor(TextStyle.Small10.color)
                                .lineSpacing(TextStyle.Small10.lineHeight - 10) // line height adjustment
                                .kerning(TextStyle.Small10.letterSpacing)      // letter spacing
                        }
                        .padding(.horizontal, 15)
                        Spacer(minLength: 20)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(cloth) { clothItem in // Corrected this part
                                    ClothItem(cloth: clothItem) { // Corrected this part
                                        // Handle "Add to Cart" action here
                                        print("\(clothItem.name) added to cart")
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                        }
                        
                    }
                  
                }
                .navigationBarBackButtonHidden(true) // Hide the back button
                .navigationBarHidden(true)
                .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                            Color.clear
                                .frame(height: 0)
                                .background(Color.white)
                        }
                
                .background(Color.white)
                
                
            }
        }
    }
    
    
    // Preview for HomeView
    struct HomeView_Previews: PreviewProvider {
        static var previews: some View {
            HomeView()
        }
//            .navigationBarHidden(true)
    }
//        .navigationBarHidden(true)
}



#Preview {
    HomeView()
}
