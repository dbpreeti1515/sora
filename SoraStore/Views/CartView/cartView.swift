
import SwiftUI
struct CartView: View {
    @State private var couponCode: String = ""
    var fromWare: String

    @Environment(\.presentationMode) var presentationMode
    @State private var products: [Product] = [
        Product(name: "Soft Plush Bear Toy", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.50, quantity: 4),
        Product(name: "Stainless Steel Water Bottle", image: ImageUtils.HomeViewImages.bottle, backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 2.50, quantity: 5),
        Product(name: "Cloth Shopping Bag", image: ImageUtils.HomeViewImages.sunglass, backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: 2)
    ]

    @State private var navigateToNext = false

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width

    var body: some View {
        NavigationView {
            ScrollView {
                VStack {
                    HStack {
                        if fromWare == "showBackButton" {
                            BackButton()
                            Spacer()

                        }
                        MyMontserratText(text: "Card", fontSize: w * 0.08, color: .black, fontWeight: .medium) // responsive font

                        Spacer()

                        Button(action: {
                            // Action for the button
                        }) {
                            Image(systemName: "bell")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.07, height: h * 0.04)
                                .foregroundColor(.black)
                                .padding(13)
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 20)

                    // Cart Items List
                    ForEach(products.indices, id: \.self) { index in
                        CartItemView(product: $products[index])
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    deleteProduct(at: index) // Pass the index to delete the specific item
                                } label: {
                                    Label("Delete", systemImage: "trash.fill")
                                }
                                .tint(Color(hex: "#FFE8E8"))  // Set the swipe action button's color
                                .cornerRadius(10) // Adjust the corner radius of the button
                            }
                    }
                    .onDelete(perform: { indexSet in
                        products.remove(atOffsets: indexSet)
                    })
                    .listRowSeparator(.hidden)

                    MyMontserratText(text: "Coupon Code", fontSize: w * 0.06, color: TextStyle.Medium24.color, fontWeight: .bold)
                        .kerning(TextStyle.Medium24.letterSpacing)
                        .foregroundColor(TextStyle.Medium24.color)
                        .listRowSeparator(.hidden)

                    HStack {
                        // Coupon Code Text Field
                        TextField("Code (Optional)", text: $couponCode)
                            .padding(15)
                            .cornerRadius(10)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.black)
                            .frame(height: 60)

                        // Apply Button
                        Button(action: {
                            // Apply coupon code action here
                            print("Applying coupon code: \(couponCode)")
                        }) {
                            MyMontserratText(text: "Apply", fontSize: w * 0.04, color: .white, fontWeight: .bold, heights: 60, widths: w * 0.25)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 1)
                                .background(AppColors.primary)
                                .cornerRadius(25)
                        }
                    }
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(25)

                    VStack(spacing: 15) {
                        HStack {
                            CardPriceView(text: "Price (3 Items)")
                            Spacer()
                            CardPriceView(text: "KD 16.500")
                        }

                        HStack {
                            CardPriceView(text: "Discount (10%)")
                            Spacer()
                            CardPriceView(text: "KD 3.500")
                        }

                        HStack {
                            CardPriceView(text: "Delivery Charges")
                            Spacer()
                            CardPriceView(text: "KD 0.500")
                        }

                        HStack {
                            CardPriceView(text: "Other Charges")
                            Spacer()
                            CardPriceView(text: "KD 0.500")
                        }

                        Divider()

                        HStack {
                            MyMontserratText(text: "Total Amount", color: .black, fontWeight: .bold)
                            Spacer()
                            MyMontserratText(text: "KD 12.000", color: .black, fontWeight: .bold)
                        }
                        Divider()

                        HStack {
                            MyMontserratText(text: "Congratulations! You’ve saved KD 4.500!", fontSize: w * 0.04, color: AppColors.successColour, fontWeight: .medium, isItalic: true)
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                            Spacer()
                        }
                    }
                    .listRowSeparator(.hidden)

                    CustomButton(title: "Continue", height: w * 0.16) {
                        // Add navigation action if needed
                    }
                    .listRowSeparator(.hidden)
                } .padding(.horizontal, h * 0.02)
              
                
            } .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.white
                    .frame(height: 0)
                    .background(Color.white)
                    .padding(.horizontal, h * 0.02)
            }
           
        } .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
    }

    // Delete product action
    private func deleteProduct(at index: Int) {
        withAnimation {
            products.remove(at: index) // Remove the specific product using its index
        }
    }
}

