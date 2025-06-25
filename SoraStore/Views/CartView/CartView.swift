
import SwiftUI
struct CartView: View {
    @State private var couponCode: String = ""
    
    @StateObject private var viewModel = CartVViewModel()
    
    var fromWare: String

    @Environment(\.presentationMode) var presentationMode


    @State private var navigateToNext = false

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @Binding var selectedTab: Int
    @EnvironmentObject var router:AppRouter
    @State var isAddProductStatus: Bool = false
    @State var errorMessage: String = ""
    
    @State private var showDeleteAlert = false
    @State private var selectedProductId: Int? = nil
    @State private var selectedIndex: Int? = nil
    @State private var showPayment = false
    @State private var gotoPaymentScreen = false
    
    
   
    
    var body: some View {
        VStack () {
            HStack {
                if fromWare == "showBackButton" {
                    BackButton()
                    Spacer()

                }
                
                MyMontserratText(text: "Cart", fontSize: w * 0.1, color: .black, fontWeight: .bold) // responsive font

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
            .padding(.top, 10)
            Spacer()
            if viewModel.isLoading {
                ScrollView {
                    ForEach(0..<8, id: \.self) { index in
                        CartItemView { _, _ in } onDelete: {_ in}
                    }
                }
             
                Spacer()

            } else if !viewModel.errorMessage.isEmpty {
                CardEmptyView()
                Spacer()
            } else if let cardResponse = viewModel.cartResponseModel?.data, cardResponse.cartId == nil {
                CardEmptyView()
                Spacer()
            } else if let cardResponse = viewModel.cartResponseModel?.data, let cardList = cardResponse.products, !cardList.isEmpty {
                ScrollView {
                    VStack {
                             // Cart Items List
                        VStack {
                            ForEach(cardList, id: \.id) { product in
                                CartItemView(
                                    product: product,
                                    onQuantityChange: { productId, newQuantity in
                                        if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
                                            if SessionManager.shared.isGuest {
                                                Task {
                                                    updateGuestCard(productId: productId.description, index: index, newQuantity: newQuantity)
                                                }
                                            } else if SessionManager.shared.isLoggedIn {
                                                print("Product \(productId): New quantity \(newQuantity)")
                                                Task {
                                                    await updateQuantity(quantity: newQuantity.description, productId: productId.description,index: index)
                                                }
                                            }
                                        }
                                    },
                                    onDelete: { productId in
                                        if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
                                            showDeleteAlert = true
                                            selectedIndex = index
                                            selectedProductId = productId
                                        }
                                    }
                                )
                                .swipeActions {
                                          Button(role: .destructive) {
                                              if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == product.id }) {
                                                  viewModel.cartResponseModel?.data?.products?.remove(at: index)
                                              }
                                          } label: {
                                              Label("Delete", systemImage: "trash")
                                          }
                                }
                            }
                            .onDelete(perform: { indexSet in
                                viewModel.cartResponseModel?.data?.products?.remove(atOffsets: indexSet)
                            })
                            .listRowSeparator(.hidden)
                        }
                             
                        VStack () {
                           
                           // AddressSectionView()
                            
                            couponCodeApply()
                            
                            if let cardInfo = viewModel.cartResponseModel?.data?.calculations, !cardInfo.totalItems.isEmpty {
                                priceSummaryView(cardInfo)
                            }
                            
                            //Payment success and failed
                            CustomButton(title: "Continue", height: w * 0.16) {
                                // Add navigation action if needed
                                showPayment = true
                            }
                            .sheet(isPresented: $showPayment) {
                                          MyFatoorahPaymentView(
                                              amount: viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0,
                                              onSuccess: { invoiceID, transactionID in
                                                  print("🎉 Payment Completed Successfully")
                                                  showPayment = false
                                                  Task {
                                                      paymentSuccessAndFailed(paynebtStatus: "success", transactionId: transactionID ?? "")
                                                  }
                                                 
                                              },
                                              onFailure: { errorMessage, invoiceID, transactionID in
                                                     print("Payment failed with error: \(errorMessage)")
                                                         if let invoiceID = invoiceID {
                                                             print("Invoice ID: \(invoiceID)")
                                                             Task {
                                                                  paymentSuccessAndFailed(paynebtStatus: "failed", transactionId: invoiceID)
                                                             }
                                                         }
                                                         if let transactionID = transactionID {
                                                             print("Transaction ID from failure: \(transactionID)")
                                                             Task {
                                                                  paymentSuccessAndFailed(paynebtStatus: "failed", transactionId: transactionID )
                                                             }
                                                         } else {
                                                             print("No transaction ID available.")
                                                             Task {
                                                                  paymentSuccessAndFailed(paynebtStatus: "failed", transactionId:"")
                                                             }
                                                         }
                                                  showPayment = false
                                                 
                                              }
                                          )
                                      }
                            .listRowSeparator(.hidden)
                        }
                    }
                    Spacer()
                    
                }
                .scrollIndicators(.hidden)
               
            } else {
                CardEmptyView()
                Spacer()
            }
 
         }.padding(.horizontal, h * 0.02)
            .onAppear {
                Task {
                    if SessionManager.shared.isGuest {
                        await viewModel.getGuestCartList()
                    } else if SessionManager.shared.isLoggedIn {
                        await viewModel.getCartList()
                    }
                }
            }
            .navigationBarBackButtonHidden()
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.white
                    .frame(height: 0)
                    .background(Color.white)
                    .padding(.horizontal, h * 0.02)
            }
            .toast(
               message: errorMessage,
               image: nil,
               backgroundColor: .black,
               isShowing: $isAddProductStatus
         )
            .alert(isPresented: $showDeleteAlert) {
             Alert(
                 title: Text("Delete Product"),
                 message: Text("Are you sure you want to remove this product from your cart?"),
                 primaryButton: .destructive(Text("Delete")) {
                     if let id = selectedProductId {
                         
                         
                         if SessionManager.shared.isGuest {
                             Task {
                                 let isDeleted = CoreDataManager.shared.deleteCardProduct(productId: id.description)
                                 
                                 if isDeleted {
                                     print("Product deleted successfully.")
                                    
                                     viewModel.cartResponseModel?.data?.products?.remove(at: selectedIndex ?? 0)
                                 } else {
                                     print("Failed to delete the product.")
                                 }
                             }
                          
                         } else if SessionManager.shared.isLoggedIn {
                             Task {
                                 await deleteProduct(id: id, index: selectedIndex ?? 0)
                             }
                         }
                       
                     }
                 },
                 secondaryButton: .cancel()
             )
         }
          
    }
    
    func updateGuestCard(productId:String, index:Int, newQuantity:Int) {
        if let quantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) {
            print("Already in cart: quantity = \(quantity)")
            CoreDataManager.shared.updateCartItemQuantity(productId: productId.description, quantity: quantity + 1)
        } else {
            print("First time adding")
            CoreDataManager.shared.addCartItem(productId: productId.description, quantity: 1)
        }
        viewModel.cartResponseModel?.data?.products?[index].quantity = newQuantity.description
    }
    
    func updateQuantity(quantity: String, productId: String, index:Int) async {
         isAddProductStatus = false
        errorMessage = ""
        
        await self.viewModel.updateQuantity(quantity: quantity, productId: productId) { response, error in
            
            if response?.status ?? false {
                errorMessage = response?.message ?? ""
                viewModel.cartResponseModel?.data?.products?[index].quantity = quantity
            } else {
                isAddProductStatus = true
                errorMessage = error ?? ""
            }
        }
    }
    
    func applyCouponCode(couponCode: String) async {
         isAddProductStatus = false
        errorMessage = ""
        await self.viewModel.applyCouponCode(couponCode: couponCode) { response, error in
             isAddProductStatus = true
            if response?.status ?? false {
                errorMessage = response?.message ?? ""
            } else {
                isAddProductStatus = true
                errorMessage = error ?? ""
            }
        }
    }

    // Delete product action
    func deleteProduct(id productId: Int , index: Int) async {
        isAddProductStatus = false
        errorMessage = ""
        // Validate index before making API call
            guard let products = viewModel.cartResponseModel?.data?.products,
                  (0..<products.count).contains(index) else {
                isAddProductStatus = true
                errorMessage = "Invalid product index"
                return
            }
            
            // Check if removing the last product
            let isLastProduct = products.count == 1 && index == 0
       
        await self.viewModel.deleteProduct(productId: productId.description) { response, error in
            isAddProductStatus = true
           if response?.status ?? false {
               errorMessage = response?.message ?? ""
               
               // Remove product at index
                           viewModel.cartResponseModel?.data?.products?.remove(at: index)
                           // Handle empty cart case
                           if isLastProduct {
                               viewModel.cartResponseModel?.data?.products = []
                               viewModel.cartResponseModel?.data?.calculations = nil // Optional: Reset calculations
                               // Additional logic for empty cart (e.g., update UI state)
                           } else {
                               self.viewModel.cartResponseModel?.data?.calculations = response?.data?.calculations
                           }
               // viewModel.cartResponseModel?.data?.products?.remove(at: index)
           } else {
               isAddProductStatus = true
               errorMessage = error ?? ""
           }
        }
    }
    
    fileprivate func CardEmptyView() -> EmptyCartView {
        return EmptyCartView {
            if fromWare == "showBackButton" {
                router.navigateBack()
                router.navigateBack()
                
                selectedTab = 0
               // router.setRoot(.mainApp)
            } else {
                selectedTab = 0
            }
            
        }
    }
    
    func paymentSuccessAndFailed(paynebtStatus:String,transactionId:String) -> Task<(), Never> {
        return Task {
            await self.viewModel.checkoutCard(paynebtStatus: paynebtStatus,transactionId: transactionId, amount: viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0 , address_id: "1") { status in
               // gotoPaymentScreen = true
                let payment = PaymentResponseModel(orderId: viewModel.cartResponseModel?.data?.cartId ?? "" , transaction: String(transactionId), amount: viewModel.cartResponseModel?.data?.calculations?.totalAmount ?? "", totalProduct: viewModel.cartResponseModel?.data?.calculations?.totalItems ?? "", paymentStatus: paynebtStatus)
                router.navigate(to: .paymentSuccess(payment: payment))
            }
        }
    }
    
    
    //UI Cart
    fileprivate func priceSummaryView(_ cardInfo: CartCalculationsModel) -> some View {
        return VStack(spacing: 10) {
            HStack {
                CartPriceView(text: "Price (\(cardInfo.totalItems) Items)")
                Spacer()
                CartPriceView(text: cardInfo.subTotal)
            }
            
            HStack {
                CartPriceView(text: "Discount (\(cardInfo.couponDiscountPercent ?? "0.0%"))")
                Spacer()
                CartPriceView(text: cardInfo.discount)
            }
            
            HStack {
                CartPriceView(text: "Delivery Charges")
                Spacer()
                CartPriceView(text: cardInfo.deliveryCharges)
            }
            Divider()
            
            HStack {
                MyMontserratText(text: "Total Amount", color: .black, fontWeight: .bold)
                Spacer()
                MyMontserratText(text: cardInfo.totalAmount, color: .black, fontWeight: .bold)
            }
            Divider()
            
            HStack {
                MyMontserratText(text: cardInfo.discountMessage ?? "", fontSize: w * 0.04, color: AppColors.successColour, fontWeight: .medium, isItalic: true)
                    .lineSpacing(TextStyle.Medium14.lineHeight)
                    .kerning(TextStyle.Medium14.letterSpacing)
                Spacer()
            }
        }
        .padding(.top , 8)
    }
    
    
    fileprivate func couponCodeApply() -> VStack<TupleView<(some View, some View)>> {
        return VStack(alignment: .leading) {
            MyMontserratText(text: "Coupon Code", fontSize: w * 0.043, color: TextStyle.Medium24.color, fontWeight: .bold , textAlign: .leading)
                .kerning(TextStyle.Medium24.letterSpacing)
                .foregroundColor(TextStyle.Medium24.color)
                .listRowSeparator(.hidden)
            
            
            HStack {
                // Coupon Code Text Field
                TextField("Code (Optional)", text: $couponCode)
                    .onChange(of: couponCode) { oldvalue ,newValue in
                        // Convert the input text to uppercase
                        couponCode = newValue.uppercased()
                    }
                    .padding(15)
                    .cornerRadius(10)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.black)
                    .frame(height: 60)
                
                // Apply Button
                Button(action: {
                    // Apply coupon code action here
                    print("Applying coupon code: \(couponCode)")
                    Task {
                        await applyCouponCode(couponCode: couponCode)
                    }
                    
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
        }
    }

}

struct AddressSectionView: View {
    // State to simulate adding/editing an address
     @State private var showingAddEditAddressSheet = false
     @State private var addressToEdit: AddressModel?
   
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(alignment: .leading) {
            MyMontserratText(text: "Address", fontSize: w * 0.043, color: TextStyle.Medium24.color, fontWeight: .bold , textAlign: .leading)
              

            if let address = addressToEdit {
                AddressCardView(address: address, editAction: {
                    showingAddEditAddressSheet = true
                })
            } else {
                CustomButton(title: "Add your address",imageName:"imgLocation") {
                    
                }
            }
        }
        .sheet(isPresented: $showingAddEditAddressSheet) {
                     // This would be your AddEditAddressView
            MyAddressesView { updatedAddress in
                if let updatedAddress = updatedAddress {
                    addressToEdit = updatedAddress
                }
                showingAddEditAddressSheet = false
               // addressToEdit = nil
            }
        }
        
    }
}


