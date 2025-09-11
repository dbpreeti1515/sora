
import SwiftUI
struct CartView: View {
    @State private var couponCodes: String = ""
    @State private var couponApplied: Bool = false

    @State private var userAddress: AddressModel? = nil
    @StateObject private var viewModel = CartVViewModel()
    @StateObject private var globalViewModel = GlobalApisViewModel()
    @StateObject private var store = ProductStore.shared
    @StateObject private var vm = DebounceVM()
    
    var fromWare: String

    @Environment(\.presentationFlow) var presentationFlow // Corrected from presentationMode
    @Environment(\.dismiss) var dismiss // Modern way to dismiss views


    @State private var navigateToNext = false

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
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false

    var body: some View {
  
        // MARK: Scrollable Content
            VStack {
                Group {
                    if fromWare == "showBackButton" {
                        HeaderView(title: "Cart")
                    } else {
                        HeaderTitleView(title: "Cart")
                    }
                }
                ZStack{
                    ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) { // Remove top padding from this VStack
                        
                        if viewModel.isLoading {
                            VStack(spacing: 12) {
                                ForEach(0..<8, id: \.self) { index in
                                    CartItemView { _, _ in } onDelete: {_ in}
                                }
                            }
                          
                        } else if !viewModel.errorMessage.isEmpty || viewModel.cartResponseModel?.data?.cartId == nil {
                            // Combined empty cart conditions
                            EmptyCartView(seletedToAdd: $selectedTab,fromWare: fromWare)
                        } else if let cardResponse = viewModel.cartResponseModel?.data, let cardList = cardResponse.products, !cardList.isEmpty {
                            // Cart Items List
                            VStack(spacing: 24) {
                           
                                VStack {
                                    HStack {
                                        MyMontserratText(text: "Products", fontSize: w * 0.0427, color: TextStyle.Medium24.color, fontWeight: .bold)
                                        Spacer()
                                    }
                                    
                                ForEach(cardList, id: \.uuid) { product in
                               
                                        CartItemView(
                                            product: product,
                                            onQuantityChange: { productId, newQuantity in
                                                if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
                                                    if SessionManager.shared.isGuest {
                                                        Task {
                                                            updateGuestCard(productId: productId.description, index: index, newQuantity: newQuantity)
                                                            BottomViewModel.shared.cartItemCount = CoreDataManager.shared.getTotalCartQuantity()
                                                        }
                                                    } else if SessionManager.shared.isLoggedIn {
                                                        print("Product \(productId): New quantity \(newQuantity)")
                                                        Task {
                                                            await updateQuantity(quantity: newQuantity.description, productId: productId.description,index: index)
                                                            store.addOrUpdateProduct(productId: productId.description, count: newQuantity, favourite: false)
                                                            await globalViewModel.getCartCount()
                                                        }
                                                    }
                                                }
                                            },
                                            onDelete: { productId in
                                                if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
                                                    if SessionManager.shared.isGuest {
                                                        Task {
                                                            let isDeleted = CoreDataManager.shared.deleteCardProduct(productId: productId.description)
                                                            
                                                         if isDeleted  {
                                                                print("Product deleted successfully (Guest).")
                                                                viewModel.cartResponseModel?.data?.products?.remove(at: index)
                                                               BottomViewModel.shared.cartItemCount = CoreDataManager.shared.getTotalCartQuantity()
                                                             
                                                                await viewModel.getGuestCartList()
                                                             
                                                            } else {
                                                                print("Failed to delete the product (Guest).")
                                                            }
                                                        }
                                                    } else if SessionManager.shared.isLoggedIn {
                                                        Task {
                                                            store.addOrUpdateProduct(productId: productId.description, count: 0, favourite: false)
                                                            
                                                            await deleteProduct(id: productId, index: index)
                                                            await globalViewModel.getCartCount()
                                                           
                                                          
                                                        }
                                                    }
                                                    
                                                    //                                                self.productToDelete =  self.viewModel.cartResponseModel?.data?.products?[index]
                                                    //                                                selectedIndex = index
                                                    //                                                showCustomDeleteConfirmation = true
                                                }
                                            }
                                        )
                                        .onTapGesture {
                                            router.navigate(to: .productDetailView(productId: product.id))
                                        }
                                       // .id(UUID())
                                    
                                }
                            }
                                // Address Section
                                AddressSectionView(addressToEdit: $userAddress)
                                
                                if let calculations = cardResponse.calculations {
                                    // Coupon Code Section
                                    CouponInputView(
                                                couponCode: $couponCodes,
                                                couponApplied: $couponApplied,
                                                calculation: calculations
                                            ) {
                                                Task {
                                                    await viewModel.applyCouponCode(couponCode: couponCodes) { response, error in
                                                        if response?.status == true {
                                                            if couponCodes == "" {
                                                                self.couponApplied = false
                                                            } else {
                                                                self.couponApplied = true
                                                            }
                                                            
                                                        } else {
                                                            self.couponApplied = false
                                                            //self.alertMessage = response?.message ?? "Invalid coupon."
                                                            //self.showAlert = true
                                                        }
                                                    }
                                                }
                                            }
                                }
                                
                                
                                // Price Summary Section
                                if let cardInfo = viewModel.cartResponseModel?.data?.calculations {
                                    priceSummaryView(cardInfo)
                                }
                                
                                // Continue Button
                                CustomButton(title: "Checkout", height: w * 0.16, fontWeight: .bold) {
                                    vm.tapped = true
                                    let outOfStockProduct = viewModel.cartResponseModel?.data?.products?.first { product in
                                        return Int(product.available_stock ?? "0") ?? 0 < Int(product.quantity ?? "0") ?? 0
                                    }

                                    if let outOfStock = outOfStockProduct {
                                        print("Out of stock product found: \(outOfStock)")
                                        if localizationManager.currentLanguage == "ar" {
                                            SnackBarManager.shared.show(
                                                title:"", // Clear, concise title
                                                message: "عذراً، المنتج \(outOfStock.name ?? "هذا المنتج") غير متوفر حالياً في المخزون. يرجى المحاولة لاحقاً.", // Action-oriented and polite message
                                                type: .warning
                                            )
                                            return
                                            
                                           } else {
                                               SnackBarManager.shared.show(
                                                   title:"", // Clear, concise title
                                                   message: "Sorry, the product \(outOfStock.name ?? "this product") is currently out of stock. Please try again later.", // Action-oriented and polite message
                                                   type: .warning
                                               )
                                               return
                                           }
                                    }
                                    
                                  
                                    
                                    if SessionManager.shared.isLoggedIn {
                                        if userAddress?.id == nil {
                                            SnackBarManager.shared.show(
                                                title: "AddressRequired", // Clear, concise title
                                                message: "msgAddressReq", // Action-oriented and polite message
                                                type: .warning
                                            )
                                            return
                                        }
                                    } else if SessionManager.shared.isGuest {
                                        if userAddress?.id == nil {
                                            SnackBarManager.shared.show(
                                                title: "AddressRequired", // Clear, concise title
                                                message: "geustAddressMessage", // Action-oriented and polite message
                                                type: .warning
                                            )
                                            return
                                        }
                                    }
                                     showPayment = true
                                    
//                                    if SessionManager.shared.isGuest {
//                                        
//                                        Task {
//                                            await viewModel.guestCheckoutCard(paynebtStatus: "success", transactionId: "123456", amount: viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0, address: userAddress) { status, response in
//                                                let payment = PaymentResponseModel(orderId: response?.data?.orderId ?? "" , transaction: "123456", amount: viewModel.cartResponseModel?.data?.calculations?.totalAmount ?? "", totalProduct: viewModel.cartResponseModel?.data?.calculations?.totalItems ?? "", paymentStatus: "success")
//                                                if status {
//                                                    router.navigate(to: .paymentSuccess(payment: payment, fromWare: fromWare))
//                                                    selectedTab = 0
//                                                    self.couponApplied = false
//                                                    self.couponCodes = ""
//                                                    userAddress = nil
//                                                    CoreDataManager.shared.clearCart()
//                                                }
//                                            }
//                                        }
//                                    } else if SessionManager.shared.isLoggedIn  {
//                                        Task {
//                                            paymentSuccessAndFailed(paynebtStatus: "success", transactionId: "123456")
//                                        }
//                                    }
                                    
                                  
                                }
                            }
                             
                        } else {
                            // Fallback for any other empty state
                            CardEmptyView()
                        }
                       
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom , w * 0.05)
                   
                }
                    
                    if newLoader {
                        Color.white
                            .ignoresSafeArea()
                            .opacity(overlayOpacity) // Apply opacity to the entire overlay
                            .overlay(
                                VStack {
                                    LottieView1("loading_animation")
                                        .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                       
                                }
                            )
                            .transition(.opacity) // This transition applies when 'newLoader' changes
                            .zIndex(1)
                    }
                }
             .scrollIndicators(.hidden)
             .refreshable {
                 overlayOpacity = 0.8
                 newLoader = true
                  Task {
                      if SessionManager.shared.isGuest {
                          await viewModel.getGuestCartList()
                      } else if SessionManager.shared.isLoggedIn {
                          await viewModel.getCartList()
                      }
                  }
                // DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                     // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                     // This duration should match or be slightly longer than the 'withAnimation' duration.
                     DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { // Matches fade-out duration
                        // Remove the loader entirely
                         withAnimation(.easeInOut(duration: 0.1)) { // Adjusted fade-out duration
                             overlayOpacity = 0.0 // Start the fade-out animation.
                             newLoader = false
                         }
                     }
                 //}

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
        
            .noInternetOverlay(onRetry: {
                try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
                   if NetworkMonitor.shared.isConnected {
                       // maybe refresh your API or UI here
                       await apiCall()
                   }
            })
  
        .task {
            await apiCall()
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
                            paymentSuccessAndFailed(paynebtStatus: "failed", transactionId: "")
                        }
                    }
                    showPayment = false
                }
            )
        }
    }
    
    func apiCall() async {
        overlayOpacity = 0.8
        newLoader = true
       // Task {
            if SessionManager.shared.isGuest {
                await viewModel.getGuestCartList()
            } else if SessionManager.shared.isLoggedIn {
                await viewModel.getCartList()
            }
       // DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
           

            // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
            // This duration should match or be slightly longer than the 'withAnimation' duration.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { // Matches fade-out duration
                withAnimation(.easeInOut(duration: 0.1)) { // Adjusted fade-out duration
                    overlayOpacity = 0.0 // Start the fade-out animation
                    newLoader = false
                }
                // Remove the loader entirely
            }
    }
    

    
    // ... (rest of your functions: updateGuestCard, updateQuantity, applyCouponCode, deleteProduct, CardEmptyView, paymentSuccessAndFailed, priceSummaryView, couponCodeApply) ...
    
    func updateGuestCard(productId:String, index:Int, newQuantity:Int) {
        // ... (existing logic) ...
        if let quantity = CoreDataManager.shared.getCartItemQuantity(productId:  productId) {
            print("Already in cart: quantity = \(quantity)")
            CoreDataManager.shared.updateCartItemQuantity(productId: productId, quantity: newQuantity)
            // Use newQuantity directly
        } else {
            print("First time adding")
           // CoreDataManager.shared.addCartItem(productId: productId.description, quantity: newQuantity) // Use newQuantity directly
        }
        viewModel.cartResponseModel?.data?.products?[index].quantity = newQuantity.description
        Task { await viewModel.updateGuestCartDetails() } // Refresh cart after local update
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
                self.couponCodes = ""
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
                
                //Task { await viewModel.getCartList()}
                
            } else {
                isAddProductStatus = true
                errorMessage = error ?? ""
            }
        }
    }
    
    fileprivate func CardEmptyView() -> EmptyCartView {
        return EmptyCartView(seletedToAdd: $selectedTab,fromWare: fromWare)
    }
    
    func paymentSuccessAndFailed(paynebtStatus:String,transactionId:String) -> Task<(), Never> {
        return Task {
            await self.viewModel.checkoutCard(paynebtStatus: paynebtStatus,transactionId: transactionId, amount: viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0 , address_id: "\(userAddress?.id ?? 0)") { status in
                let payment = PaymentResponseModel(orderId: viewModel.cartResponseModel?.data?.cartId ?? "" , transaction: String(transactionId), amount: viewModel.cartResponseModel?.data?.calculations?.totalAmount ?? "", totalProduct: viewModel.cartResponseModel?.data?.calculations?.totalItems ?? "", paymentStatus: paynebtStatus)
                
                if status {
                    router.navigate(to: .paymentSuccess(payment: payment, fromWare: fromWare))
                    selectedTab = 0
                    self.couponApplied = false
                    self.couponCodes = ""
                    userAddress = nil
                }
            }
        }
    }
    
    //UI Cart
    fileprivate func priceSummaryView(_ cardInfo: CartCalculationsModel) -> some View {
        return VStack(spacing: w * 0.028) {
           //Price (%@  Items)
           // let price = "Price (\(cardInfo.totalItems ?? "") Items)"
            HStack {
                //(\(cardInfo.totalItems ?? "") Items)
                  Text("Price")
                    .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.0372): .custom("Montserrat", size: w*0.0372))
                    .fontWeight(.regular)
                    .foregroundColor(AppColors.threeText)
                Spacer()
                MyMontserratText(text: cardInfo.subTotal ?? "0.00", fontSize: w *  0.0372,color: .black, fontWeight: .regular)
            }
            
            HStack {
              //  \(cardInfo.couponDiscountPercent ?? "0.0%")
                Text("Discount")
                    .font(localizationManager.currentLanguage == "ar" ? .custom( "Rubik", size: w*0.0372): .custom("Montserrat", size: w*0.0372))
                    .fontWeight(.regular)
                    .foregroundColor(AppColors.threeText)
                Spacer()
                MyMontserratText(text: cardInfo.discount ?? "0.00", fontSize: w *  0.0372,color: .black, fontWeight: .regular)
            }
          
         
            CartPriceView(text: "deliveryCharges", value: cardInfo.deliveryCharges ?? "0.00")
        
            HStack {
                MyMontserratText(text: "totalAmount", color: .black, fontWeight: .bold)
                Spacer()
                MyMontserratText(text: cardInfo.totalAmount ?? "0.0", color: .black, fontWeight: .bold)
            }
           
       
        }
        .listRowSeparator(.hidden)
        .padding(.top , 8)
    }

}