//struct CartView: View {
//    @State private var couponCode: String = ""
//    var fromWare: String
//
//    @Environment(\.presentationMode) var presentationMode
//    @State private var products: [Product] = [
//        Product(name: "Soft Plush Bear Toy", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.50, quantity: 4),
//        Product(name: "Stainless Steel Water Bottle", image: ImageUtils.HomeViewImages.bottle, backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 2.50, quantity: 5),
//        Product(name: "Cloth Shopping Bag", image: ImageUtils.HomeViewImages.sunglass, backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: 2)
//    ]
//
//    @State private var navigateToNext = false
//
//    var body: some View {
//        NavigationView {
//            GeometryReader { geometry in
//                List{
//                    HStack {
//                        
//                        
//                        if(fromWare == "showBackButton"){
//                            BackButton()
//                        }
//                        MyMontserratText(text:"card" ,fontSize: geometry.size.width * 0.08,color: Color.black, fontWeight: .medium) // responsive font
//       
//                        Spacer()
//                        
//                        Button(action: {
//                            
//                            
//                        }) {
//                            Image(systemName: "bell")
//                                .resizable()
//                                .scaledToFit()
//                                .frame(width: geometry.size.width * 0.07, height: geometry.size.height * 0.04)
//                                .foregroundColor(.black)
//                                .padding(13)
//                                .background(AppColors.primaryLight)
//                                .clipShape(Circle())
//                        }
//                    }
//                    .padding(.top, 20)
//                    
//                    // Cart Items List                    
//                    ForEach(products.indices, id: \.self) { index in
//                        CartItemView(product: $products[index])
//                            .swipeActions(edge: .trailing) {
//                                Button(role: .destructive) {
//                                    deleteProduct(at: index) // Pass the index to delete the specific item
//                                } label: {
//                                    Label("Delete", systemImage: "trash.fill")
//                                }
//                                .tint(.red)  // Set the swipe action button's color
//                                .cornerRadius(10) // Adjust the corner radius of the button
//                            }
//                    }
//                    .listRowSeparator(.hidden)
//                    
//                    // Allow scrolling on the whole screen
//                    MyMontserratText(text: "Coupon Code",fontSize: geometry.size.width * 0.06,color: TextStyle.Medium24.color, fontWeight: .bold) .kerning(TextStyle.Medium24.letterSpacing)
//                        .foregroundColor(TextStyle.Medium24.color)
//                        .listRowSeparator(.hidden)
//                    
//                    HStack {
//                        // Coupon Code Text Field
//                        TextField("Code (Optional)", text: $couponCode)
//                            .padding(15)
//                            .cornerRadius(10) // Corner radius for the text field
//                            .font(.system(size: 16, weight: .regular))
//                            .foregroundColor(.black)
//                            .frame(height: 60) // Make sure it's aligned properly
//                        
//                        // Apply Button
//                        Button(action: {
//                            // Apply coupon code action here
//                            print("Applying coupon code: \(couponCode)")
//                        }
//                        ) {
//                            MyMontserratText(text: "Apply",fontSize: geometry.size.width * 0.04,color: Color.white, fontWeight: .bold , heights: 60 , widths: geometry.size.width * 0.25)
//                                .padding(.horizontal, 20)
//                                .padding(.vertical, 1)
//                                .background(AppColors.primary)  // Apply the brown color like in your image
//                                .cornerRadius(25)  // Button corner radius
//                        }
//                        // Ensure the button has the same height as the text field for alignment
//                    }
//                    .background(Color.gray.opacity(0.2)) // Background for the HStack
//                    .cornerRadius(25) // Apply corner radius to the entire HStack
//
//                    //                .padding()  // Padding around the entire HStack for spacing
//                    
//                    // Add padding around the entire HStack for spacing
//                    // Padding around the entire HStack for spacing
//                    //                    .frame(width: UIScreen.main.bounds.width)  // Ensure the HStack spans the full width of the screen
//                    
//                    VStack(spacing: 15) {
//                        HStack {
//                            CardPriceView(text: "Price (3 Items)")
//                            Spacer()
//                            CardPriceView(text: "KD 16.500")
//                        }
//                        
//                        HStack {
//                            CardPriceView(text: "Discount (10%)")
//                            Spacer()
//                            CardPriceView(text: "KD 3.500")
//                        }
//                        
//                        HStack {
//                            CardPriceView(text: "Delivery Charges")
//                            Spacer()
//                            CardPriceView(text: "KD 0.500")
//                        }
//                        
//                        HStack {
//                            CardPriceView(text: "Other Charges")
//                            Spacer()
//                            CardPriceView(text: "KD 0.500")
//                         
//                        }
//                        
//                        Divider()
//                        
//                        HStack {
//                            MyMontserratText(text:"Total Amount", color: .black , fontWeight: .bold)
//                            Spacer()
//                            MyMontserratText(text:"KD 12.000" , color: .black , fontWeight: .bold)
//                        }
//                        Divider()
//                        HStack{
//                            MyMontserratText(text:"Congratulations! You’ve saved KD 4.500!", fontSize: geometry.size.width * 0.04, color: AppColors.successColour, fontWeight: .medium, isItalic: true)
//                                .lineSpacing(TextStyle.Medium14.lineHeight)
//                                .kerning(TextStyle.Medium14.letterSpacing)
//                            
//                            Spacer()
//                        }
//                        
//                        
//                        
//                    }
//                    .listRowSeparator(.hidden)
//                    
//                    CustomButton(title: "Continue" , height: geometry.size.width * 0.16) {
//                        NavigationLink(destination: ContactDetailsView(), isActive: $navigateToNext) {
//                            EmptyView()
//                        }
//                    
//                            
//                    }
//                    .listRowSeparator(.hidden)  // Remove the default list styling
//                    .listStyle(PlainListStyle())  // Remove default list styling
//                    .scrollDisabled(false)  // Disable scroll if needed
//                    .listRowSeparator(.hidden)
//                    // Remove the default list styling
//                    
//                    // NavigationLink hidden but active for navigation
//
//                    
//                } .listStyle(PlainListStyle())  // Remove default list styling
//                    .scrollDisabled(false)
//            }
//            .navigationBarBackButtonHidden(true) // Hide default back button
//                     .navigationBarHidden(true) // Hide default navigation bar
//            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
//                        Color.clear
//                            .frame(height: 0)
//                            .background(Color.white)
//                    }
//        }
//        
//    }
//
//    
//    // Delete product action
//    private func deleteProduct(at index: Int) {
//        withAnimation {
//            products.remove(at: index) // Remove the specific product using its index
//        }
//    }
//}

