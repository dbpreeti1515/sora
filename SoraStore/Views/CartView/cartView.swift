
import SwiftUI
struct CartView: View {
    @State private var couponCode: String = ""
    var fromWare: String

    @Environment(\.presentationMode) var presentationMode
    
    @State private var products: [Product] = [
        Product(
           name: "Soft Plush Bear Toy",
           image: ImageUtils.HomeViewImages.toy,
           backgroundImage: ImageUtils.HomeViewImages.newarrival1,
           price: 1.50,
           quantity: 4,
           status: "Processing", // Add appropriate status if needed
           statusColour: AppColors.primaryLight,
           statusTextColour: AppColors.primaryLight, // Assuming you want to keep the same status text color
           discountedPrice: "1.20", // Added discounted price
           discountPercentage: "20%" // Added discount percentage
         ),
         Product(
           name: "Stainless Steel Water Bottle",
           image: ImageUtils.HomeViewImages.bottle,
           backgroundImage: ImageUtils.HomeViewImages.newarrival2,
           price: 2.50,
           quantity: 5,
           status: "Shipped", // Add appropriate status if needed
           statusColour: AppColors.extralightBlue,
           statusTextColour: AppColors.primaryLight, // Assuming you want to keep the same status text color
           discountedPrice: "2.00", // Added discounted price
           discountPercentage: "10%" // Added discount percentage
         ),
         Product(
           name: "Cloth Shopping Bag",
           image: ImageUtils.HomeViewImages.sunglass,
           backgroundImage: ImageUtils.HomeViewImages.newarrival3,
           price: 3.00,
           quantity: 2,
           status: "Delivered", // Add appropriate status if needed
           statusColour: AppColors.lightgreen,
           statusTextColour: AppColors.successColour, // Assuming you want to keep the same status text color
           discountedPrice: "2.50", // Added discounted price
           discountPercentage: "15%" // Added discount percentage
         )
      ]

    @State private var navigateToNext = false

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @EnvironmentObject var router: AppRouter
    var body: some View {
        
        NavigationView {
            VStack {
                Group {
                    if fromWare == "showBackButton" {
                        HeaderView(title: "Cart")
                        
                    } else {
                        HeaderTitleView(title: "Cart")
                    }
                }
                
                ScrollView {
                    VStack(spacing: 24) {
                    
                        VStack {
                            HStack {
                                MyMontserratText(text: "Products", fontSize: w * 0.0427, color: TextStyle.Medium24.color, fontWeight: .bold)
                                Spacer()
                            }
                                                       // Cart Items List
                            ForEach(products.indices, id: \.self) { index in
                                Button {
                                    router.navigate(to: .productDetailView)
                                } label: {
                                    CartItemCard(item:$products[index]) { items in
                                        
                                    }
                                }

                              
                                   
                            }
                            .listRowSeparator(.hidden)
                        }
                       
                        AddressSectionView()
                        
                        CouponInputView()
                        

                        VStack(spacing: w * 0.028) {
                            HStack {
                               // CardPriceView(text: "Price (3 Items)")
                                MyMontserratText(text: "Price (3 Items)", fontSize: w *  0.0372,color: AppColors.text, fontWeight: .regular)
                                Spacer()
                                MyMontserratText(text: "Price (3 Items)", fontSize: w *  0.0372,color: .black, fontWeight: .regular)
                            }

                            HStack {
                   
                                MyMontserratText(text: "Discount (10%)", fontSize: w *  0.0372,color: AppColors.text, fontWeight: .regular)
                                Spacer()
                                MyMontserratText(text: "KD 3.500", fontSize: w *  0.0372,color: .black, fontWeight: .regular)
                            }

                            HStack {
                                MyMontserratText(text: "Delivery Charges", fontSize: w *  0.0372,color: AppColors.text, fontWeight: .regular)
                                Spacer()
                                MyMontserratText(text: "KD 0.500", fontSize: w *  0.0372,color: .black, fontWeight: .regular)
                            }

                            HStack {
                                MyMontserratText(text: "Total Amount", fontSize: w *  0.0372, color: .black, fontWeight: .bold)
                                Spacer()
                                MyMontserratText(text: "KD 12.000", fontSize: w *  0.0372, color: .black, fontWeight: .bold)
                            }
              

                        }
                        .listRowSeparator(.hidden)

                        CustomButton(title: "Checkout", height: w * 0.16,fontWeight: .bold) {
                            // Add navigation action if needed
                            router.navigate(to: .paymentSuccessView)
                        }
                        .listRowSeparator(.hidden)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom , w * 0.05)
                }
               
          
            }
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                        Color.clear
                            .frame(height: 0)
                            .background(Color.white)
                }
            .background(Color.white)
            .navigationBarBackButtonHidden(true) // Hide the back button
            .navigationBarHidden(true)
         
        }
        .navigationBarBackButtonHidden(true)
    }

    // Delete product action
    private func deleteProduct(at index: Int) {
        withAnimation {
            products.remove(at: index) // Remove the specific product using its index
        }
    }
}