struct CartItemView: View {
    var product: CartProductModel?
    let onQuantityChange: ((_ productId: Int, _ newQuantity: Int) -> Void)?
    let onDelete: ((_ productId: Int) -> Void)?
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width

    var body: some View {
        if let product = product {
            HStack(alignment: .top, spacing: 8) {
                // MARK: - Product Image
                ZStack(alignment: .top) {
                    ImageView(urlString: product.images ?? "")
                        .scaledToFill()
                    // .padding(w * 0.0212)
                        .frame(width: w * 0.1707, height: w * 0.1707)
                        .background(AppColors.cartBgColor)
                        .cornerRadius(w * 0.0212)
                    if Int(product.available_stock ?? "0") ?? 0 < Int(product.quantity ?? "0") ?? 0 {
                        MyMontserratText(
                            text: "outofStock",
                            fontSize: w * 0.02,
                            color: .white,
                            fontWeight: .bold
                        )
                        .padding(.horizontal, 4)
                        .padding(.vertical, 4)
                        .background(AppColors.redColor)
                        .clipShape(Capsule())
                        .offset(x: 0, y: -8)
                        .transition(.opacity.combined(with: .scale))
                    }
                }

                // MARK: - Product Info
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .top) {
                        MyMontserratText(
                            text: product.name ?? "",
                            fontSize: w * 0.032,
                            color: .black,
                            fontWeight: .bold,
                            maxLines:1
                        ) .padding(.top,4)
                        Spacer()
                        Button(action: {
                            onDelete?(product.id ?? 0)
                        }) {
                            Image("imgDelete")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.053, height: w * 0.053)
                        }
                    }
                
                    
                  
                    VStack(alignment: .leading,spacing: 4) {
                        HStack(spacing: 6) {
                            if let discounted_price = product.discounted_price, !discounted_price.isEmpty {
                                MyMontserratText(
                                    text: discounted_price,
                                    fontSize:  w * 0.0375,
                                    color: AppColors.primary,
                                    fontWeight: .bold
                                )
                                MyMontserratText(
                                    text: product.price ?? "",
                                    fontSize: w * 0.032,
                                    color: AppColors.discountColor.opacity(0.7),
                                    fontWeight: .medium,
                                    decoration: .strikethrough
                                )
                            } else {
                                MyMontserratText(
                                    text:  product.price ?? "",
                                    fontSize:  w * 0.0375,
                                    color: AppColors.primary,
                                    fontWeight: .bold
                                )
                            }
                        
                            if let discount = product.discount_percentage, !discount.isEmpty {
                                MyMontserratText(
                                    text: discount,
                                    fontSize: w * 0.03,
                                    color: AppColors.redColor,
                                    fontWeight: .bold
                                )
                            }
                        }
                        .padding(.leading ,0)
                        if let attributes_choosen = product.attributes_choosen, !attributes_choosen.isEmpty {
                            HStack(alignment: .top) {
                              //  VStack(alignment: .leading) {
                                ForEach(Array(attributes_choosen.enumerated()), id: \.1.id) { index, attributes in
                                    if let name = attributes.name, !name.isEmpty {
                                        if let value = attributes.value, !value.isEmpty {
                                            MyMontserratText(
                                                text: "\(value)\(index < attributes_choosen.count - 1 ? " |" : "")",
                                                fontSize: w * 0.032,
                                                color: AppColors.secondaryText,
                                                fontWeight: .medium
                                            )
                                        }
                                    }
                                }
                           // }
                                
                                HStack {
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 4) {
                                        HStack(spacing: 4) {
                                            Button(action: {
                                                if let currentQty = Int(product.quantity ?? "0"), currentQty > 1 {
                                                    onQuantityChange?(product.id ?? 0, currentQty - 1)
                                                    bottomValueUpdate.cartItemCount =   bottomValueUpdate.cartItemCount - 1
                                                }
                                            }) {
                                                Image("imgMin")
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: w * 0.0734 , height: w * 0.0734)
                                                    .padding(2)
                                            }
                                            .disabled((Int(product.quantity ?? "0") ?? 0) <= 1)
                                            
                                            MyMontserratText(
                                                text: product.quantity ?? "0",
                                                fontSize:  w * 0.032,
                                                color: .black,
                                                fontWeight: .semibold
                                            )
                                         
                                            
                                            Button(action: {
                                                if let currentQty = Int(product.quantity ?? "0") {
                                                    if Int(product.available_stock ?? "0") ?? 0 <= currentQty {
                                                        SnackBarManager.shared.show(
                                                            title: "QuantityReached",
                                                            message: LocalizationManager.shared.currentLanguage == "en" ? "Only \(product.available_stock ?? "0") items are available for this product." : "يتوفر فقط \(product.available_stock ?? "0") من هذا المنتج.", // Changed message to indicate stock limit
                                                            type: .error // Assuming a .error type exists for visual indication of a problem
                                                        )
                                                    } else {
                                                        onQuantityChange?(product.id ?? 0, currentQty + 1)
                                                        bottomValueUpdate.cartItemCount =   bottomValueUpdate.cartItemCount + 1
                                                    }
                                                }
                                            }) {
                                                Image("imgAdd")
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: w * 0.0634 , height: w * 0.0634)
                                                    .padding(2)
                                            }
                                        }
                                        .padding(.horizontal, 2)
                                        .background(AppColors.bgPriceColor)
                                        .cornerRadius(15)
                                    }
                                }
                      
                            }
                        } else {
                            HStack {
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    HStack(spacing: 4) {
                                        Button(action: {
                                            if let currentQty = Int(product.quantity ?? "0"), currentQty > 1 {
                                                onQuantityChange?(product.id ?? 0, currentQty - 1)
                                                bottomValueUpdate.cartItemCount =   bottomValueUpdate.cartItemCount - 1
                                            }
                                        }) {
                                            Image("imgMin")
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: w * 0.0734 , height: w * 0.0734)
                                                .padding(2)
                                        }
                                        .disabled((Int(product.quantity ?? "0") ?? 0) <= 1)
                                        
                                        MyMontserratText(
                                            text: product.quantity ?? "0",
                                            fontSize:  w * 0.032,
                                            color: .black,
                                            fontWeight: .semibold
                                        )
                                     
                                        
                                        Button(action: {
                                            if let currentQty = Int(product.quantity ?? "0") {
                                                if Int(product.available_stock ?? "0") ?? 0 <= currentQty {
                                                    SnackBarManager.shared.show(
                                                        title: "QuantityReached",
                                                        message: LocalizationManager.shared.currentLanguage == "en" ? "Only \(product.available_stock ?? "0") items are available for this product." : "يتوفر فقط \(product.available_stock ?? "0") من هذا المنتج.", // Changed message to indicate stock limit
                                                        type: .error // Assuming a .error type exists for visual indication of a problem
                                                    )
                                                } else {
                                                    onQuantityChange?(product.id ?? 0, currentQty + 1)
                                                    bottomValueUpdate.cartItemCount =   bottomValueUpdate.cartItemCount + 1
                                                }
                                            }
                                        }) {
                                            Image("imgAdd")
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: w * 0.0634 , height: w * 0.0634)
                                                .padding(2)
                                        }
                                    }
                                    .padding(.horizontal, 2)
                                    .background(AppColors.bgPriceColor)
                                    .cornerRadius(15)
                                }
                            }

                        }
                    }
                }
                
            }
            .padding(w * 0.032)
            .background(Color.white)
            .cornerRadius(w * 0.04)
            .shadow(color: Color.black.opacity(0.05), radius: 15, x: 4, y: 12)
            .overlay {
                RoundedRectangle(cornerRadius: w * 0.04)
                    .stroke(Color.black.opacity(0.1), lineWidth: 1)
                   
            }
        } else {
            GridShimmerPlaceholderView()
        }
    }
}




// MARK: - ShimmerPlaceholderView (New Helper View)
struct GridShimmerPlaceholderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Product Image Placeholder
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.3))
                .frame(height: 150)
                .shimmer()

            // Product Name Placeholder
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.gray.opacity(0.2))
                .frame(height: 16)
                .shimmer()

            // Price placeholders
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 60, height: 14)
                    .shimmer()

                RoundedRectangle(cornerRadius: 6)
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 40, height: 14)
                    .shimmer()
            }

            // Add to Cart Button Placeholder
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.primary.opacity(0.2))
                .frame(height: 32)
                .shimmer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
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
