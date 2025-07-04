import SwiftUI


struct Review {
    var name: String
    var rating: Int
    var reviewText: String
    var reviewTime: String
}

struct ProductDetailView: View {
    @State private var isFeaturesExpanded = false  // Separate state for Features
    @State private var isProductDetailsExpanded = false  // Separate state for Product Details
    @State private var isSheetPresented = false
    @State private var sheetOffset: CGFloat = UIScreen.main.bounds.height // Initial position off-screen
    @State private var isReviewsExpanded = false
    @State private var selectedSize: String = "12 inches" // Default selection

       let sizes = ["12 inches", "18 inches", "24 inches"]

    var reviews: [Review] = [
        Review(name: "Eleanor Pena", rating: 4, reviewText: "Soft, cute, and perfect for my daughter! She sleeps with it every night, and it still looks brand new after multiple washes.",reviewTime:"3 week ago"),
        Review(name: "Esther Howard", rating: 3, reviewText: "Great quality, my niece loves it! The fabric is super soft, and the stitching is well done—definitely worth it.",reviewTime: "4 week ago"),
        Review(name: "Arlene McCoy", rating: 4, reviewText: "So comfy, I got one for myself too! It adds a nice touch to my sofa and is perfect for lounging.",reviewTime: "5 week ago")
    ]
    
    let features: [String] = [
        "Ultra-soft plush fabric with premium cotton filling",
        "Adorable unicorn design with embroidered details",
        "Lightweight and easy to carry"
    ]
    let productDetails: [String: String] = [
      
        "Product Name": "Soft Plush Unicorn Pillow",
        "Material": "cotton ",
        
    ]
    let images = [ImageUtils.HomeViewImages.toy, ImageUtils.HomeViewImages.toy, ImageUtils.HomeViewImages.toy]
    let categoryBackgroundImage = ImageUtils.HomeViewImages.newarrival1 // The yellow abstract shape
    
    //    var notificationAction: () -> Void
    //    var searchAction: () -> Void
    let productName = "Soft Plush Bear Toy"
    let productDescription = "Soft, cozy, and designed for unicorn lovers, this plush pillow adds comfort and charm to any space..."
    let productPrice = "KD 5.500"
    let productImage = "product_image.jpg" // Your image path
    @Environment(\.presentationMode) var presentationMode // To control the navigation stack and back action
    
    func shareProduct() {
        let productInfo = "\(productName)\n\(productDescription)\nPrice: \(productPrice)"
        let activityViewController = UIActivityViewController(activityItems: [productInfo], applicationActivities: nil)
        
        // Make sure you present this on the main UI thread
        if let rootController = UIApplication.shared.windows.first?.rootViewController {
            rootController.present(activityViewController, animated: true, completion: nil)
        }
    }
    
    
    
    @State private var currentPage = 0 // To track the current page
    