// MARK: - CouponInputView (The component for the coupon section)
struct CouponInputView: View {
    // State to hold the coupon code entered by the user
    @State private var couponCode: String = ""
    @State private var couponApplied: Bool = false
      // State to hold the saved amount for the success message

    private let w = UIScreen.main.bounds.width

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // MARK: Coupon Title
            MyMontserratText(
                text: "Coupon",
                fontSize: w * 0.043, // Adjust font size as needed
                color: AppColors.primary,
                fontWeight: .bold
            )
           // Add horizontal padding to align with the input field

            // MARK: Coupon Input Field and Apply Button
            HStack(spacing: 0) { // Set spacing to 0 to make them abut each other
                // Text Field with Icon
                HStack(spacing: 8) {
                    Image("imgTag") // SF Symbol for tag icon
                        .font(.body) // Adjust size if needed

                    TextField("Code (Optional)", text: $couponCode)
                        .font(.custom("Montserrat", size: w * 0.038))
                        .fontWeight(.medium)
                    // Assuming Montserrat font for TextField input
                        .foregroundColor(.black) // Color of typed text
                        .frame(height: w * 0.1)
                        .placeholder(when: couponCode.isEmpty, content: { // Using a custom extension for placeholder styling
                            MyMontserratText(
                                text: "Code (Optional)",
                                fontSize: w * 0.038,
                                color: AppColors.text,
                                fontWeight: .medium
                            )
                        })
                        .disabled(couponApplied)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .background(AppColors.textFieldBgColor)
                .cornerRadius(12, corners: [.topLeft, .bottomLeft]) // Rounded left corners

                // Apply Button
                Group {
                    if couponApplied {
                        Image(systemName: "checkmark.circle.fill") // Filled checkmark circle
                               .font(.title2) // Adjust size
                               .foregroundColor(AppColors.buttonwhatsAppColor) // Green checkmark
                               .frame(minWidth: w * 0.24)
                               .frame(height: w * 0.1)
                               .padding(.vertical, 12)
                               .background(AppColors.textFieldBgColor) // Match text field background
                               .cornerRadius(12, corners: [.topRight, .bottomRight]) // Rounded right corners
                    } else {
                        Button(action: {
                            // Action when Apply button is tapped
                            print("Apply button tapped for coupon: \(couponCode)")
                    if !couponCode.isEmpty {
                               // Simulate success after a short delay
                               DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                   couponApplied = true
                                   // savedAmount = actual_saved_amount_from_api
                               }
                           }
                            // Add your coupon application logic here
                        }) {
                            MyMontserratText(
                                text: "Apply",
                                fontSize: w * 0.043,
                                color: .white, // White text color
                                fontWeight: .bold
                            )
                            .frame(minWidth: w * 0.24) // Minimum width for the button
                            .frame(height: w * 0.1)
                            .padding(.vertical, 12)
                            .background(AppColors.primary)
                            .cornerRadius(12, corners: [.topRight, .bottomRight]) // Rounded right corners
                        }

                    }
                }
                
                
            }
            .cornerRadius(20)
            
            // MARK: Success Message
             if couponApplied {
                 MyMontserratText(
                     text: "Congratulations! You've saved KD 125.0!",
                     fontSize: w * 0.032,
                     color: AppColors.buttonwhatsAppColor,
                     fontWeight: .semibold
                 )
                 .padding(.horizontal) // Match padding of the input field
                 .transition(.opacity.animation(.easeIn(duration: 0.3))) // Smooth transition
             }
        }
    }
}

// MARK: - Preview Provider
struct CouponInputView_Previews: PreviewProvider {
    static var previews: some View {
        CouponInputView()
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color.white) // Ensure white background for contrast
    }
}



