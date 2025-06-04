
import SwiftUI
struct CartView: View {
    @State private var couponCode: String = ""
    
    @Environment(\.presentationMode) var presentationMode
    @State private var products: [Product] = [
        Product(name: "Soft Plush Bear Toy", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.50, quantity: 4),
        Product(name: "Stainless Steel Water Bottle", image: ImageUtils.HomeViewImages.bottle, backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 2.50, quantity: 5),
        Product(name: "Cloth Shopping Bag", image: ImageUtils.HomeViewImages.sunglass, backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: 2)
    ]

    @State private var navigateToNext = false

    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                List{
                    HStack {
                        Text("Cart")
                            .font(.largeTitle)
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Button(action: {
                            
                            
                        }) {
                            Image(systemName: "bell")
                                .resizable()
                                .scaledToFit()
                                .frame(width: geometry.size.width * 0.07, height: geometry.size.height * 0.04)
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
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    deleteProduct(at: index) // Pass the index to delete the specific item
                                } label: {
                                    Label("Delete", systemImage: "trash.fill")
                                }
                                .tint(.red)  // Set the swipe action button's color
                                .cornerRadius(10) // Adjust the corner radius of the button
                            }
                    }
                    .listRowSeparator(.hidden)
                    
                    // Allow scrolling on the whole screen
                    
                    Text("Coupon Code")
                        .font(TextStyle.Medium24.font)
                        .fontWeight(TextStyle.Medium24.weight)
                        .lineSpacing(TextStyle.Medium24.lineHeight)
                        .kerning(TextStyle.Medium24.letterSpacing)
                        .foregroundColor(TextStyle.Medium24.color)
                        .listRowSeparator(.hidden)
                    
                    HStack {
                        // Coupon Code Text Field
                        TextField("Code (Optional)", text: $couponCode)
                            .padding(15)
                            .cornerRadius(10) // Corner radius for the text field
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.black)
                            .frame(height: 60) // Make sure it's aligned properly
                        
                        // Apply Button
                        Button(action: {
                            // Apply coupon code action here
                            print("Applying coupon code: \(couponCode)")
                        }
                        ) {
                            Text("Apply")
                                .font(.system(size: 25, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 25)
                                .padding(.vertical, 20)
                                .background(AppColors.primary)  // Apply the brown color like in your image

                                .cornerRadius(25)  // Button corner radius
                        }
                        .frame(height: 40) // Ensure the button has the same height as the text field for alignment
                    }
                    .background(Color.gray.opacity(0.2)) // Background for the HStack
                    .cornerRadius(25) // Apply corner radius to the entire HStack

                    //                .padding()  // Padding around the entire HStack for spacing
                    
                    // Add padding around the entire HStack for spacing
                    // Padding around the entire HStack for spacing
                    //                    .frame(width: UIScreen.main.bounds.width)  // Ensure the HStack spans the full width of the screen
                    
                    VStack(spacing: 15) {
                        HStack {
                            Text("Price (3 Items)")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                            Spacer()
                            Text("KD 16.500")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                        }
                        
                        HStack {
                            Text("Discount (10%)")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                            Spacer()
                            Text("KD 3.500")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                        }
                        
                        HStack {
                            Text("Delivery Charges")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                            Spacer()
                            Text("KD 0.500")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                        }
                        
                        HStack {
                            Text("Other Charges")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                            Spacer()
                            Text("KD 0.500")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                        }
                        
                        Divider()
                        
                        HStack {
                            Text("Total Amount")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                                .fontWeight(.bold)  // Make the total amount bold
                            Spacer()
                            Text("KD 12.000")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(.black)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                                .fontWeight(.bold)  // Make the total amount bold
                        }
                        Divider()
                        HStack{
                            Text("Congratulations! You’ve saved KD 4.500!")
                                .font(TextStyle.Medium14.font)
                                .foregroundColor(AppColors.successColour)  // Set color to black
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                                .fontWeight(.bold)  // Make the total amount bold
                            
                            Spacer()
                        }
                        
                        
                        
                    }
                    .listRowSeparator(.hidden)

                    ReusableButton(label: "Continue", action: {
                        // Your continue action logic here
                        navigateToNext = true
                        print("Login Button Pressed")
                    },  height: UIScreen.main.bounds.height * 0.04
                    )
                    .background(
                        NavigationLink(destination: ContactDetailsView(), isActive: $navigateToNext) {
                            EmptyView()
                        }
                            .hidden()
                    )
                    .listRowSeparator(.hidden)  // Remove the default list styling
                    .listStyle(PlainListStyle())  // Remove default list styling
                    .scrollDisabled(false)  // Disable scroll if needed
                    
                    
                    
                    
                    
                    .listRowSeparator(.hidden)
                    // Remove the default list styling
                    
                    // NavigationLink hidden but active for navigation

                    
                } .listStyle(PlainListStyle())  // Remove default list styling
                    .scrollDisabled(false)
            }
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                        Color.clear
                            .frame(height: 0)
                            .background(Color.white)
                    }
        }
        
    }

    
    // Delete product action
    private func deleteProduct(at index: Int) {
        withAnimation {
            products.remove(at: index) // Remove the specific product using its index
        }
    }
}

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
                Text(product.name)
                    .font(TextStyle.Medium16.font)
                    .foregroundColor(TextStyle.Medium16.color)
                    .kerning(TextStyle.Medium16.letterSpacing) // Apply letter spacing
                
                HStack(spacing: 6) {
                    
                    
                    Text("KD6.500")
                        .strikethrough()
                        .foregroundColor(.gray)
                        .font(.custom("Montserrat-Regular", size: 14))
                    
                    Text("KD 5.500")
                        .font(.custom("Montserrat-Bold", size: 16))
                        .foregroundColor(.black)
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
                        Text("-")
                            .foregroundColor(.white) // Set the text color to white
                            .frame(width: 25, height: 25) // Set the size of the text container
                            .background(AppColors.categoryYellow) // Set the background color to yellow
                            .clipShape(Circle()) // Make the background a circle
                            .font(.system(size: 20, weight: .bold)) // Optional: Adjust font size and weight
                        
                    }
                    
                    Text("1") // Display quantity (non-optional)
                        .font(.body)
                        .foregroundColor(.white)
                        .frame(width: 10, alignment: .center)
                    
                    Button(action: {
                        // Increment quantity
                        if let quantityInt = product.quantity {
                            product.quantity = quantityInt + 1
                        }
                    }) {
                        Text("+")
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
        .cornerRadius(10)
        .shadow(radius: 5)
    }
}



struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        CartView()
    }
}

