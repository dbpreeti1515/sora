import SwiftUI

struct ProductDetailView: View {
    @State private var isFeaturesExpanded = false  // Separate state for Features
       @State private var isProductDetailsExpanded = false  // Separate state for Product Details
          @State private var isSheetPresented = false
    @State private var sheetOffset: CGFloat = UIScreen.main.bounds.height // Initial position off-screen
    
    @StateObject private var viewModel = ProductDetailViewModel()

//    var notificationAction: () -> Void
//    var searchAction: () -> Void
    @State private var selectedValues: [String: String] = [:]
    var productId:Int?
    @State private var showValidationError: Bool = false
    
    let productName = "Soft Plush Bear Toy"
        let productDescription = "Soft, cozy, and designed for unicorn lovers, this plush pillow adds comfort and charm to any space..."
        let productPrice = "KD 5.500"
        let productImage = "product_image.jpg" // Your image path
    @Environment(\.presentationMode) var presentationMode // To control the navigation stack and back action
    @EnvironmentObject var router: AppRouter
    
    func shareProduct() {
            let productInfo = "\(productName)\n\(productDescription)\nPrice: \(productPrice)"
            let activityViewController = UIActivityViewController(activityItems: [productInfo], applicationActivities: nil)

            // Make sure you present this on the main UI thread
            if let rootController = UIApplication.shared.windows.first?.rootViewController {
                rootController.present(activityViewController, animated: true, completion: nil)
            }
        }
    
    
    
    @State private var currentPage = 0 // To track the current page