    var body: some View {
        
        GeometryReader { geometry in
            ScrollView {
                
                VStack() {
                    ZStack {
                        Color.white.ignoresSafeArea()
                        
                        // Carousel with teddy image
                        VStack {
                            Spacer(minLength: w * 0.1)
                            TabView(selection: $currentPage){
                                ForEach(images.indices, id: \.self) { index in
                                    ZStack {
                                        
                                        
                                        
                                        // Product image
                                        Image(images[index])
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.6, height: geometry.size.height * 0.4)
                                            .clipShape(RoundedRectangle(cornerRadius: 20))
                                    }
                                    .frame(width: geometry.size.width * 0.8, height: geometry.size.height * 0.5)
                                    //                                    .background(Color.gray)
                                }
                            }
                            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                            .frame(height: geometry.size.height * 0.4)
                            
                            
                            // Pagination dots
                            HStack(spacing: 5) {
                                ForEach(0..<images.count, id: \.self) { index in
                                    Capsule() // Use Capsule for a more elongated shape
                                        .fill(index == currentPage ? AppColors.primary : Color.gray)
                                        .frame(width: index == currentPage ? 30 : 10, height: 5) // Adjust width for the selected circle
                                }
                                
                            }
                            .padding(.bottom, 10)
                            
                            Spacer()
                        }
                        .background(AppColors.cartBgColor)
                        
                        // Top buttons
                        VStack {
                            HStack(alignment: .top) {
                                // Back button
                                BackButton()
                                Spacer()
                                
                                VStack(spacing: 12) {
                                    // Heart button
                                    Button(action: {}) {
                                        Image("heartt")
                                            .resizable() // Make image scalable
                                            .scaledToFit() // Maintain aspect ratio
                                            .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04) // Smaller image size
                                            .padding(10) // Padding around the image
                                            .background(AppColors.primaryLight.opacity(0.5))
                                            .clipShape(Circle())
                                    }
                                    
                                    // Share button
                                    Button(action: {}) {
                                        Image("sharee")
                                            .resizable() // Make image scalable
                                            .scaledToFit() // Maintain aspect ratio
                                            .frame(width: geometry.size.width * 0.07, height: geometry.size.height * 0.05) // Smaller image size
                                            .padding(10) // Padding around the image
                                            .background(AppColors.primaryLight.opacity(0.5))
                                            .clipShape(Circle())
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            
                            .offset(x: 0, y: 0)
                            Spacer()
                        }
                        
                    }
                    .background(AppColors.cartBgColor)
            
                    
                    HStack{
                        VStack(spacing: 10) {
                            // Product Name
                            MyMontserratText(text: "Soft Plush Bear Toy", fontSize: w * 0.05, fontWeight: .bold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // Rating and Stars
                            HStack(spacing: 4) {
                                // Star Rating
                                
                                
                                //                                MyMontserratText(text: "4 Star",fontSize: w*0.04,color: AppColors.brightYellow,fontWeight: .bold)
                                
                                ForEach(0..<5, id: \.self) { index in
                                    Image(systemName: index < 4 ? "star.fill" : "star")
                                        .foregroundColor(AppColors.brightYellow) // Yellow for filled stars, gray for empty
                                        .font(.system(size: w*0.035))
                                }
                                MyMontserratText(text: "4.5",fontSize: w*0.04,color: Color.black.opacity(0.5),fontWeight: .regular)
                                // Rating Text
                                
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // Price Section
                            HStack(spacing: 6) {
                                
                                
                                
                                
                                
                                MyMontserratText(text: "KD 5.500",color: AppColors.text,
                                                 fontWeight: .bold)
                                MyMontserratText(text: "KD6.500",fontSize: w*0.033,color: AppColors.text, fontWeight: .bold) .strikethrough()
                                
                                
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal)
                        Spacer()
                        
                    }
                    .padding(.vertical,10)
                    
                    
                    // Description with toggle
                    ExpandableTextView(
                        text: "Soft, cozy, and designed for unicorn lovers, this plush pillow adds comfort and charm to any space...",
                        lineLimit: 2
                        
                    )
                    .padding(.horizontal)
                    .padding(.bottom,10)
                    
                    
                    
                    //                    MyMontserratText(
                    //                        text: TextUtils.ProductViewText.availableColors,
                    //                        fontWeight: .bold,
                    //                        textAlign: .leading  // Align text to the left
                    //                    )
                    //                    .padding(.horizontal,05)
                    Text(TextUtils.ProductViewText.availableColors)
                        .font(TextStyle.Bold16.font)
                        .foregroundColor(TextStyle.Bold16.color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    HStack(spacing: 12) {
                        ForEach(["teddy1", "teddy2", "teddy3"], id: \.self) { image in
                            Image(image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 80, height: 80) // Size of each container
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 16)) // Rounded corners
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.vertical,5)
                    
                    Text(TextUtils.ProductViewText.availableSize)
                        .font(TextStyle.Bold16.font)
                        .foregroundColor(TextStyle.Bold16.color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top,10)
                    //                        .padding(.horizontal)
                    HStack(spacing: 12) {
                        ForEach(sizes, id: \.self) { size in
                            Text(size)
                                .font(TextStyle.Caption.font)
                                .fontWeight(.bold)
                                
                                .foregroundColor(self.selectedSize == size ? Color.white : TextStyle.Bold16.color)
                                .frame(width: geometry.size.width * 0.25, height: geometry.size.height * 0.05) // Dynamic width and height
                                .background(self.selectedSize == size ? AppColors.primary : Color.white) // Change color on tap
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                                .onTapGesture {
                                    self.selectedSize = size // Update selected size
                                }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
//                    .padding(.horizontal)
                    .padding(.bottom, 10)

                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.bottom,10)
                    
                    Button(action: {
                        print("Add to Cart tapped")
                    }) {
                        Text("Add to Cart")
                            .font(.custom("Montserrat-SemiBold", size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity,maxHeight: geometry.size.height * 8)
                            .padding()
                            .background(AppColors.primary)
                            .cornerRadius(20)
                    }
                    .padding(.horizontal)
                    .padding(.bottom,10)
                  
                   
                    // Features Section
                    VStack{
                        HStack {
                            Text("Features")
                                .font(TextStyle.Bold16.font)
                                .foregroundColor(TextStyle.Bold16.color)
                            
                            Spacer()
                            
                            
                            Image(systemName: isFeaturesExpanded ?  "chevron.up" : "chevron.down")
                                .foregroundColor(AppColors.primary)
                                .rotationEffect(.degrees(isFeaturesExpanded ? 0 : 360))
                                .onTapGesture {
                                    withAnimation {
                                        isFeaturesExpanded.toggle()
                                    }
                                }
                        }
                        .padding(.horizontal)
                        .padding(.vertical,10)
                        
                        
                        if isFeaturesExpanded {
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(features, id: \.self) { feature in
                                    HStack {
                                        Image(ImageUtils.ProductViewImage.check)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                        Text("\(feature)")
                                            .foregroundColor(.gray)
                                             // Feature text
                                    }
                                    .padding(.horizontal)
                                    .padding(.bottom,10)
                                }
                            }
                        }
                    }
//                    .foregroundColor(.black)
//                    .padding(.vertical, 10)
//                    .background(Color.white)
////                    .cornerRadius(12)
//                    .border(Color.black.opacity(0.1))
//                    .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                    // Product Details Section
                    VStack {
                        HStack {
                            Text("Product Details")
                                .font(TextStyle.Bold16.font)
                                .foregroundColor(TextStyle.Bold16.color)
                            
                            Spacer()
                            
                            Image(systemName: isProductDetailsExpanded ? "chevron.up" : "chevron.down")
                                .foregroundColor(AppColors.primary)
                                .rotationEffect(.degrees(isProductDetailsExpanded ? 0 : 360))
                                .onTapGesture {
                                    withAnimation {
                                        isProductDetailsExpanded.toggle()
                                    }
                                }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                        
                        if isProductDetailsExpanded {
                            VStack(alignment: .leading, spacing: 10) {
//                                Divider() // Divider below the heading
//                                    .padding(.horizontal)
//                                    .background(Color.black)
//
                                ForEach(productDetails.keys.sorted(), id: \.self) { key in
                                    VStack {
                                        HStack {
                                            MyMontserratText(text: "\(key):",fontSize:  geometry.size.width * 0.032, color: AppColors.secondaryText)
                                            Spacer()
                                            MyMontserratText(text: productDetails[key] ?? "",fontSize:  geometry.size.width * 0.032, color: .black)
                                            
                                            
                                           
                                        }
                                        .padding(.horizontal)
                                        .padding(.bottom, 10)
//                                        if key != productDetails.keys.sorted().last {
//                                            Divider() // Divider below each key-description pair
//                                                .background(Color.black)
//                                                .padding(.horizontal) // Divider color
//                                        }
                                    }
                                    
                                }
                            }
                            
                        }
                    }
//                    .foregroundColor(.black)
                    .padding(.vertical, 5)
//                    .background(Color.white)
//                    .cornerRadius(12)
//                    .border(Color.black.opacity(0.1))
//                    .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                    
                    //Rating Review
                    
                    
                    VStack {
                        HStack {
                            Text("Rating and Review")
                                .font(TextStyle.Bold16.font)
                                .foregroundColor(TextStyle.Bold16.color)
                            
                            Spacer()
                            
                            Image(systemName: isReviewsExpanded ? "chevron.up" : "chevron.down")
                                .foregroundColor(AppColors.primary)
                                .rotationEffect(.degrees(isReviewsExpanded ? 0 : 360))
                                .onTapGesture {
                                    withAnimation {
                                        isReviewsExpanded.toggle()
                                    }
                                }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                        
                        
                        
                        if (isReviewsExpanded) {
                            VStack(alignment: .leading, spacing: 20) {
//                                Divider()
//                                    .padding(.horizontal)
//                                    .background(Color.black)
                                HStack {
                                            // Display 4 filled stars (this can be modified to any number)
                                            ForEach(0..<4, id: \.self) { _ in
                                                Image(systemName: "star.fill") // All stars will be filled
                                                    .foregroundColor(.yellow)
                                                    .font(.body)
                                            }
                                            
                                    MyMontserratText(text: "4")
                                                                                    .font(.headline)
                                                                                    .foregroundColor(.yellow)
                                    MyMontserratText(text: "(10 Reviews)")
                                                                                    .font(.headline)
                                                                                    .foregroundColor(.yellow)
                                    
                                        } .padding(.horizontal,25)
                                
                                ForEach(reviews, id: \.name) { review in
                                    VStack(alignment: .leading, spacing: 10) {
                                        
                                        HStack {
                                            Text(review.name) // Reviewer name
                                                .font(.subheadline)
                                                .fontWeight(.bold)
                                                .foregroundColor(.black)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .padding(.leading, 25)

                                            Spacer() // Distributes remaining space evenly between the name and the review time

                                            Text(review.reviewTime) // Review time
                                                .font(.subheadline)
                                                .fontWeight(.regular)
                                                .foregroundColor(.gray)
                                                .frame(maxWidth: .infinity, alignment: .trailing)
                                                .padding(.trailing, 25)
                                        }
                                        HStack {
                                       
                                    
                                            ForEach(0..<5, id: \.self) { index in
                                                Image(systemName: index < review.rating ? "star.fill" : "star")
                                                    .foregroundColor(.yellow)
                                                    .font(.body)
                                            }
                                            MyMontserratText(text: "\(review.rating)")
                                                                                            .font(.headline)
                                                                                            .foregroundColor(.yellow)
                                            // Rating count
                                            
                                        }
                                        .padding(.horizontal, 25)
                                        
                                        Text(review.reviewText) // Review text
                                            .font(.body)
                                            .foregroundColor(.gray)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.horizontal, 25)
                                        
                                        // Star Rating System with Count
                                       
                                        
                                      
                                        
                                       
                                    }
                                }
                            }
                        }
                        
                        
                    }
                    
                    
//                    .foregroundColor(.black)
                    .padding(.bottom, 10)
//                    .background(Color.white)
//                    .cornerRadius(12)
//                    .border(Color.black.opacity(0.1))
//                    .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                    
                    HStack {
                        Text(TextUtils.HomeViewText.newarrival)
                            .font(TextStyle.Bold16.font)
                            .foregroundColor(TextStyle.Bold16.color)
                        
                        Spacer()
                        
                        Text(TextUtils.HomeViewText.seeAll)
                            .font(TextStyle.small14.font)
                            .foregroundColor(AppColors.primary)
                            
                        
                        // letter spacing
                    }
                    .padding(.horizontal)
                    //                    .padding(.horizontal, 15)
                    //                    Spacer(minLength: 20)
                    
                    DiscountProductSection(products: cloth)
                    
                  
                }
//                .padding(.horizontal, 0)
                .padding(.top)
                
                
            }
            .navigationBarBackButtonHidden(true)
        }
        .navigationBarBackButtonHidden(true) // Hide the back button
        .navigationBarHidden(true)
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                    Color.clear
                        .frame(height: 0)
                        .background(Color.white)
                }
       // .padding(.horizontal)
        
        
    }
    
}


#Preview {
    ProductDetailView(
        //        notificationAction: { print("Notification icon clicked") },
        //        searchAction: { print("Search icon clicked") }
    )
}
struct ExpandableTextView: View {
    let text: String
    let lineLimit: Int
    
    @State private var expanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(text)
                .font(.custom("Montserrat-Regular", size: 16))
                .foregroundColor(.black.opacity(0.7))
                .lineLimit(expanded ? nil : lineLimit)
                .animation(.easeInOut, value: expanded)
            
            Button(action: {
                expanded.toggle()
            }) {
                Text(expanded ? "Show Less" : "Read More")
                    .font(.custom("Montserrat-SemiBold", size: 14))
                    .foregroundColor(AppColors.primary)
            }
        }
        //            .padding(.horizontal)
    }
}
struct BottomSheetView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 15) { // Added spacing for consistent gap between buttons
                