struct AddressSectionView: View {
    // State to simulate adding/editing an address
     @State private var showingAddEditAddressSheet = false
    @State private var addressToEdit: MyAddressesView.Address?
    private let w = UIScreen.main.bounds.width
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var router: AppRouter
    var body: some View {
        VStack(alignment: .leading) {
            MyMontserratText(text: "Address", fontSize: w * 0.043, color: TextStyle.Medium24.color, fontWeight: .bold , textAlign: .leading)
              

            if let address = addressToEdit {
                AddressCardView(address: address, editAction: {
                    showingAddEditAddressSheet = true
                })
            } else {
                CustomButton(title: "Add your address",titleColor: AppColors.primary,backgroundColor: AppColors.buttonBgLightColor,fontWeight: .bold ,imageName:"imgLocation") {
                    router.navigate(to: .myAddressView)
                }
            }
        }
        .sheet(isPresented: $showingAddEditAddressSheet) {
                     // This would be your AddEditAddressView
//            MyAddressesView { updatedAddress in
//                if let updatedAddress = updatedAddress {
//                    addressToEdit = updatedAddress
//                }
//                showingAddEditAddressSheet = false
//               // addressToEdit = nil
//            }
        }
        
    }
}



// MARK: - Cart Item Card View
struct CartItemCard: View {
    @Binding var item: Product
    var onDelete: (Product) -> Void
    private let w = UIScreen.main.bounds.width


    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // MARK: Product Image
            Image(item.image)
                .resizable()
                .scaledToFit()
                .padding(w * 0.0212)
                .frame(width: w * 0.174, height: w * 0.174)
                .background(AppColors.cartBgColor)
                .cornerRadius(w * 0.0212)
                //.shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1) // Subtle shadow
                

            // MARK: Product Details
            VStack(alignment: .leading, spacing: 4) {
                MyMontserratText(
                    text: item.name,
            
                    fontSize: w * 0.032, // Adjust font size as per your MyMontserratText
                    
                    color: .black,
                    fontWeight: .bold // Assuming bold for product name
                    
                )
                .lineLimit(1) // Limit to one line
                
                VStack(alignment: .leading,spacing: 4) {
                    HStack(spacing: 4) {
                        MyMontserratText(
                            text: "KD 25.00",
                            fontSize: w * 0.032,
                            color: AppColors.text,
                            fontWeight: .bold
                        )

                        MyMontserratText(
                            text: "KD 26.00",
                            fontSize: w * 0.032,
                            color: AppColors.secondaryText,
                            fontWeight: .regular // Or .light
                        )
                        .strikethrough()

                        //let discount = ((item.originalPrice - item.currentPrice) / item.originalPrice) * 100
                        MyMontserratText(
                            text: "44%",
                            fontSize: w * 0.032,
                            color: AppColors.customRed, // Use your accent color
                            fontWeight: .bold
                        )
                    }

                    MyMontserratText(
                        text: "Size: 5",
                        fontSize: w * 0.032,
                        color: AppColors.secondaryText,
                        fontWeight: .regular
                    )
                }

            
            }

            Spacer()

            // MARK: Actions (Delete & Quantity)
            VStack(alignment: .trailing, spacing: 10) {
                Button(action: {
                    onDelete(item)
                }) {
                    Image("imgDelete")
                        .frame(width: w * 0.043, height: w * 0.043)
                }

                HStack(alignment: .center, spacing: 4) {
                    // Decrement Button
                   // Spacer(minLength: 10)
                    Button(action: {

                    }) {
                        Image(systemName: "minus")
                            .font(.headline) // Small icon size
                            .padding(4)
                            //.background(AppColors.primary)
                            .foregroundColor(AppColors.primary)
                            .clipShape(Circle())
                           
                    }
                    

                    MyMontserratText(
                        text: "1",
                        fontSize:  w * 0.032,
                        color: .black,
                        fontWeight: .semibold
                    )
                    
                    // Increment Button
                    Button(action: {
                        //item.quantity += 1
                    }) {
                        Image(systemName: "plus")
                            .font(.caption) // Small icon size
                            .padding(4)
                            .background(AppColors.primary)
                            .foregroundColor(.white)
                            .clipShape(Circle())
                        
                    }
                   
                    //Spacer(minLength: 10)
                }
                .padding(.horizontal, 2)
                .frame(width: w * 0.171, height:  w * 0.064)
                .background(AppColors.bgPriceColor)
                .cornerRadius(15)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 4, y: 12)
        .overlay {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.black.opacity(0.1), lineWidth: 1)
               
        }
        
    }
}





struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        CartView(fromWare: "ddf")
    }
}