struct CartItemView: View {
    @Binding var product: Product
  
    
    var body: some View {
        
        HStack {
            ZStack {
                Image(product.backgroundImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 80)
                
                
                // Product Image
                Image(product.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            
            VStack(alignment: .leading, spacing: 5) {
                MyMontserratText(text: product.name , fontSize: 16 , fontWeight: .medium)
                    .lineSpacing(29 - 16) // line-height - font size
                    .kerning(0) // Letter spacing (0px) // Apply letter spacing
                
                HStack(spacing: 6) {
                    
                    
                    MyMontserratText(text:"KD6.500" , color: Color.gray , fontWeight: .medium)
                        .strikethrough()
                        .foregroundColor(.gray)
                        .font(.custom("Montserrat-Regular", size: 14))
                    
                    MyMontserratText(text:"KD 5.500" , color: AppColors.primary , fontWeight: .medium)
                        .font(.custom("Montserrat-Bold", size: 16))
                       
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                HStack{
                    Button(action: {
                        // Decrement quantity
                        if let quantityInt = product.quantity, quantityInt > 1 {
                            // Directly modify the quantity via product Binding
                            product.quantity = quantityInt - 1
                        }
                    }) {
                        MyMontserratText(text:"-" , color: Color.white , fontWeight: .medium)
                         
                            .frame(width: 25, height: 25) // Set the size of the text container
                            .background(AppColors.categoryYellow) // Set the background color to yellow
                            .clipShape(Circle()) // Make the background a circle
                            .font(.system(size: 20, weight: .bold)) // Optional: Adjust font size and weight
                        
                    }
                    
                    MyMontserratText(text:"1", color: Color.white , fontWeight: .medium) // Display quantity (non-optional)
                        .font(.body)
                        .foregroundColor(.white)
                        .frame(width: 10, alignment: .center)
                    
                    Button(action: {
                        // Increment quantity
                        if let quantityInt = product.quantity {
                            product.quantity = quantityInt + 1
                        }
                    }) {
                        MyMontserratText(text:"+", color: Color.white , fontWeight: .medium)
                            .padding(5)
                            .foregroundColor(.white) // Set the text color to white
                            .frame(width: 25, height: 25) // Set the size of the text container
                            .background(AppColors.categoryYellow) // Set the background color to yellow
                            .clipShape(Circle()) // Make the background a circle
                            .font(.system(size: 20, weight: .bold)) // Optional: Adjust font size and weight
                        
                    }
                } .padding(5)
                    .background(AppColors.primary)
                    .cornerRadius(25)
            }
            Spacer()
             // Delete Button
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
       
       
    }
}


struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        CartView(fromWare: "ddf")
    }
}