                // Title for Customer Service
                Text("9am - 11pm Customer Service")
                    .font(TextStyle.Medium20.font)
                    .fontWeight(.bold)
                    .padding(.top, 20)
                
                // WhatsApp Button
                Button(action: {
                    print("Call us on WhatsApp")
                }) {
                    HStack {
                        Image(systemName: "phone.fill")
                            .foregroundColor(.green)
                        Text("Call us on WhatsApp 123456")
                            .font(.body)
                            .foregroundColor(.black)
                    }
                    .padding()
                    .frame(maxWidth: .infinity) // Make the button fill the available width
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 5)
                }
                
                // Phone Button
                Button(action: {
                    print("Call us on phone")
                }) {
                    HStack {
                        Image(systemName: "phone.fill")
                            .foregroundColor(.blue)
                        Text("Call us on phone 123456")
                            .font(.body)
                            .foregroundColor(.black)
                    }
                    .padding()
                    .frame(maxWidth: .infinity) // Ensure uniform width
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 5)
                }
                
                // Email Button
                Button(action: {
                    print("Contact us via email")
                }) {
                    HStack {
                        Image(systemName: "envelope.fill")
                            .foregroundColor(.purple)
                        Text("Contact us on mail abc@.com")
                            .font(.body)
                            .foregroundColor(.black)
                    }
                    .padding()
                    .frame(maxWidth: .infinity) // Ensure uniform width
                    .background(Color.white)
                    .cornerRadius(10)
                    .shadow(radius: 5)
                }
                
                Spacer()
            }
            .padding()
            //            .frame(height: geometry.size.height * 0.4) // Set the sheet height to 40% of the screen height
            .background(Color.white)
            
        }
    }
}

struct DiscountProductSection: View {
    
    var products: [Product]
    @EnvironmentObject var router: AppRouter
    var body: some View {
        VStack {
            
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(products) { product in
                        
                        
                        
                        NavigationLink {
                            ProductDetailView()
                        }label:{
                            ProductCard1(
                                product: product,
                                onHeartTap: { print("Added to favorites") },
                                onCartTap: { print("Added to cart") }
                            )
                        }
                        
                    }
                }
                .padding(.horizontal, UIScreen.main.bounds.width * 0.05)
            }
        }
    }
}
