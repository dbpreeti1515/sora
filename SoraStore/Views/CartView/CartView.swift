
import SwiftUI
import MFSDK

struct CartView: View {
    @State private var couponCodes: String = ""
    @State private var couponApplied: Bool = false
    @StateObject private var viewModelProfile = UserProfileVideModel()
    @State private var userAddress: AddressModel? = nil
    @StateObject private var viewModel = CartVViewModel()
    @StateObject private var globalViewModel = GlobalApisViewModel()
    @StateObject private var store = ProductStore.shared
    @StateObject private var vm = DebounceVM()
    @StateObject var viewModelApplePay = GatewayIntegrationViewModel()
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
    @State private var clickCheckout : Bool? = false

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
                                    let uuid = productToDelete?.uuid
                                    
                                        CartItemView(
                                            product: product,
                                            onQuantityChange: { uuid, newQuantity in
                                                if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.uuid.uuidString == uuid }) {
                                                       
                                                        Task {
                                                            let productId = viewModel.cartResponseModel?.data?.products?[index].id ?? 0
                                                            print("Product \(productId): New quantity \(newQuantity)")
                                                            
                                                            await updateQuantity(quantity: newQuantity.description, productId: productId.description,index: index)
                                                          //  store.addOrUpdateProduct(productId: productId.description, count: newQuantity, favourite: false)
                                                            await globalViewModel.getCartCount()
                                                        }
                                                   
                                                }
                                            },
                                            onDelete: { uuid in
                                                if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.uuid.uuidString == uuid }) {
                                                        Task {
                                                            let productId = viewModel.cartResponseModel?.data?.products?[index].id ?? 0
                                                           // store.addOrUpdateProduct(productId: productId.description, count: 0, favourite: false)
                                                            await deleteProduct(id: productId, index: index)
                                                            await globalViewModel.getCartCount()
                                                        }
                                        
                                                }
                                            }
                                        )
                                        .onTapGesture {
                                            router.navigate(to: .productDetailView(productId: product.id))
                                        }
                                        .id(uuid)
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
                                
                                PaymentMethods(paymentMethods: $viewModelApplePay.paymentMethods, selectedPaymentMethod: $viewModelApplePay.paymentMethod)
                                
                               
                                

                          
                                CustomButton(title: "Checkout", height: w * 0.16, fontWeight: .bold, loaderActive: clickCheckout) {
                                    handleCheckout()
                                }
                                .disabled(viewModelApplePay.paymentMethod == nil)
                          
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
                                    LottieView1(  "loading_animation")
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
                    await viewModel.getCartList()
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
        .onReceive(viewModelApplePay.$paymentStatus.compactMap { $0 }) { status in
            handlePaymentStatus(status)
        }
    }
    
    private func handlePaymentStatus(_ status: String) {
        if status == "Paid" {
            clickCheckout = false
            Task {
                await paymentSuccessAndFailed(
                    paynebtStatus: "success",
                    transactionId: viewModelApplePay.transID ?? ""
                )
            }
        } else {
            clickCheckout = false
            print("Payment failed with status: \(status)")
        }
    }
    
    // Payment Handle
    private func handleCheckout() {
        vm.tapped = true
     
        // 1️⃣ Check stock availability
        if let outOfStock = viewModel.cartResponseModel?.data?.products?.first(where: {
            (Int($0.available_stock ?? "0") ?? 0) < (Int($0.quantity ?? "0") ?? 0)
        }) {
            let message: String
            if localizationManager.currentLanguage == "ar" {
                message = "عذراً، المنتج \(outOfStock.name ?? "هذا المنتج") غير متوفر حالياً في المخزون. يرجى المحاولة لاحقاً."
            } else {
                message = "Sorry, the product \(outOfStock.name ?? "this product") is currently out of stock. Please try again later."
            }
            SnackBarManager.shared.show(title: "", message: message, type: .warning)
            return
        }
        
        // 2️⃣ Set customer details
        if SessionManager.shared.isLoggedIn {
            guard let addressId = userAddress?.id else {
                SnackBarManager.shared.show(title: "AddressRequired", message: "msgAddressReq", type: .warning)
                return
            }
            print("✅ Logged-in address id: \(addressId)")
            viewModelApplePay.customerName = viewModelProfile.profile?.data?.name ?? ""
            viewModelApplePay.customerEmail = viewModelProfile.profile?.data?.email ?? ""
            viewModelApplePay.customerMobile = "\(viewModelProfile.profile?.data?.phoneNumber ?? "")".removeSpaces()
            viewModelApplePay.mobileCountryCode = "\(viewModelProfile.profile?.data?.countryCode ?? "")".removeSpaces()
          
        } else if SessionManager.shared.isGuest {
            guard let addressId = userAddress?.id else {
                SnackBarManager.shared.show(title: "AddressRequired", message: "geustAddressMessage", type: .warning)
                return
            }
            print("✅ Guest address id: \(addressId)")
            viewModelApplePay.customerName = userAddress?.name ?? ""
            viewModelApplePay.customerEmail = viewModelProfile.profile?.data?.email ?? ""
            viewModelApplePay.customerMobile = "\(userAddress?.phone_number ?? "")".removeSpaces()
            viewModelApplePay.mobileCountryCode = "\(userAddress?.country_code ?? "")".removeSpaces()
           
        }
        viewModelApplePay.customerAddress = MFCustomerAddress(block: userAddress?.block ?? "", street: userAddress?.street ?? "", houseBuildingNo: userAddress?.house_no ?? "", address: userAddress?.area ?? "", addressInstructions: userAddress?.additional_details ?? "")
        viewModelApplePay.customerCivilId =  SessionManager.shared.getToken() ?? ""
        // 3️⃣ Build product invoices
        if let products = viewModel.cartResponseModel?.data?.products {
            viewModelApplePay.invoiceItems = []
            
            for product in products {
                let name = product.name ?? "Unnamed Product"
                let quantity = Int(product.quantity ?? "1") ?? 1
                let priceString = (product.discounted_price?.isEmpty == false)
                          ? product.discounted_price
                          : product.price
                     // let unitPrice = Double(priceString ?? "0.0") ?? 0.0
                // ✅ Remove "KD", "kwd", and extra spaces before conversion
                let cleanPriceString = priceString?
                            .replacingOccurrences(of: "KD", with: "", options: .caseInsensitive)
                            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "0.0"

                let unitPrice = Double(cleanPriceString) ?? 0.0
                
                print("🛒 \(name) | 💰 \(unitPrice) | 🔢 \(quantity)")
                
                let invoice = MFProduct(name: name, unitPrice: unitPrice, quantity: quantity)
                viewModelApplePay.invoiceItems?.append(invoice)
            }
        }
        
        if  let deliveryCharges =  viewModel.cartResponseModel?.data?.calculations?.deliveryCharges, !deliveryCharges.isEmpty  {
            let charger = deliveryCharges
                        .replacingOccurrences(of: "KD", with: "", options: .caseInsensitive)
                        .trimmingCharacters(in: .whitespacesAndNewlines)
            let unitPrice = Double(charger) ?? 0.0
            if unitPrice != 0 {
                let invoice = MFProduct(name: localizationManager.currentLanguage == "ar" ? "التوصيل" : "Delivery Charge", unitPrice: unitPrice, quantity: 1)
                viewModelApplePay.invoiceItems?.append(invoice)
            }
        }
        
        if  let discount =  viewModel.cartResponseModel?.data?.calculations?.discount, !discount.isEmpty  {
            let charger = discount
                        .replacingOccurrences(of: "KD", with: "", options: .caseInsensitive)
                        .trimmingCharacters(in: .whitespacesAndNewlines)
            let unitPrice = Double(charger) ?? 0.0
            if unitPrice != 0 {
                let invoice = MFProduct(name: localizationManager.currentLanguage == "ar" ? "الخصم" : "Discount", unitPrice: -unitPrice, quantity: 1)
                viewModelApplePay.invoiceItems?.append(invoice)
            }
        }
        
        
        // 4️⃣ Set total amount
        //viewModelApplePay.amount = 0.01
        // or use live total:
         viewModelApplePay.amount = viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0
        
        // 5️⃣ Execute payment
        Task {
            clickCheckout = true
            await viewModelApplePay.getSession()
            print("⚡ Starting payment...")
            await viewModelApplePay.executePayment()
            print("✅ Payment Status: \(viewModelApplePay.paymentStatus ?? "nil")")
            
            if viewModelApplePay.paymentStatus == nil {
                clickCheckout = false
                SnackBarManager.shared.show(
                    title: "",
                    message: viewModelApplePay.errorDescription ?? "paymentFaild",
                    type: .warning
                )
            }
        }
    }
    
    func apiCall() async {
//        if SessionManager.shared.deviceToken == nil {
//            router.setRoot(.changeAccount)
//        }
        overlayOpacity = 0.8
        newLoader = true
       // Task {
            // if SessionManager.shared.isLoggedIn {
                await viewModel.getCartList()
                if !(viewModel.cartResponseModel?.data?.products?.isEmpty ?? false) {
                    //viewModelApplePay.$amount = viewModel.cartResponseModel?.data?.calculations?.tempsubTotal
                    await viewModelProfile.getUserProfile { status in
                        
                    }
                    await viewModelApplePay.getSession()
                    await viewModelApplePay.getPaymentMethods()
                }
            
           // }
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
        let selectedValues: [[String: Any]] =
            viewModel.cartResponseModel?.data?.products?[index].attributes_choosen?.compactMap { attr in
                [
                    "name": attr.name ?? "",
                    "value": attr.value ?? ""
                ]
            } ?? []
         
        await self.viewModel.updateQuantity(quantity: quantity, productId: productId, attributed: selectedValues) { response, error in
            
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
    
    func paymentSuccessAndFailed(paynebtStatus: String, transactionId: String) async {
        if SessionManager.shared.isLoggedIn {
            await viewModel.checkoutCard(
                paynebtStatus: paynebtStatus,
                transactionId: transactionId,
                amount: viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0,
                address_id: "\(userAddress?.id ?? 0)"
            ) { status, response in
                let payment = PaymentResponseModel(
                    orderId: response?.data?.orderId,
                    transaction: String(transactionId),
                    amount: viewModel.cartResponseModel?.data?.calculations?.totalAmount ?? "",
                    totalProduct: viewModel.cartResponseModel?.data?.calculations?.totalItems ?? "",
                    paymentStatus: paynebtStatus
                )
                        
                if status {
                    router.navigate(to: .paymentSuccess(payment: payment, fromWare: fromWare))
                    selectedTab = 0
                    couponApplied = false
                    couponCodes = ""
                    userAddress = nil
                }
            }
        } else if SessionManager.shared.isGuest {
            await viewModel.guestCheckoutCard(
                paynebtStatus: paynebtStatus,
                transactionId: transactionId,
                amount: viewModel.cartResponseModel?.data?.calculations?.tempsubTotal ?? 0.0,
                address: userAddress
            ) { status, response in
                let payment = PaymentResponseModel(
                    orderId: response?.data?.orderId,
                    transaction: String(transactionId),
                    amount: viewModel.cartResponseModel?.data?.calculations?.totalAmount ?? "",
                    totalProduct: viewModel.cartResponseModel?.data?.calculations?.totalItems ?? "",
                    paymentStatus: paynebtStatus
                )
                
                if status {
                    router.navigate(to: .paymentSuccess(payment: payment, fromWare: fromWare))
                    selectedTab = 0
                    couponApplied = false
                    couponCodes = ""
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
    let onQuantityChange: ((_ productId: String, _ newQuantity: Int) -> Void)?
    let onDelete: ((_ productId: String) -> Void)?
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @State var attributes : String = ""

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
                            onDelete?(product.uuid.uuidString)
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
                                MyMontserratText(
                                    text: attributes,
                                    fontSize: w * 0.032,
                                    color: AppColors.secondaryText,
                                    fontWeight: .medium
                                )
                                .onAppear {
                                    let formatted = attributes_choosen.compactMap { attr in
                                        if let name = attr.name, let value = attr.value, !name.isEmpty, !value.isEmpty {
                                            return "\(value)"
                                        } else {
                                            return nil
                                        }
                                    }.joined(separator: " | ")
                                    
                                    attributes = formatted
                                }
                           // }
                                
                                HStack {
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 4) {
                                        HStack(spacing: 4) {
                                            Button(action: {
                                                if let currentQty = Int(product.quantity ?? "0"), currentQty > 1 {
                                                    onQuantityChange?(product.uuid.uuidString, currentQty - 1)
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
                                                        onQuantityChange?(product.uuid.uuidString, currentQty + 1)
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
                                                onQuantityChange?(product.uuid.uuidString, currentQty - 1)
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
                                                    onQuantityChange?(product.uuid.uuidString, currentQty + 1)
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
