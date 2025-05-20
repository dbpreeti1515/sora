import SwiftUI

struct ProductView: View {
    @State private var isFeaturesExpanded = false  // Separate state for Features
       @State private var isProductDetailsExpanded = false  // Separate state for Product Details
          @State private var isSheetPresented = false
    @State private var sheetOffset: CGFloat = UIScreen.main.bounds.height // Initial position off-screen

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
    
    var notificationAction: () -> Void
    var searchAction: () -> Void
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
    var body: some View {
        
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    
                    
                    // Top Buttons
                    HStack(spacing:15) {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Image(ImageUtils.ProductViewImage.leftArrow)
                                .resizable() // Make image scalable
                                .scaledToFit() // Maintain aspect ratio
                                .frame(width: geometry.size.width * 0.07, height: geometry.size.height * 0.04) // Smaller image size
                                .padding(5) // Padding around the image
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        //
                        
                        Spacer()
                        Button(action: searchAction) {
                            Image(ImageUtils.ProductViewImage.heart)
                                .resizable() // Make image scalable
                                .scaledToFit() // Maintain aspect ratio
                                .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04) // Smaller image size
                                .padding(10) // Padding around the image
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        Button(action: searchAction) {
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
                    TabView {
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
                    .tabViewStyle(PageTabViewStyle())
                    .frame(height: geometry.size.height * 0.4)
                    HStack{
                        VStack(spacing: 10){
                            Text("Soft Plush Bear Toy")
                                .font(TextStyle.Medium20.font)
                                .foregroundColor(TextStyle.Medium20.color)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical,0)
                            // Price
                            HStack(spacing: 6) {
                                Text("Price:")
                                    .font(.custom("Montserrat-SemiBold", size: 16))
                                    .foregroundColor(.black)
                                
                                Text("KD6.500")
                                    .strikethrough()
                                    .foregroundColor(.gray)
                                    .font(.custom("Montserrat-Regular", size: 14))
                                
                                Text("KD 5.500")
                                    .font(.custom("Montserrat-Bold", size: 16))
                                    .foregroundColor(.black)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        Spacer()
                        Button(action: {
                            // Action for sharing
                            print("Share Product")
                            shareProduct()
                        }) {
                            Image(systemName: "arrowshape.turn.up.right.circle") // Share icon
                                .resizable()
                                .scaledToFit()
                                .frame(width: geometry.size.width * 0.09, height: geometry.size.height * 0.04)
                                .padding(10)
                                .foregroundColor(Color.black)
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                    }
                    //                    .padding(.horizontal)
                    
                    
                    // Description with toggle
                    ExpandableTextView(
                        text: "Soft, cozy, and designed for unicorn lovers, this plush pillow adds comfort and charm to any space...",
                        lineLimit: 2
                        
                    )
                    Divider()
                        .padding(.horizontal, 40)
                        .frame( height: 1.1)// Set height for visibility
                        .background(Color.gray.opacity(0.3)) // Use background instead of foregroundColor
                        .padding(10)
                    
                    
                    Text(TextUtils.ProductViewText.availableColors)
                        .font(TextStyle.Bold16.font)
                        .foregroundColor(TextStyle.Bold16.color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    //                        .padding(.horizontal)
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
                        .background(Color.gray.opacity(0.3)) // Use background instead of foregroundColor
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
                        .background(Color.gray.opacity(0.3)) // Use background instead of foregroundColor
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
                                    .padding(.horizontal)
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
                                                               .background(Color.gray.opacity(0.3))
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
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(cloth) { clothItem in // Corrected this part
                                ClothItem(cloth: clothItem) { // Corrected this part
                                    // Handle "Add to Cart" action here
                                    print("\(clothItem.name) added to cart")
                                }
                            }
                        }
//                        .padding(.horizontal, 15)
                    }
                    HStack {
                                           Text("Need Help?")
                            .font(TextStyle.Medium20.font)

                                           Text("Contact Us!")
                            .font(TextStyle.Small15.font)

                                           Spacer()

                                           Image(systemName: "chevron.right")
                                               .foregroundColor(.gray)
                                       }
                                       .padding(15)
                                       .background(Color.white)
                                       .cornerRadius(12)
                                       .border(Color.black.opacity(0.1))
                                       .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                                       .onTapGesture {
                                           isSheetPresented.toggle()
                                          
                                       }
                                     

                                       // Bottom Sheet with half-height
                                       .sheet(isPresented: $isSheetPresented) {
                                                       BottomSheetView()
                                               .presentationDetents([.medium, .large])
                                           // Show the custom BottomSheetView when the button is tapped
                                                   }
                   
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
    ProductView(
        notificationAction: { print("Notification icon clicked") },
        searchAction: { print("Search icon clicked") }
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