    func showProductDetails(_ key: String, value: String, geometry: GeometryProxy) -> some View {
        VStack {
            HStack {
                Text("\(key):") // Title
                    .font(.headline)
                    .foregroundColor(.gray)
                    .frame(width: geometry.size.width * 0.4, alignment: .leading) // Left-aligned title
                
                Text(value) // Description
                    .font(.body)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading) // Right-aligned description
            }
            .padding(.horizontal)
            .padding(.bottom, 10)
        }
    }
    
    var body: some View {
        
        GeometryReader { geometry in
            if viewModel.isLoading {
                LoaderView()
            } else if let details = viewModel.productDetail {
                VStack {
                    HStack(spacing:15) {
                        
                        BackButton()

                        Spacer()
                        Button(action: {
                            Task {
                                await viewModel.addToFavorite(product_id: details.id.description) { stutas in
                                    
                                }
                            }
                        }) {
                            Image(ImageUtils.ProductViewImage.heart)
                                .resizable() // Make image scalable
                                .scaledToFit() // Maintain aspect ratio
                                .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04) // Smaller image size
                                .padding(10) // Padding around the image
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        Button(action: {
                          
                          
                        } ){
                            Image(ImageUtils.ProductViewImage.cart)
                                .resizable() // Make image scalable
                                .scaledToFit() // Maintain aspect ratio
                                .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04) // Smaller image size
                                .padding(10) // Padding around the image
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                       
                        
                    }
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 15) {
                            
                            // Carousel
                            
                           // ProductImageCarousel(images: viewModel.productDetail?.images ?? [])
                            if let imgBanner = details.images {
                                VStack{
                                    TabView(selection: $currentPage){
                                        ForEach(imgBanner, id: \.self) { image in
                                            ZStack {
                                                
                                                // Background image only for the first item
    //                                            if(index == 0){
    //                                                Image(categoryBackgroundImage)
    //                                                    .resizable()
    //                                                    .scaledToFit()
    //                                                    .frame(width: geometry.size.width * 0.8)
    //                                            }
    //
                                                // Product image
                                                ImageView(urlString: image)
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
                                        ForEach(0..<imgBanner.count, id: \.self) { index in
                                            Capsule() // Use Capsule for a more elongated shape
                                                .fill(index == currentPage ? Color.black : Color.gray)
                                                .frame(width: index == currentPage ? 30 : 10, height: 5) // Adjust width for the selected circle
                                        }
                                        
                                    }
                                    .padding(.bottom, 10)
                                }

                            }
                    
                            HStack{
                                VStack(spacing: 10) {
                                    // Product Name
                                    MyMontserratText(text: details.name, fontSize: w * 0.05, fontWeight: .medium)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    // Rating and Stars
//                                    HStack(spacing: 4) {
//                                        // Star Rating
//                                        
//                                        
//                                        MyMontserratText(text: "4 Star",fontSize: w*0.04,color: AppColors.brightYellow,fontWeight: .bold)
//                                 
//                                        ForEach(0..<5, id: \.self) { index in
//                                            Image(systemName: index < 4 ? "star.fill" : "star")
//                                                .foregroundColor(AppColors.brightYellow) // Yellow for filled stars, gray for empty
//                                                .font(.system(size: w*0.035))
//                                        }
//                                        // Rating Text
//                                       
//                                    }
//                                    .frame(maxWidth: .infinity, alignment: .leading)

                                    // Price Section
                                    HStack(spacing: 6) {
                                        MyMontserratText(text: "Price",fontWeight: .bold)
                                        MyMontserratText(text: details.discountedPrice,fontSize: w*0.033,color: AppColors.text, fontWeight: .bold) .strikethrough()
                                        MyMontserratText(text: details.price,fontWeight: .bold)

                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                Spacer()

                            }
                            // .padding(.horizontal)
                            
                            // Description with toggle
                            ExpandableTextView(
                                text: details.description,
                                lineLimit: 2
                                
                            )
                            Divider()
                                .padding(.horizontal, 40)
                                .frame( height: 1.5)// Set height for visibility
                                .background(Color.gray.opacity(0.3)) // Use background instead of foregroundColor
                                .padding(10)
                            
                            if let colors = details.availableColors , !colors.isEmpty {
                                MyMontserratText(text: TextUtils.ProductViewText.availableColors,fontWeight: .bold)
                                HStack(spacing: 12) {
                                    ForEach(colors.indices , id: \.self) { index in
                                        let color = colors[index]
                                        let isSelected = selectedValues["color"] == color.color
                                        ImageView(urlString: color.imageUrl)
                                            .scaledToFill()
                                            .frame(width: 80, height: 80) // Size of each container
                                            .background(Color.white)
                                            .clipShape(RoundedRectangle(cornerRadius: 16)) // Rounded corners
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(isSelected ? AppColors.primary : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
                                            )
                                            .onTapGesture {
                                                selectedValues["color"] = color.color
                                            }
                                        
                                    }
//                                    Divider()
//                                        .padding(.horizontal, 40)
//                                        .frame( height: 1.1)// Set height for visibility
//                                        .background(Color.gray.opacity(0.3)) // Use background instead of foregroundColor
//                                        .padding(10)
                                    Spacer()
                                }
                            } else {
                                ErrorMessageView(message: "Colors not available.")
                            }
                            
                        
                          
                            
//                            CustomButton(title: "Add to Cart", textColor:.white ,height: geometry.size.height * 8) {
//    
//    
//                            }.padding(.horizontal)
                            
                            Button(action: {
                                print("Add to Cart tapped")
                                if isSelectionValid {
                                    // Perform action (e.g., add to cart)
                                    print("Add to cart with selections: \(selectedValues)")
                                        Task {
                                            await viewModel.addToCard(product_id: details.id.description, attributesChoosen: selectedValues) { status in
                                                print("Add to cart")
                                             }
                                        }
                                    } else {
                                    showValidationError = true
                                }
                                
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
                            
                            if let attributesList = details.attributes, !attributesList.isEmpty {
                                    ForEach(attributesList.indices, id: \.self) { index in
                                        let attribute = attributesList[index]
                                        
                                        MyMontserratText(
                                            text: attribute.name ?? "",
                                            fontSize: 16,
                                            color: .black,
                                            fontWeight: .bold
                                        )
                                        
                                        if let sizeList = attribute.selectedValues, !sizeList.isEmpty {
                                            HStack(spacing: 12) {
                                                ForEach(sizeList.indices, id: \.self) { index1 in
                                                    let value = sizeList[index1]
                                                    
                                                    let isSelected = selectedValues[attribute.name ?? ""] == value
                                                    
                                                    MyMontserratText(
                                                        text: value,
                                                        fontSize: 10,
                                                        color: isSelected ? .white : .black,
                                                        fontWeight: .bold
                                                    )
                                                    .frame(
                                                        width: geometry.size.width * 0.2,
                                                        height: geometry.size.height * 0.04
                                                    )
                                                    .background(isSelected ? AppColors.primary : AppColors.primaryLight)
                                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 16)
                                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                                    )
                                                    .onTapGesture {
                                                            if let name = attribute.name {
                                                            selectedValues[name] = value // Update selected value for this attribute
                                                        }
                                                    }
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                }
                            
                
                            // Features Section
                            VStack{
                                HStack {
                                    Text("Features")
                                        .font(TextStyle.Bold16.font)
                                        .foregroundColor(TextStyle.Bold16.color)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(AppColors.primary)
                                        .rotationEffect(.degrees(isFeaturesExpanded ? 180 : 0))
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
                                        if let featuresList = details.features , !featuresList.isEmpty {
                                            ForEach(featuresList, id: \.self) { feature in
                                                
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
                                        } else {
                                            ErrorMessageView(message: "Features not avaliable.")
                                        }
                                    }
                                }
                            }
                            .foregroundColor(.black)
                            .padding(.vertical, 10)
                            .background(Color.white)
                           // .cornerRadius(12)
                            //.border(Color.black.opacity(0.1))
                           // .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                            // Product Details Section
                            VStack {
                                HStack {
                                    Text("Product Details")
                                        .font(TextStyle.Bold16.font)
                                        .foregroundColor(TextStyle.Bold16.color)
                                    
                                    Spacer()
                                    
                                    Image(systemName:  "chevron.down")
                                        .foregroundColor(AppColors.primary)
                                        .rotationEffect(.degrees(isProductDetailsExpanded ? 180 : 0))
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
                                      
                                        showProductDetails("Brand", value: details.brandname, geometry: geometry)
                                    
                                        showProductDetails("Material", value: details.material, geometry: geometry)

                                        showProductDetails("Product Name", value: details.name, geometry: geometry)
                  
                                        showProductDetails("Shape", value: details.shape, geometry: geometry)
                                      
                                        showProductDetails("Usage", value: details.usage, geometry: geometry)
                                    }
                                    
                                }
                            }
                            .foregroundColor(.black)
                            .padding(.vertical, 10)
                            .background(Color.white)
                            //.cornerRadius(12)
                           // .border(Color.black.opacity(0.1))
                           // .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
                            
                            
                  
        //                    .padding(.horizontal, 15)
        //                    Spacer(minLength: 20)
                            if let similarProducts = details.similarProducts , !similarProducts.isEmpty {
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
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 15) {
                                        ForEach(similarProducts) { clothItem in // Corrected this part
                                            ProductCard1(product: clothItem) {
                                                
                                            } onCartTap: {
                                                router.navigate(to: .productDetailView(productId: details.id ))
                                            }
                                        }
                                    }
            //                        .padding(.horizontal, 15)
                                }
                            }
                            
      
    //                        HStack {
    //                                               Text("Need Help?")
    //                                .font(TextStyle.Medium20.font)
    //
    //                                               Text("Contact Us!")
    //                                .font(TextStyle.Small15.font)
    //
    //                                               Spacer()
    //
    //                                               Image(systemName: "chevron.right")
    //                                                   .foregroundColor(.gray)
    //                                           }
    //                                           .padding(15)
    //                                           .background(Color.white)
    //                                           .cornerRadius(12)
    //                                           .border(Color.black.opacity(0.1))
    //                                           .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
    //                                           .onTapGesture {
    //                                               isSheetPresented.toggle()
    //
    //                                           }
    //
    //
    //                                           // Bottom Sheet with half-height
    //                                           .sheet(isPresented: $isSheetPresented) {
    //                                                           BottomSheetView()
    //                                                   .presentationDetents([.medium, .large])
    //                                               // Show the custom BottomSheetView when the button is tapped
    //                                                       }
    //
    //                                          Divider()
    //                                              .padding(.horizontal, 40)
    //                                              .frame(height: 1.1)
    //                                              .background(Color.gray.opacity(0.3))
    //                                              .padding(10)
                                          }
                                          .padding(.top)
                                      
                        
                    }
                    
                }
            }
          
        }
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(Color.white)
        }
        .toast(message: "Please select a value for all attributes.", isShowing: $showValidationError)
        .toast(message: viewModel.addTocarterrorMessage, isShowing: $viewModel.showSuccessToast)
        
        .task {
            Task {
                await viewModel.fetchProductDetail(id: productId ?? 0)
               // await viewModel.fetchProductDetail(id: 1)
            }
        } .padding(.horizontal)
            
           
    }
    
    // Validation check
        var isSelectionValid: Bool {
            guard let attributesList = viewModel.productDetail?.attributes, !attributesList.isEmpty else {
                return true
            }
            
            return attributesList.allSatisfy { attribute in
                if let name = attribute.name {
                    return selectedValues[name] != nil
                }
                return false
            }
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