struct CartItemView: View {
    var product: CartProductModel? // Product is now optional
    let onQuantityChange: ((_ productId: Int, _ newQuantity: Int) -> Void)?
    let onDelete: ((_ productId: Int) -> Void)?
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        // Safely unwrap product at the top level
        // This dramatically simplifies subsequent expressions
        if let product = product {
            HStack(alignment: .center, spacing: 15) {
                // MARK: - Product Image Section
                ZStack {
                    AsyncImage(url: URL(string: product.images)) { phase in
                        switch phase {
                        case .empty:
                            // Apply shimmer effect when the image is loading
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.3)) // Placeholder background for shimmer
                                .frame(width: 80, height: 70)
                                .shimmer() // Apply the shimmer effect
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                        case .failure:
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.gray)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(width: 80, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                // MARK: - Product Details Section
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        MyMontserratText(text: product.name,
                                         fontSize: 16,
                                         color: .primary, fontWeight: .medium)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .overlay(
                                Group {
                                    // Now, we check product.name.isEmpty directly
                                    if product.name.isEmpty {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.gray.opacity(0.2))
                                            .frame(height: 16)
                                            .shimmer()
                                    }
                                }
                            )
                        Spacer()
                        Button {
                            onDelete?(product.id)
                        } label: {
                            Image("imgDelete")
                                .resizable()
                                .frame(width: 24, height: 24)
                                .foregroundColor(.primary)
                        }

                    }

                    HStack(spacing: 6) {
                        MyMontserratText(text: product.discountedPrice,
                                         color: Color.gray,
                                         fontWeight: .medium)
                            .strikethrough()
                            .overlay(
                                Group {
                                    // Direct check
                                    if product.discountedPrice.isEmpty {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.gray.opacity(0.2))
                                            .frame(width: 60, height: 14)
                                            .shimmer()
                                    }
                                }
                            )

                        MyMontserratText(text: product.price,
                                         color: AppColors.primary,
                                         fontWeight: .medium)
                            .overlay(
                                Group {
                                    // Direct check
                                    if product.price.isEmpty {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(AppColors.primary.opacity(0.2))
                                            .frame(width: 50, height: 14)
                                            .shimmer()
                                    }
                                }
                            )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Quantity Controls
                    HStack(spacing: 0) {
                        Button(action: {
                            if let currentQuantity = Int(product.quantity), currentQuantity > 1 {
                                onQuantityChange?(product.id, currentQuantity - 1)
                            }
                        }) {
                            MyMontserratText(text: "-", color: Color.white, fontWeight: .medium)
                                .frame(width: 26, height: 26)
                                .background(AppColors.categoryYellow)
                                .clipShape(Circle())
                                .font(.system(size: 20, weight: .bold))
                                .padding(.top ,2)
                                .padding(.bottom ,2)
                        }
                        // Use the unwrapped product directly
                        .disabled((Int(product.quantity) ?? 0) <= 1)

                        MyMontserratText(text: product.quantity,
                                         color: Color.white,
                                         fontWeight: .medium)
                            .font(.body)
                            .frame(minWidth: 30, alignment: .center)
                            .background(AppColors.primary)
                            .cornerRadius(5)
                        

                        Button(action: {
                            if let currentQuantity = Int(product.quantity) {
                                onQuantityChange?(product.id, currentQuantity + 1)
                            }
                        }) {
                            MyMontserratText(text: "+", color: Color.white, fontWeight: .medium)
                                .frame(width: 26, height: 26)
                                .background(AppColors.categoryYellow)
                                .clipShape(Circle())
                                .font(.system(size: 20, weight: .bold))
                                .padding(.top ,2)
                                .padding(.bottom ,2)
                        }
                    }
                    .padding(.horizontal, 5)
                    .background(AppColors.primary)
                    .cornerRadius(25)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
                   .background(Color.white)
                   .cornerRadius(12)
                   .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                   .overlay(
                       RoundedRectangle(cornerRadius: 12)
                           .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                   )
        } else {
            // Placeholder for when product is nil, showing a full shimmer
            ShimmerPlaceholderView()
        }
    }
}




// MARK: - ShimmerPlaceholderView (New Helper View)
struct ShimmerPlaceholderView: View {
    var body: some View {
        HStack(alignment: .center, spacing: 15) {
            // Image Placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 80, height: 70)
                .shimmer()

            // Details Section Placeholder
            VStack(alignment: .leading, spacing: 5) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 150, height: 16) // Placeholder for name
                    .shimmer()

                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 60, height: 14) // Placeholder for discounted price
                        .shimmer()
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.primary.opacity(0.2))
                        .frame(width: 50, height: 14) // Placeholder for price
                        .shimmer()
                }

                RoundedRectangle(cornerRadius: 25) // Placeholder for quantity controls
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 100, height: 30)
                    .shimmer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Delete Button Placeholder
            Circle()
                .fill(Color.red.opacity(0.2))
                .frame(width: 30, height: 30)
                .shimmer()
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
        CartView(fromWare: "ddf", selectedTab: .constant(0))
    }
}

