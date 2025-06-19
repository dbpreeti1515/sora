import SwiftUI


struct Review {
    var name: String
    var rating: Int
    var reviewText: String
}

struct ProductDetailView: View {
    @State private var isFeaturesExpanded = false  // Separate state for Features
    @State private var isProductDetailsExpanded = false  // Separate state for Product Details
    @State private var isSheetPresented = false
    @State private var sheetOffset: CGFloat = UIScreen.main.bounds.height // Initial position off-screen
    @State private var isReviewsExpanded = false
    var reviews: [Review] = [
        Review(name: "Eleanor Pena", rating: 4, reviewText: "Soft, cute, and perfect for my daughter! She sleeps with it every night, and it still looks brand new after multiple washes."),
        Review(name: "Esther Howard", rating: 3, reviewText: "Great quality, my niece loves it! The fabric is super soft, and the stitching is well done—definitely worth it."),
        Review(name: "Arlene McCoy", rating: 4, reviewText: "So comfy, I got one for myself too! It adds a nice touch to my sofa and is perfect for lounging.")
    ]
    
    let features: [String] = [
        "Ultra-soft plush fabric with premium cotton filling",
        "Adorable unicorn design with embroidered details",
        "Lightweight and easy to carry"
    ]
    let productDetails: [String: String] = [
        "Brand": "DreamCuddle",
        "Product Name": "Soft Plush Unicorn Pillow",
        "Material": "Ultra-soft plush fabric with premium cotton filling",
        "Shape": "Unicorn design with embroidered details",
        "Usage": "Sleeping, lounging, décor, travel"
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
                VStack(alignment: .leading, spacing: 15) {
                    
                    
                    HStack(spacing:15) {
                        
                        BackButton()
                        
                        
                        Spacer()
                        Button(action: {}) {
                            Image(ImageUtils.ProductViewImage.heart)
                                .resizable() // Make image scalable
                                .scaledToFit() // Maintain aspect ratio
                                .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04) // Smaller image size
                                .padding(10) // Padding around the image
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        Button(action: {} ){
                            Image(ImageUtils.ProductViewImage.cart)
                                .resizable() // Make image scalable
                                .scaledToFit() // Maintain aspect ratio
                                .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04) // Smaller image size
                                .padding(10) // Padding around the image
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        
                        
                    } .navigationBarHidden(true)
                    
                    
                    
                    // Carousel
                    
                    VStack{
                        TabView(selection: $currentPage){
                            ForEach(images.indices, id: \.self) { index in
                                ZStack {
                                    
                                    // Background image only for the first item
                                    if(index == 0){
                                        Image(categoryBackgroundImage)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: geometry.size.width * 0.8)
                                    }
                                    
                                    // Product image
                                    Image(images[index])
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: geometry.size.width * 0.6, height: geometry.size.height * 0.4)
                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                }
                                .frame(width: geometry.size.width * 0.8, height: geometry.size.height * 0.5)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                        .frame(height: geometry.size.height * 0.4)
                        
                        
                        HStack(spacing: 5) {
                            ForEach(0..<images.count, id: \.self) { index in
                                Capsule() // Use Capsule for a more elongated shape
                                    .fill(index == currentPage ? Color.black : Color.gray)
                                    .frame(width: index == currentPage ? 30 : 10, height: 5) // Adjust width for the selected circle
                            }
                            
                        }
                        .padding(.bottom, 10)
                    }
                    
                    HStack{
                        VStack(spacing: 10) {
                            // Product Name
                            MyMontserratText(text: "Soft Plush Bear Toy", fontSize: w * 0.05, fontWeight: .medium)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // Rating and Stars
                            HStack(spacing: 4) {
                                // Star Rating
                                
                                
                                MyMontserratText(text: "4 Star",fontSize: w*0.04,color: AppColors.brightYellow,fontWeight: .bold)
                                
                                ForEach(0..<5, id: \.self) { index in
                                    Image(systemName: index < 4 ? "star.fill" : "star")
                                        .foregroundColor(AppColors.brightYellow) // Yellow for filled stars, gray for empty
                                        .font(.system(size: w*0.035))
                                }
                                // Rating Text
                                
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // Price Section
                            HStack(spacing: 6) {
                                MyMontserratText(text: "Price",fontWeight: .bold)
                                MyMontserratText(text: "KD6.500",fontSize: w*0.033,color: AppColors.text, fontWeight: .bold) .strikethrough()
                                
                                
                                
                                
                                MyMontserratText(text: "KD 5.500",fontWeight: .bold)
                                
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        Spacer()
                        //                        Button(action: {
                        //                            // Action for sharing
                        //                            print("Share Product")
                        //                            shareProduct()
                        //                        }) {
                        //                            Image(systemName: "arrowshape.turn.up.right.circle") // Share icon
                        //                                .resizable()
                        //                                .scaledToFit()
                        //                                .frame(width: geometry.size.width * 0.09, height: geometry.size.height * 0.04)
                        //                                .padding(10)
                        //                                .foregroundColor(Color.black)
                        //                                .background(AppColors.primaryLight)
                        //                                .clipShape(Circle())
                        //                        }
                    }
                    //                    .padding(.horizontal)
                    
                    
                    // Description with toggle
                    ExpandableTextView(
                        text: "Soft, cozy, and designed for unicorn lovers, this plush pillow adds comfort and charm to any space...",
                        lineLimit: 2
                        
                    )
                    Divider()
                        .padding(.horizontal, 40)
                        .frame( height: 1.5)// Set height for visibility
                        .background(Color.black) // Use background instead of foregroundColor
                        .padding(10)
                    
                    
                    
                    MyMontserratText(text: TextUtils.ProductViewText.availableColors,fontWeight: .bold)
                    //                    Text(TextUtils.ProductViewText.availableColors)
                    //                        .font(TextStyle.Bold16.font)
                    //                        .foregroundColor(TextStyle.Bold16.color)
                    //                        .frame(maxWidth: .infinity, alignment: .leading)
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
                    Divider()
                        .padding(.horizontal, 40)
                        .frame( height: 1.1)// Set height for visibility
                        .background(Color.black) // Use background instead of foregroundColor
                        .padding(10)
                    
                    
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
                    Divider()
                        .padding(.horizontal, 40)
                        .frame( height: 1.1)// Set height for visibility
                        .background(Color.black) // Use background instead of foregroundColor
                        .padding(10)
                    
                    Text(TextUtils.ProductViewText.availableSize)
                        .font(TextStyle.Bold16.font)
                        .foregroundColor(TextStyle.Bold16.color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    //                        .padding(.horizontal)
                    
                    HStack(spacing: 12) {
                        ForEach(["12 inches", "18 inches", "24 inches"], id: \.self) { size in
                            Text(size)
                                .font(TextStyle.Small10.font)
                                .foregroundColor(TextStyle.Bold16.color)
                                .frame(width: geometry.size.width * 0.2, height: geometry.size.height * 0.04) // Dynamic width and height
                                .background(AppColors.primaryLight)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // Features Section
                    VStack{
                        HStack {
                            Text("Features")
                                .font(TextStyle.Bold16.font)
                                .foregroundColor(TextStyle.Bold16.color)
                            
                            Spacer()
                            
                            
                            Image(systemName: isFeaturesExpanded ? "chevron.up" : "chevron.down")
                                .foregroundColor(.gray)
                                .rotationEffect(.degrees(isFeaturesExpanded ? 180 : 270))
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
                                Divider() // Divider below the heading
                                    .padding(.horizontal,20)
                                    .background(Color.black)
                                
                                ForEach(features, id: \.self) { feature in
                                    HStack {
                                        Image(ImageUtils.ProductViewImage.check)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                        Text("• \(feature)") // Feature text
                                    }
                                    .padding(.horizontal)
                                    .padding(.bottom,10)
                                }
                            }
                        }
                    }
                    .foregroundColor(.black)
                    .padding(.vertical, 10)
                    .background(Color.white)
                    .cornerRadius(12)
                    .border(Color.black.opacity(0.1))
                    .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                    // Product Details Section
                    VStack {
                        HStack {
                            Text("Product Details")
                                .font(TextStyle.Bold16.font)
                                .foregroundColor(TextStyle.Bold16.color)
                            
                            Spacer()
                            
                            Image(systemName: isProductDetailsExpanded ? "chevron.up" : "chevron.down")
                                .foregroundColor(.gray)
                                .rotationEffect(.degrees(isProductDetailsExpanded ? 180 : 270))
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
                                Divider() // Divider below the heading
                                    .padding(.horizontal)
                                    .background(Color.black)
                                
                                ForEach(productDetails.keys.sorted(), id: \.self) { key in
                                    VStack {
                                        HStack {
                                            Text("\(key):") // Title
                                                .font(.headline)
                                                .foregroundColor(.gray)
                                                .frame(width: geometry.size.width * 0.4, alignment: .leading) // Left-aligned title
                                            
                                            Text(productDetails[key] ?? "") // Description
                                                .font(.body)
                                                .foregroundColor(.black)
                                                .frame(maxWidth: .infinity, alignment: .leading) // Right-aligned description
                                        }
                                        .padding(.horizontal)
                                        .padding(.bottom, 10)
                                        if key != productDetails.keys.sorted().last {
                                            Divider() // Divider below each key-description pair
                                                .background(Color.black)
                                                .padding(.horizontal) // Divider color
                                        }
                                    }
                                    
                                }
                            }
                            
                        }
                    }
                    .foregroundColor(.black)
                    .padding(.vertical, 10)
                    .background(Color.white)
                    .cornerRadius(12)
                    .border(Color.black.opacity(0.1))
                    .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                    
                    //Rating Review
                    
                    
                    VStack {
                        HStack {
                            Text("Rating and Review")
                                .font(TextStyle.Bold16.font)
                                .foregroundColor(TextStyle.Bold16.color)
                            
                            Spacer()
                            
                            Image(systemName: isReviewsExpanded ? "chevron.up" : "chevron.down")
                                .foregroundColor(.gray)
                                .rotationEffect(.degrees(isReviewsExpanded ? 180 : 270))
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
                                Divider()
                                    .padding(.horizontal)
                                    .background(Color.black)
                                
                                ForEach(reviews, id: \.name) { review in
                                    VStack(alignment: .leading, spacing: 10) {
                                        Text(review.reviewText) // Review text
                                            .font(.body)
                                            .foregroundColor(.black)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.horizontal, 25)
                                        
                                        // Star Rating System with Count
                                        HStack {
                                            MyMontserratText(text: "\(review.rating) Star")
                                                                                            .font(.headline)
                                                                                            .foregroundColor(.yellow)
//                                            MyMontserratText(text: "\(review.rating) Star"
//                                                             ,
//                                            )
//                                                                                            .font(.headline)
//                                                                                            .is
//                                                                                            .foregroundColor(.yellow)
                                            
                                            ForEach(0..<5, id: \.self) { index in
                                                Image(systemName: index < review.rating ? "star.fill" : "star")
                                                    .foregroundColor(.yellow)
                                                    .font(.body)
                                            }
                                            // Rating count
                                            
                                        }
                                        .padding(.horizontal, 25)
                                        
                                        Text(review.name) // Reviewer name
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.horizontal, 25)
                                        
                                        Divider()
                                            .background(Color.black)
                                            .padding(.horizontal)
                                    }
                                }
                            }
                        }
                        
                        
                    }
                    
                    
                    .foregroundColor(.black)
                    .padding(.vertical, 10)
                    .background(Color.white)
                    .cornerRadius(12)
                    .border(Color.black.opacity(0.1))
                    .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                    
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
                    //                    .padding(.horizontal, 15)
                    //                    Spacer(minLength: 20)
                    
                    DiscountProductSection(products: cloth)
                    
                    //Need Help
//                    HStack {
//                        Text("Need Help?")
//                            .font(TextStyle.Medium20.font)
//                        
//                        Text("Contact Us!")
//                            .font(TextStyle.Small15.font)
//                        
//                        Spacer()
//                        
//                        Image(systemName: "chevron.right")
//                            .foregroundColor(.gray)
//                    }
//                    .padding(15)
//                    .background(Color.white)
//                    .cornerRadius(12)
//                    .border(Color.black.opacity(0.1))
//                    .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
//                    .onTapGesture {
//                        isSheetPresented.toggle()
//                        
//                    }
//                    
//                    
//                    // Bottom Sheet with half-height
//                    .sheet(isPresented: $isSheetPresented) {
//                        BottomSheetView()
//                            .presentationDetents([.medium, .large])
//                        // Show the custom BottomSheetView when the button is tapped
//                    }
                    
                    Divider()
                        .padding(.horizontal, 40)
                        .frame(height: 1.1)
                        .background(Color.gray.opacity(0.3))
                        .padding(10)
                }
                .padding(.top)
                
                
            }
        }
        .padding(.horizontal)
        
        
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
                .font(.custom("Montserrat-Regular", size: 14))
                .foregroundColor(.black)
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
                        
                        
                        
                        Button{
                            
                            router.navigate(to: .productDetailView)
                        }label:{
                            ProductCard(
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
