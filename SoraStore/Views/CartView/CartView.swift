
import SwiftUI
struct CartView: View {
    @State private var couponCode: String = ""
    
    @StateObject private var viewModel = CartVViewModel()
    
    var fromWare: String

    @Environment(\.presentationFlow) var presentationFlow // Corrected from presentationMode
    @Environment(\.dismiss) var dismiss // Modern way to dismiss views


    @State private var navigateToNext = false

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @Binding var selectedTab: Int
    @EnvironmentObject var router:AppRouter
    @State var isAddProductStatus: Bool = false
    @State var errorMessage: String = ""
    
   // @State private var showDeleteAlert = false
    @State private var selectedProductId: Int? = nil
    @State private var selectedIndex: Int? = nil
    @State private var showPayment = false
    @State private var gotoPaymentScreen = false
    @State private var showCustomDeleteConfirmation = false
    @State private var productToDelete: CartProductModel?
    
    var body: some View {
        // Use a ZStack to layer the header on top of the scrollable content
        ZStack(alignment: .top) {
            // MARK: Scrollable Content
            ScrollView {
                VStack(spacing: 0) { // Remove top padding from this VStack
                    // Add padding to push content below the fixed header
                    // This creates space for the header that is *not* part of the scroll view's content.
                    Spacer()
                        .frame(height: h * 0.10) // Adjust this height based on your header's actual height
                    
                    if viewModel.isLoading {
                        ForEach(0..<8, id: \.self) { index in
                            CartItemView { _, _ in } onDelete: {_ in}
                        }
                    } else if !viewModel.errorMessage.isEmpty || viewModel.cartResponseModel?.data?.cartId == nil {
                        // Combined empty cart conditions
                        CardEmptyView()
                    } else if let cardResponse = viewModel.cartResponseModel?.data, let cardList = cardResponse.products, !cardList.isEmpty {
                        // Cart Items List
                        VStack {
                            ForEach(cardList, id: \.id) { product in
                                Button {
                                    router.navigate(to: .productDetailView(productId: product.id))
                                } label: {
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
                                                if SessionManager.shared.isGuest {
                                                    Task {
                                                        let isDeleted = CoreDataManager.shared.deleteCardProduct(productId: productId.description)
                                                        if isDeleted {
                                                            print("Product deleted successfully (Guest).")
                                                            viewModel.cartResponseModel?.data?.products?.remove(at: index)
                                                            await viewModel.getGuestCartList()
                                                        } else {
                                                            print("Failed to delete the product (Guest).")
                                                        }
                                                    }
                                                } else if SessionManager.shared.isLoggedIn {
                                                    Task {
                                                        await deleteProduct(id: productId, index: index)
                                                    }
                                                }
                                                
//                                                self.productToDelete =  self.viewModel.cartResponseModel?.data?.products?[index]
//                                                selectedIndex = index
//                                                showCustomDeleteConfirmation = true
                                            }
                                        }
                                    )
                                }
                            }
                            // .onDelete is for List, not VStack directly. Swipe actions are preferred.
                            // .onDelete(perform: { indexSet in
                            //    viewModel.cartResponseModel?.data?.products?.remove(atOffsets: indexSet)
                            // })
                            // .listRowSeparator(.hidden) // This is for List, not VStack
                        }
                        
                        // Coupon Code Section
                        couponCodeApply()
                            .padding(.top, 16) // Add some space above coupon section
                        
                        // Price Summary Section
                        if let cardInfo = viewModel.cartResponseModel?.data?.calculations {
                            priceSummaryView(cardInfo)
                                .padding(.vertical, 16) // Add some space around price summary
                        }
                        
                        // Continue Button
                        CustomButton(title: "Checkout", height: w * 0.16, fontWeight: .medium) {
                           // showPayment = true
                            Task {
                                 paymentSuccessAndFailed(paynebtStatus: "success", transactionId: "123456")
                            }
                        }
                        .padding(.vertical, 20) // Padding for the button
                    } else {
                        // Fallback for any other empty state
                        CardEmptyView()
                    }
                }
                .padding(.horizontal, h * 0.02) // Apply horizontal padding to the scrollable content
                .scrollIndicators(.hidden)
            }
            
            // MARK: Fixed Header
            VStack(spacing: 0) { // Ensures no extra space within header
                HStack {
                    if fromWare == "showBackButton" {
                        BackButton()
                        Spacer()
                    }
                    
                    MyMontserratText(text: "Cart", fontSize: w * 0.05, color: .black, fontWeight: .bold)
                    
                    Spacer()
                    
                    Button(action: {
                        router.navigate(to: .notificationView)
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
                .padding(.horizontal, h * 0.02) // Match horizontal padding of main content
                .background(Color.white.ignoresSafeArea(.container, edges: .top)) // Extend background into safe area
            }
            .frame(maxWidth: .infinity) // Ensures header stretches across width
            
            if showCustomDeleteConfirmation {
                CustomDeleteConfirmationView(
                    isShowing: $showCustomDeleteConfirmation,
                    productName: productToDelete?.name ?? "this product"
                ) {
                    // This closure is called when 'Yes, Remove It' is tapped
                    if let id = productToDelete?.id, let index = selectedIndex {
                        if SessionManager.shared.isGuest {
                            Task {
                                let isDeleted = CoreDataManager.shared.deleteCardProduct(productId: id.description)
                                if isDeleted {
                                    print("Product deleted successfully (Guest).")
                                    viewModel.cartResponseModel?.data?.products?.remove(at: index)
                                    await viewModel.getGuestCartList()
                                } else {
                                    print("Failed to delete the product (Guest).")
                                }
                            }
                        } else if SessionManager.shared.isLoggedIn {
                            Task {
                                await deleteProduct(id: id, index: index)
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            Task {
                if SessionManager.shared.isGuest {
                    await viewModel.getGuestCartList()
                } else if SessionManager.shared.isLoggedIn {
                    await viewModel.getCartList()
                }
            }
        }
        .navigationBarBackButtonHidden(true) // Hide SwiftUI's default back button if present
        // .safeAreaInset(edge: .top, alignment: .center, spacing: 0) { // This is no longer needed in this setup
        //     Color.white
        //         .frame(height: 0)
        //         .background(Color.white)
        //         .padding(.horizontal, h * 0.02)
        // }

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
                    if let invID = invoiceID {
                        print("Invoice ID: \(invID)")
                        Task {
                            paymentSuccessAndFailed(paynebtStatus: "failed", transactionId: invID)
                        }
                    } else if let transID = transactionID {
                        print("Transaction ID from failure: \(transID)")
                        Task {
                            paymentSuccessAndFailed(paynebtStatus: "failed", transactionId: transID)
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
    }
    
    // ... (rest of your functions: updateGuestCard, updateQuantity, applyCouponCode, deleteProduct, CardEmptyView, paymentSuccessAndFailed, priceSummaryView, couponCodeApply) ...
    
    func updateGuestCard(productId:String, index:Int, newQuantity:Int) {
        // ... (existing logic) ...
        if let quantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) {
            print("Already in cart: quantity = \(quantity)")
            CoreDataManager.shared.updateCartItemQuantity(productId: productId.description, quantity: newQuantity) // Use newQuantity directly
        } else {
            print("First time adding")
            CoreDataManager.shared.addCartItem(productId: productId.description, quantity: newQuantity) // Use newQuantity directly
        }
        viewModel.cartResponseModel?.data?.products?[index].quantity = newQuantity.description
        Task { await viewModel.getGuestCartList() } // Refresh cart after local update
    }
    
    func updateQuantity(quantity: String, productId: String, index:Int) async {
        isAddProductStatus = false
        errorMessage = ""
        
        await self.viewModel.updateQuantity(quantity: quantity, productId: productId) { response, error in
            
            if response?.status ?? false {
                errorMessage = response?.message ?? ""
                // No need to set quantity locally here if API response is true,
                // as getCartList will refresh the whole model
                 viewModel.cartResponseModel?.data?.products?[index].quantity = quantity
              //  Task { await viewModel.getCartList() } // Refresh cart after successful API update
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
                self.couponCode = ""
                viewModel.cartResponseModel?.data?.calculations = response?.data?.calculations
               // Task { await viewModel.getCartList() } // Refresh cart after coupon applied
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
        
        await self.viewModel.deleteProduct(productId: productId.description) { response, error in
            isAddProductStatus = true
            if response?.status ?? false {
                errorMessage = response?.message ?? ""
                
                // Instead of direct removal, refresh the entire cart state from API
                // This ensures consistency with backend after deletion.
                
                if viewModel.cartResponseModel?.data?.products?.count ?? 0 <= 0 {
                    viewModel.cartResponseModel?.data = nil
                } else {
                    viewModel.cartResponseModel?.data?.products?.remove(at: index)
                    viewModel.cartResponseModel?.data?.calculations = response?.data?.calculations
                }
                
                //Task { await viewModel.getCartList() }
                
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
                // router.navigateBack() // Only navigate back once unless explicitly needed
                selectedTab = 0
            } else {
                selectedTab = 0
            }
            
        }
    }
    
    func paymentSuccessAndFailed(paynebtStatus:String,transactionId:String) -> Task<(), Never> {
        return Task {
            await self.viewModel.checkoutCard(paynebtStatus: paynebtStatus,transactionId: transactionId, amount: viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0 , address_id: "1") { status in
                let payment = PaymentResponseModel(orderId: viewModel.cartResponseModel?.data?.cartId ?? "" , transaction: String(transactionId), amount: viewModel.cartResponseModel?.data?.calculations?.totalAmount ?? "", totalProduct: viewModel.cartResponseModel?.data?.calculations?.totalItems ?? "", paymentStatus: paynebtStatus)
                router.navigate(to: .paymentSuccess(payment: payment))
            }
        }
    }
    
    //UI Cart
    fileprivate func priceSummaryView(_ cardInfo: CartCalculationsModel) -> some View {
        return VStack(spacing: 10) {
            HStack {
                CartPriceView(text: "Price (\(cardInfo.totalItems ?? "") Items)")
                Spacer()
                CartPriceView(text: cardInfo.subTotal ?? "0.00") // Provide default
            }
            
            HStack {
                CartPriceView(text: "Discount (\(cardInfo.couponDiscountPercent ?? "0.0%"))")
                Spacer()
                CartPriceView(text: cardInfo.discount ?? "0.00") // Provide default
            }
            
            HStack {
                CartPriceView(text: "Delivery Charges")
                Spacer()
                CartPriceView(text: cardInfo.deliveryCharges ?? "0.00") // Provide default
            }
            Divider()
            
            HStack {
                MyMontserratText(text: "Total Amount", color: .black, fontWeight: .bold)
                Spacer()
                MyMontserratText(text: cardInfo.totalAmount ?? "0.0", color: .black, fontWeight: .bold)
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
                // .listRowSeparator(.hidden) // This is for List, not VStack
            
            
            HStack {
                // Coupon Code Text Field
                TextField("Code (Optional)", text: $couponCode)
                    .onChange(of: couponCode) { oldvalue ,newValue in
                        // Convert the input text to uppercase
                        couponCode = newValue
                    }
                    .padding(15)
                    .cornerRadius(10)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.black)
                    .frame(height: 60)
                
                // Apply Button
                Button(action: {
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
    var product: CartProductModel?
    let onQuantityChange: ((_ productId: Int, _ newQuantity: Int) -> Void)?
    let onDelete: ((_ productId: Int) -> Void)?

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width

    var body: some View {
        if let product = product {
            HStack(alignment: .center, spacing: 15) {
                // MARK: - Product Image
                ZStack {
                    AsyncImage(url: URL(string: product.images ?? "")) { phase in
                        switch phase {
                        case .empty:
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 80, height: 70)
                                .shimmer()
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

                // MARK: - Product Info
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        MyMontserratText(
                            text: product.name ?? "",
                            fontSize: 16,
                            color: .primary,
                            fontWeight: .medium
                        )
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Spacer()

                        Button {
                            onDelete?(product.id ?? 0)
                        } label: {
                            Image("imgDelete")
                                .resizable()
                                .frame(width: 24, height: 24)
                                .foregroundColor(.primary)
                        }
                    }

                    HStack(spacing: 6) {
                        MyMontserratText(
                            text: product.discounted_price ?? "",
                            color: AppColors.primary,
                            fontWeight: .bold
                        )
                       

                        MyMontserratText(
                            text: product.price ?? "",
                            color: Color.gray,
                            fontWeight: .regular
                        ) .strikethrough()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // MARK: - Quantity Controls
                    HStack(spacing: 0) {
                        Button(action: {
                            if let currentQty = Int(product.quantity ?? "0"), currentQty > 1 {
                                onQuantityChange?(product.id ?? 0, currentQty - 1)
                            }
                        }) {
                            MyMontserratText(text: "-", color: .white, fontWeight: .medium)
                                .frame(width: 26, height: 26)
                                .background(AppColors.categoryYellow)
                                .clipShape(Circle())
                                .font(.system(size: 20, weight: .bold))
                                .padding(.vertical, 2)
                        }
                        .disabled((Int(product.quantity ?? "0") ?? 0) <= 1)

                        MyMontserratText(
                            text: product.quantity ?? "0",
                            color: .white,
                            fontWeight: .medium
                        )
                        .font(.body)
                        .frame(minWidth: 30, alignment: .center)
                        .background(AppColors.primary)
                        .cornerRadius(5)

                        Button(action: {
                            if let currentQty = Int(product.quantity ?? "0") {
                                if Int(product.available_stock ?? "0") ?? 0 <= currentQty {
                                    SnackBarManager.shared.show(
                                           title: "Quantity Limit Reached",
                                           message: "Only \(product.available_stock ?? "0") items are available for this product.", // Changed message to indicate stock limit
                                           type: .error // Assuming a .error type exists for visual indication of a problem
                                       )
                                } else {
                                    onQuantityChange?(product.id ?? 0, currentQty + 1)
                                }
                            }
                        }) {
                            MyMontserratText(text: "+", color: .white, fontWeight: .medium)
                                .frame(width: 26, height: 26)
                                .background(AppColors.categoryYellow)
                                .clipShape(Circle())
                                .font(.system(size: 20, weight: .bold))
                                .padding(.vertical, 2)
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

// Dummy for @Environment(\.presentationFlow) or other missing types if needed for compilation
private struct PresentationFlowKey: EnvironmentKey {
    static let defaultValue: (() -> Void)? = nil
}

extension EnvironmentValues {
    var presentationFlow: (() -> Void)? {
        get { self[PresentationFlowKey.self] }
        set { self[PresentationFlowKey.self] = newValue }
    }
}
