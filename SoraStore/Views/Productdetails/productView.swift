import SwiftUI
import SDWebImageSwiftUI
import CoreData

struct ProductDetailView: View {
    @StateObject private var viewModel = ProductDetailViewModel()
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    @StateObject private var store = ProductStore.shared
    @State private var isFeaturesExpanded = false
    @State private var currentPage = 0
    @State private var isProductDetailsExpanded = false
    @State private var selectedValues: [[String: String]] = [[:]]
    @State private var showValidationError: Bool = false
    let productId: Int
    let attributesSeletedChoosen: [AttributesChoosenModel]?
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var router: AppRouter
    @State private var selectedColor = false
    @State private var showShareSheet = false
    @State private var downloadedImage: UIImage?
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false
    
    
    @Namespace private var animationZoom
    @State private var isZoomedIn = false
    @State private var offsetY: CGFloat = -4
    
    private func addToCart(quantity:String) {
        
        
        if SessionManager.shared.isGuest {
            if quantity == "0" {
                let status = CoreDataManager.shared.deleteCardProduct(productId:  productId.description)
                if status {
                    bottomValueUpdate.cartItemCount =  bottomValueUpdate.cartItemCount
                }
            } else {
                print("First time adding")
                self.viewModel.productDetail?.added_to_cart = "true"
                let price = viewModel.productDetail?.discounted_price ?? ""
                
                let filtered = price.filter { "0123456789.".contains($0) }
                CoreDataManager.shared.addOrUpdateCartItem(productId: productId.description, quantity: Int(quantity) ?? 0, price:  filtered, attribute: selectedValues.toJSON() ?? "")
            }
            
        } else if SessionManager.shared.isLoggedIn {
            Task {
                // selectedValues is already in the correct format for your API if it matches the JSON example
                await viewModel.addToCart(product_id: productId.description, attributesChoosen: selectedValues, quantity: quantity, completionHandle: { response in
                    
                })
            }
        }
    }
    
    func downloadImage(from urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let data = data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self.downloadedImage = image
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
                        self.showShareSheet = true
                    })
                }
            } else {
                print("❌ Failed to download image: \(error?.localizedDescription ?? "unknown error")")
            }
        }.resume()
    }
    
    
    var body: some View {
        
        VStack {
            HStack {
                BackButton()
                Spacer()
                Image("imgIcons")
                    .resizable()
                    .scaledToFill()
                    .clipped()
                    .frame(width: w * 0.204, height: w * 0.0986)
                
                Spacer()
                Button(action: {
                    router.navigate(to: .cartView(fromWare: "showBackButton", index: 0))
                }) {
                    CartMenu(bottomValueUpdate: bottomValueUpdate, offsetY: $offsetY)
                }
            }
            .padding(.horizontal, h * 0.015)
            
            
            GeometryReader { geometry in
                VStack {
                    if let details = viewModel.productDetail {
                        ZStack{
                            ScrollView {
                                LazyVStack(alignment: .leading, spacing: 12) {
                                    ZStack(alignment: .top) {
                                        
                                        CarouselView(images: details.images, geometry: geometry, animation: animationZoom, currentPage: $currentPage) {
                                            withAnimation(.easeInOut(duration: 0.3)) {
                                                isZoomedIn = true
                                            }
                                        }
                                        
                                        VStack {
                                            HeaderButtonsView(
                                                geometry: geometry,
                                                details: viewModel.productDetail,
                                                
                                                shareProduct: {
                                                    showShareSheet = true
                                                },
                                                addToFavorite: {
                                                    if SessionManager.shared.isGuest {
                                                        SnackBarManager.shared.show(
                                                            title: "Log in",
                                                            message: "msgLoginfeature",
                                                            type: .warning
                                                        )
                                                        
                                                    } else if SessionManager.shared.isLoggedIn {
                                                        Task {
                                                            await viewModel.addToFavorite(product_id: productId.description)
                                                            
                                                            store.addOrUpdateProduct(productId: productId.description, count: details.cartCount ?? 0, favourite: details.isfavourite ?? false)
                                                        }
                                                    }
                                                }, actionZoomHandle: {
                                                    withAnimation(.easeInOut(duration: 0.3)) {
                                                        isZoomedIn = true
                                                    }
                                                }
                                            )
                                            .sheet(isPresented: $showShareSheet) {
                                                //  if let image = downloadedImage {
                                                
                                                let title =  details.name ?? ""
                                                let description =  details.description ?? ""
                                                let shareURL = URL(string: AppEnvironment.baseURL + "/product/\(productId)")!
                                                let imageURL = URL(string: details.images?.first ?? "")!
                                                ShareSheet(activityItems: [title, description, shareURL, imageURL])
                                            }
                                            
                                            Spacer()
                                            
                                            if let images = details.images, images.count > 1 {
                                                HStack(spacing: 5) {
                                                    ForEach(Array(images.enumerated()), id: \.offset) { index, _ in
                                                        Capsule()
                                                            .fill(index == currentPage ? AppColors.primary : Color.gray)
                                                            .frame(width: index == currentPage ? 30 : 10, height: 5)
                                                            .accessibilityLabel("Page \(index + 1) of \(images.count)")
                                                            .onTapGesture {
                                                                currentPage = index
                                                                print("Selected page at index \(index)")
                                                            }
                                                    }
                                                }
                                                .padding(.bottom, 10)
                                            }
                                            
                                            
                                        }
                                        
                                        
                                        // Spacer()
                                    }
                                    
                                    VStack(spacing: 12) {
                                        ProductInfoView(details: details, geometry: geometry)
                                        
                                        ExpandableTextView(text: details.description ?? "", lineLimit: 3)
                                        
                                        
                                        ColorsView(colors: details.available_colors, geometry: geometry, selectedValues: $selectedValues, selected: $selectedColor)
                                        
                                        
                                        AttributesView(attributes: details.attributes, geometry: geometry, selectedValues: $selectedValues)
                                        addToCartViewButtom(details: details)
                                        
                                        
                                        FeaturesSectionView(
                                            features: details.features,
                                            isExpanded: $isFeaturesExpanded
                                        ).padding(.top , 12)
                                        
                                        
                                        ProductDetailsSectionView(
                                            details: details,
                                            geometry: geometry,
                                            isExpanded: $isProductDetailsExpanded
                                        ).padding(.top , 12)
                                        
                                        
                                    }.padding(.horizontal)
                                    
                                }
                                if let similarProducts = details.similarProducts, !similarProducts.isEmpty {
                                    SimilarProducts(
                                        title: "similarProducts" , // Provide default value for optional
                                        id: details.id,
                                        products: details.similarProducts,
                                        productDetail: viewModel,
                                        bottomValueUpdate: bottomValueUpdate,
                                        offsetY: $offsetY
                                    )
                                    .padding(.top , 12)
                                }
                                
                            }
                            .refreshable {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isZoomedIn = true
                                }
                            }
                            
                            
                            if isZoomedIn {
                                 ZoomableImageView(animation: animationZoom, isZoomedIn: $isZoomedIn, images: details.images, currentPage: $currentPage)
                                    .transition(.scale(scale: 0.9).combined(with: .opacity))
                                    .zIndex(10)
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
                    } else if !viewModel.errorMessage.isEmpty {
                        VStack {
                            Spacer()
                            ErrorMessageView(message: viewModel.errorMessage)
                                .foregroundColor(.red)
                                .padding()
                            Spacer()
                        }
                        
                    } else {
                        VStack {
                            Spacer()
                            ErrorMessageView(message: "")
                                .foregroundColor(.red)
                                .padding()
                            Spacer()
                        }
                    }
                }
                .navigationBarBackButtonHidden()
                .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                    Color.clear
                        .frame(height: 0)
                        .background(AppColors.cartBgColor)
                }
                //.toast(message: "Please select a value for all attributes.", isShowing: $showValidationError)
                // .toast(message: viewModel.addTocarterrorMessage , isShowing: $viewModel.showSuccessToast)
                
                .scrollIndicators(.hidden)
                //
            }
            
        }
        .task {
            await apiCall()
        }
        .noInternetOverlay(onRetry: {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
            if NetworkMonitor.shared.isConnected {
                // maybe refresh your API or UI here
                await apiCall()
            }
        })
        .enableSwipeBack()
    }
    
    func  apiCall() async {
        newLoader = true     // Show loader initially
        
        overlayOpacity = 0.8 // Ensure full opacity at the start
        await viewModel.fetchProductDetail(id: productId)
        
        for items in attributesSeletedChoosen ?? [] {
            selectedValues.append(["name":items.name ?? "", "value":items.value ?? ""])
        }
        preloadAllProductImages(viewModel.productDetail?.images ?? [""])
        if SessionManager.shared.isGuest {
            let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: productId.description) ?? 0
            viewModel.productDetail?.cartCount = currentQuantity
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { // Increased initial delay
            withAnimation(.easeInOut(duration: 0.1)) { // Adjusted fade-out duration
                overlayOpacity = 0.0 // Start the fade-out animation
            }
            
            // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
            // This duration should match or be slightly longer than the 'withAnimation' duration.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { // Matches fade-out duration
                newLoader = false // Remove the loader entirely
            }
        }
    }
    
    func preloadAllProductImages(_ urls: [String]) {
        let validURLs = urls.compactMap { URL(string: $0) }
        SDWebImagePrefetcher.shared.prefetchURLs(validURLs, progress: { _, _ in }, completed: { finishedCount, skippedCount in
            print("Prefetch completed. Finished: \(finishedCount), Skipped: \(skippedCount)")
        })
    }
    
    var isSelectionValid: String? {
        guard let productDetail = viewModel.productDetail else { return nil }
        
        // Get all required attributes (colors + other attributes)
        var requiredAttributeNames: Set<String> = []
        
        if let colors = productDetail.available_colors, !colors.isEmpty {
            requiredAttributeNames.insert(LocalizationManager.shared.currentLanguage == "en" ? "color" : "لون") // Assuming "color" is the attribute name for colors
        }
        if let attributes = productDetail.attributes {
            for attribute in attributes {
                if let name = attribute.name {
                    requiredAttributeNames.insert(name)
                }
            }
        }
        
        // Check if all required attributes have a selected value in selectedValues
        for requiredName in requiredAttributeNames {
            let hasSelection = selectedValues.contains { dict in
                dict["name"] == requiredName && dict["value"] != nil
            }
            if !hasSelection {
                return requiredName
            }
        }
        return nil
    }
    
    @ViewBuilder
    func addToCartViewButtom(details: ProductDetail) -> some View {
        HStack {
            if details.cartCount == 0 {
                addToCartButton(details: details)
            } else {
                cartQuantityControls(details: details)
            }
        }
        .padding(w * 0.02)
        .frame(height: h * 0.08)
        .frame(maxWidth: .infinity)
        .background(details.cartCount == 0 ? Color.white : AppColors.primary)
        .clipShape(RoundedRectangle(cornerRadius: w * 0.0427))
        .overlay(
            RoundedRectangle(cornerRadius: w * 0.0427)
                .stroke(AppColors.primary, lineWidth: 2)
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
        )
        .animation(.easeInOut(duration: 0.3), value: details.cartCount)
    }
    
    private func addToCartButton(details: ProductDetail) -> some View {
        MyMontserratText(text: "Add to Cart", color: AppColors.primary, fontWeight: .bold)
            .frame(height: h * 0.07)
            .frame(maxWidth: .infinity)
            .onTapGesture {
                handleAddTap(details: details)
            }
        
    }
//    func checkStockStatus(attributes: [ProductAttribute]) -> Bool {
//        // Iterate through all product attributes to check stock for each selected value
//        var status : Bool = true
//        
//            for attribute in attributes {
//                // Check each selected value in the attribute
//                for selectedValue in attribute.selectedValues ?? [] {
//                    // If stock is 0 for any selected value, it's out of stock
//                    if let stock = selectedValue.stock, let stockQuantity = Int(stock), stockQuantity == 0 {
//                        status = false // Out of stock if any selected value has 0 stock
//                    } else {
//                        status = true
//                    }
//                }
//            }
//        return status // If no selected values are out of stock, return false
//    }
    
    private func cartQuantityControls(details: ProductDetail) -> some View {
        HStack {
            Spacer()
            
            // Remove
            Image("imgRemoveProduct")
                .resizable()
                .scaledToFit()
                .frame(width: w * 0.048, height: w * 0.048)
                .foregroundStyle(Color.white)
                .onTapGesture {
                    handleRemoveTap(details: details)
                }
            
            // Count
            MyMontserratText(text: "\(details.cartCount ?? 0)", color: .white, fontWeight: .bold)
                .scaleEffect(details.cartCount == 0 ? 1.0 : 1.1)
                .animation(.easeInOut(duration: 0.3), value: details.cartCount)
                .padding(.horizontal)
            
            // Add
            Image("addProduct")
                .resizable()
                .scaledToFit()
                .frame(width: w * 0.048, height: w * 0.048)
                .foregroundStyle(Color.white)
                .onTapGesture {
                    handleAddTap(details: details)
                }
            
            Spacer()
        }
    }
    
    private func handleAddTap(details: ProductDetail) {
        let quantity = details.cartCount ?? 0
        let stock_quantity = details.available_stock ?? 0
        
        if stock_quantity <= quantity {
            SnackBarManager.shared.show(
                title: "QuantityReached",
                message: "outofStockMessage", // Changed message to indicate stock limit
                type: .error // Assuming a .error type exists for visual indication of a problem
            )
            return
        }
        
        if let missing = isSelectionValid {
            showMissingSelectionMessage(missing: missing)
            return
        }
        
        offsetY = -80
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            if SessionManager.shared.isLoggedIn {
                let cartCount = (details.cartCount ?? 0) + 1
                Task {
                    await viewModel.addToCart(product_id: productId.description, attributesChoosen: selectedValues, quantity: cartCount.description) { response in
                        if response?.status ?? false {
                            viewModel.productDetail?.cartCount = cartCount
                            bottomValueUpdate.cartItemCount += 1
                            
                            store.addOrUpdateProduct(productId: productId.description, count: cartCount, favourite: viewModel.productDetail?.isfavourite ?? false)
                        }
                    }
                }
            } else if SessionManager.shared.isGuest {
                let cartCount = (details.cartCount ?? 0) + 1
                addToCart(quantity: "\(cartCount)")
                viewModel.productDetail?.cartCount = cartCount
                bottomValueUpdate.cartItemCount += 1
            }
            offsetY = -4
        }
    }
    
    private func handleRemoveTap(details: ProductDetail) {
        if let missing = isSelectionValid {
            showMissingSelectionMessage(missing: missing)
            return
        }
        
        offsetY = -80
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
            if SessionManager.shared.isLoggedIn {
                let updatedQuantity = max((details.cartCount ?? 0) - 1, 0)
                Task {
                    await viewModel.addToCart(product_id: productId.description, attributesChoosen: selectedValues, quantity: updatedQuantity.description) { response in
                        if response?.status ?? false {
                            viewModel.productDetail?.cartCount = updatedQuantity
                            bottomValueUpdate.cartItemCount -= 1
                            store.addOrUpdateProduct(productId: productId.description, count: updatedQuantity, favourite: viewModel.productDetail?.isfavourite ?? false)
                        }
                    }
                }
            } else if SessionManager.shared.isGuest {
                let updatedQuantity = max((details.cartCount ?? 0) - 1, 0)
                addToCart(quantity: "\(updatedQuantity)")
                viewModel.productDetail?.cartCount = updatedQuantity
                bottomValueUpdate.cartItemCount -= 1
            }
            offsetY = -4
        }
    }
    private func showMissingSelectionMessage(missing: String) {
        let message = LocalizationManager.shared.currentLanguage == "en"
        ? "Please select \(missing) before adding to cart."
        : "يرجى اختيار \(missing) قبل الإضافة إلى السلة."
        let title = LocalizationManager.shared.currentLanguage == "en"
        ? "Missing \(missing.capitalized)"
        : "\(missing.capitalized) مفقود"
        
        SnackBarManager.shared.show(
            title: title,
            message: message,
            type: .warning
        )
    }
    
}


struct SimilarProducts: View {
    var title: String?
    var id: Int?
    var products: [ProductModel]?
    @EnvironmentObject var router: AppRouter
    @ObservedObject var productDetail: ProductDetailViewModel
    @ObservedObject var bottomValueUpdate: BottomViewModel
    @Binding var offsetY: CGFloat
    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width
    
    
    @StateObject private var favoriteModel = ProductDetailViewModel()
    
    var body: some View {
        LazyVStack {
            HStack {
                
                MyMontserratText(text: title ?? "", fontSize: w * 0.0427,color: .black,
                                 fontWeight: .bold)
                
                Spacer()
                
                Button(action: {
                    router.navigate(to: .similarProductsView(id: id, name: title))
                }) {
                    MyMontserratText(
                        text: TextUtils.HomeViewText.seeAll,
                        fontSize: UIScreen.main.bounds.width * 0.037, // Directly using the value
                        color: AppColors.primary,
                        fontWeight: .semibold
                    )
                }
            }
            .padding(.horizontal)
            .padding(.bottom,4)
            
            
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: screenWidth * 0.025) {
                    ForEach(products ?? []) { product in
                        Button {
                            router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
                        } label: {
                            productCardView(product: product)
                        }
                    }
                }
                .padding(.horizontal, screenWidth * 0.04)
            }
        }
    }
    
    @ViewBuilder
    func productCardView(product: ProductModel) -> some View {
        Button(action: {
            router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
        }) {
            ProductCard1(product: product) {
                Task {
                    await favoriteModel.addToFavorite(product_id: product.id?.description ?? "0")
                    if favoriteModel.addCardResponse?.status ?? false,
                       let index =  productDetail.productDetail?.similarProducts?.firstIndex(where: { $0.id == product.id }) {
                        productDetail.productDetail?.similarProducts?[index].isfavourite?.toggle()
                    }
                }
            } onAddProductQuantity: {
                let currentQuantity = product.quantity ?? 0
                let updatedQuantity = currentQuantity + 1
                offsetY = -80
                Task {
                    await favoriteModel.addToCartNew(
                        product_id: product.id?.description ?? "0",
                        quantity: "\(updatedQuantity)"
                    )
                    
                    if favoriteModel.addCardResponse?.status ?? false,
                       let index = productDetail.productDetail?.similarProducts?.firstIndex(where: { $0.id == product.id }) {
                        productDetail.productDetail?.similarProducts?[index].quantity = updatedQuantity
                        bottomValueUpdate.cartItemCount += 1
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                            offsetY = -4
                        }
                    }
                }
            } onRemovePrudctQuantity: {
                let updatedQuantity = max((product.quantity ?? 0) - 1, 0)
                offsetY = -80
                Task {
                    await favoriteModel.addToCartNew(
                        product_id: product.id?.description ?? "0",
                        quantity: "\(updatedQuantity)"
                    )
                    
                    if favoriteModel.addCardResponse?.status ?? false,
                       let index = productDetail.productDetail?.similarProducts?.firstIndex(where: { $0.id == product.id }) {
                        productDetail.productDetail?.similarProducts?[index].quantity = updatedQuantity
                        
                        if updatedQuantity != 0 {
                            bottomValueUpdate.cartItemCount -= 1
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                                offsetY = -4
                            }
                        }
                    }
                }
            }
            
        }
    }
}

// MARK: - Subviews
struct HeaderButtonsView: View {
    let geometry: GeometryProxy
    let details: ProductDetail?
    let shareProduct: () -> Void
    @EnvironmentObject var router: AppRouter
    let addToFavorite: () -> Void
    let actionZoomHandle: () -> Void
    
    
    var body: some View {
        HStack(alignment: .top) {
            Button(action: {
                actionZoomHandle()
            }) {
                Image("imgZoom")
                    .padding(geometry.size.width * 0.03)
                // .background(AppColors.textFieldBgColor)
                    .frame(width: geometry.size.width * 0.1067, height: geometry.size.width * 0.1067)
                    .clipShape(Circle())
            }
            Spacer()
            VStack {
                Button(action: addToFavorite) {
                    Image(details?.isfavourite == true ? "imglike" : "heartt") // Conditional image
                        .resizable()
                        .scaledToFit()
                        .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04)
                        .padding(10)
                        .background(AppColors.textFieldBgColor)
                        .clipShape(Circle())
                        .foregroundColor(AppColors.primary) // Change color based on state
                        .accessibilityLabel(details?.isfavourite == true ? "Remove from favorites" : "Add to favorites")
                }
                
                Button(action: shareProduct) {
                    Image("sharee")
                        .resizable() // Make image scalable
                        .scaledToFit() // Maintain aspect ratio
                        .frame(width: geometry.size.width * 0.07, height: geometry.size.height * 0.05) // Smaller image size
                        .padding(10) // Padding around the image
                        .background(AppColors.textFieldBgColor)
                        .clipShape(Circle())
                    
                }
            }
            
        }
        
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        
    }
}

struct CarouselView: View {
    let images: [String]?
    let geometry: GeometryProxy
    var animation: Namespace.ID
    @Binding var currentPage: Int
    @State private var imageOpacity: Double = 0.0
    @State private var aspectRatio: CGFloat = 1.0
    let actionZoomHandle: () -> Void
    @State private var imageWidth: CGFloat = 0
    @State private var imageHeight: CGFloat = 0
 
    var body: some View {
        if let images = images, !images.isEmpty {
            VStack {
                //  Spacer(minLength: w * 0.1)
                TabView(selection: $currentPage) {
                    ForEach(Array(images.enumerated()), id: \.element) { index, image in
                        WebImage(url: URL(string: image),options: [.highPriority, .retryFailed]) { image in
                            image
                                .resizable()
                                .scaledToFit()
                                .opacity(imageOpacity)
                                .onAppear {
                                    withAnimation(.easeInOut(duration: 0.5)) {
                                        imageOpacity = 1.0
                                    }
                                    
                                }
                            
                        } placeholder: {
                            Image("placeholder_image")
                                .resizable()
                                .scaledToFit()
                                .frame(width: geometry.size.width, height: geometry.size.height * 0.4)
                                .padding(10)
                            
                        }
                        .onSuccess { uiImage, _, _ in
                                  let size = uiImage.size
                            DispatchQueue.main.async {
                                   withAnimation(.easeInOut(duration: 0.3)) {   // 👈 smooth animation
                                       imageWidth = size.width
                                       imageHeight = size.height
                                   }
                               }
                        }
                        .scaledToFill() // keep correct aspect
                        .transition(.fade(duration: 0.25))
                        .tag(index)
                        .onTapGesture {
                            actionZoomHandle()
                        }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .matchedGeometryEffect(id: "image", in: animation)
                .frame(width: geometry.size.width,
                           height: imageWidth > 0 ? geometry.size.width * (imageHeight / imageWidth) : geometry.size.height * 0.4)
            }
            .background(AppColors.cartBgColor)
            
        } else {
            Image("placeholder_image")
                .resizable()
                .scaledToFit()
                .frame(width: geometry.size.width, height: geometry.size.height * 0.4)
        }
    }
}

struct ProductInfoView: View {
    let details: ProductDetail
    let geometry: GeometryProxy
    
    var body: some View {
        VStack(spacing: 6) {
            MyMontserratText(text: details.name?.capitalized ?? "", fontSize: w * 0.0534, fontWeight: .bold)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top,14)
            
            HStack(spacing: 6) {
                
                if let discounted_price = details.discounted_price, !discounted_price.isEmpty {
                    MyMontserratText(
                        text: discounted_price,
                        fontSize:  w * 0.0375,
                        color: AppColors.primary,
                        fontWeight: .bold
                    )
                    MyMontserratText(
                        text: details.price ?? "",
                        fontSize: w * 0.032,
                        color: AppColors.discountColor.opacity(0.7),
                        fontWeight: .medium,
                        decoration: .strikethrough
                    )
                } else {
                    MyMontserratText(
                        text:  details.price ?? "",
                        fontSize:  w * 0.0375,
                        color: AppColors.primary,
                        fontWeight: .bold
                    )
                }
                
                if let discount = details.discount_percentage, !discount.isEmpty {
                    MyMontserratText(
                        text: discount,
                        fontSize: w * 0.03,
                        color: AppColors.redColor,
                        fontWeight: .bold
                    )
                }
                
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        //                HStack(spacing: 5) {
        //                    MyMontserratText(text: "availableStock",fontSize: geometry.size.width * 0.03, color: AppColors.threeText, fontWeight: .bold)
        //                    if (details.available_stock ?? 0) == 0 {
        //                        MyMontserratText(
        //                            text: "outofStock",
        //                            fontSize: geometry.size.width * 0.04,
        //                            color: .red,
        //                            fontWeight: .bold
        //                        )
        //                    } else {
        //                        MyMontserratText(
        //                            text: "\(details.available_stock ?? 0)",
        //                            fontSize: geometry.size.width * 0.04,
        //                            color: AppColors.primary,
        //                            fontWeight: .medium
        //                        )
        //                    }
        //                }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


struct DividerView: View {
    let thickness: CGFloat
    
    init(thickness: CGFloat = 1.5) {
        self.thickness = thickness
    }
    
    var body: some View {
        Divider()
            .padding(.horizontal, 40)
            .frame(height: thickness)
            .background(Color.gray.opacity(0.3))
            .padding(10)
    }
}

// MARK: - ColorsView and ColorsListView Updates
struct ColorsView: View {
    let colors: [ColorOption]?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type
    @Binding var selected: Bool // Still tracks if *any* color is selected
    
    var body: some View {
        VStack (alignment: .leading) {
            if let colors = colors, !colors.isEmpty {
                MyMontserratText(text: TextUtils.ProductViewText.availableColors, fontWeight: .bold)
                ColorsListView(colors: colors, geometry: geometry, selectedValues: $selectedValues, selected: $selected)
            }
            //            else {
            //                ErrorMessageView(message: "msgColorNot")
            //            }
        }
        
    }
}

struct ColorsListView: View {
    let colors: [ColorOption]
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type
    @Binding var selected: Bool
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Spacer(minLength: 5)
            HStack(spacing: w * 0.032) {
                ForEach(colors, id: \.id) { color in
                    let isColorSelected = selectedValues.contains { dict in
                        dict["name"] == (LocalizationManager.shared.currentLanguage == "en" ? "color" : "لون") && dict["value"] == color.color
                    }
                    ColorItemView(
                        color: color,
                        geometry: geometry,
                        isSelected: isColorSelected,
                        onSelect: {
                            // Remove existing color selection if any
                            selectedValues.removeAll { $0["name"] == "\(LocalizationManager.shared.currentLanguage == "en" ? "color" : "لون")" }
                            // Add the new color selection
                            selectedValues.append(["name": LocalizationManager.shared.currentLanguage == "en" ? "color" : "لون", "value": color.color ?? ""])
                            selected = true // Mark that a color has been selected
                            print("Selected color: \(color.color ?? "N/A")")
                        }
                    )
                    .padding(.leading ,4)
                    .padding(.trailing ,4)
                }
            }
            Spacer(minLength: 5)
        }
        
    }
}


struct ColorItemView: View {
    let color: ColorOption
    let geometry: GeometryProxy
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        
        ImageView(urlString: color.image_url ?? "")
            .scaledToFill()
            .frame(width: w * 0.2134, height: w * 0.2134)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: w *  0.0427))
            .overlay(
                RoundedRectangle(cornerRadius: w *  0.0427)
                    .stroke(isSelected ? AppColors.primary : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 2)
                    .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
            )
            .onTapGesture(perform: onSelect)
    }
}

// MARK: - AttributesView and AttributeItemView Updates
struct AttributesView: View {
    let attributes: [ProductAttribute]?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type
    
    var body: some View {
        if let attributes = attributes, !attributes.isEmpty {
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(attributes, id: \.id) { attribute in
                    AttributeItemView(
                        attribute: attribute,
                        geometry: geometry,
                        selectedValues: $selectedValues
                    )
                }
            }
        }
    }
}

struct AttributeItemView: View {
    let attribute: ProductAttribute
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type
    // ✅ Dynamically determine grid layout
    private var dynamicColumns: [GridItem] {
        let count = attribute.selectedValues?.count ?? 0
        
        switch count {
        case 0, 1:
            return [GridItem(.flexible())]
        case 2:
            return [GridItem(.flexible()), GridItem(.flexible())]
        case 3:
            return [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        default:
            return Array(repeating: GridItem(.flexible()), count: 4)
        }
    }
    
    private var attributeKey: String {
        attribute.name ?? ""
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MyMontserratText(
                text: attribute.name ?? "" ,
                fontSize: w * 0.0427,
                color: .black,
                fontWeight: .bold
            )
            if let values = attribute.selectedValues, !values.isEmpty {
                LazyVGrid(columns: dynamicColumns,
                          alignment: .leading,
                          spacing: geometry.size.width * 0.02) {
                    ForEach(values,id: \.value) { dict in
                        AttributeValueView(
                            value: dict,
                            valueIndex: 0, // optional
                            attributeKey: attributeKey,
                            geometry: geometry,
                            selectedValues: $selectedValues
                        )
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

struct AttributeValueView: View {
    let value: SelectedValuesModel?
    let valueIndex: Int
    let attributeKey: String
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type
    @StateObject private var viewModel = ProductDetailViewModel()
    @State private var shake = false
    private var isSelected: Bool {
        selectedValues.contains { dict in
            dict["name"] == attributeKey && dict["value"] == value?.value ?? ""
        }
    }
    
    var body: some View {
        
        ZStack(alignment: .topTrailing) {
            VStack {
                MyMontserratText(
                    text: value?.value ?? "",
                    fontSize: 10,
                    color: isSelected ? .white : .black,
                    fontWeight: .bold
                )
                .frame(width: geometry.size.width * 0.2 ,height: geometry.size.height * 0.04)
                .background( value?.stock == "0"
                             ? Color.gray.opacity(0.2) // disabled look
                             : (isSelected ? AppColors.primary : AppColors.primaryLight))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .scaleEffect(isSelected ? 1.05 : 1.0) // 🔥 Animate selection scale
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                .onTapGesture {
                    guard let availableStock = Int(value?.stock ?? "0") else { return }
                    let currentCartCount = viewModel.productDetail?.cartCount ?? 0
                    
                    if currentCartCount >= availableStock {
//                        SnackBarManager.shared.show(
//                            title: "Quantity Reached",
//                            message: "Out of stock for this item.",
//                            type: .error
//                        )
                        return
                    }
                    withAnimation(.spring()) {
                                  // Update selection
                    selectedValues.removeAll { $0["name"] == attributeKey }
                    selectedValues.append(["name": attributeKey, "value": value?.value ?? ""])
                        shake.toggle()
                    }
                }
                .animation(.easeInOut(duration: 0.1).repeatCount(3, autoreverses: true), value: shake)
                .accessibilityLabel("Select \(value?.value ?? "") for \(attributeKey), \(isSelected ? "selected" : "not selected"), at index \(valueIndex)")
            }
            
            // Badge OUTSIDE (like Flipkart)
            if value?.stock == "0" {
                MyMontserratText( text: "outofStock", fontSize: w * 0.02, color: .white, fontWeight: .bold )
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(AppColors.redColor)
                    .clipShape(Capsule())
                    .offset(x: 6, y: -6) // moves it outside top-right corner
                    .transition(.opacity.combined(with: .scale)) // 🔥 Smooth fade-in
                    .animation(.easeInOut(duration: 0.3), value: value?.stock)
            }
        }
      
    }
}



struct FeaturesSectionView: View {
    let features: [String]?
    @Binding var isExpanded: Bool
    
    var body: some View {
        VStack {
            HStack {
                MyMontserratText(
                    text: "Features",
                    fontSize: w * 0.0374,
                    color: .black,
                    fontWeight: .bold
                )
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundColor(AppColors.primary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .onTapGesture {
                        withAnimation {
                            isExpanded.toggle()
                        }
                    }
                    .accessibilityLabel(isExpanded ? "Collapse Features" : "Expand Features")
            }
            .onTapGesture {
                withAnimation {
                    isExpanded.toggle()
                }
            }
            //.padding(.vertical, 10)
            
            if isExpanded {
                VStack(alignment: .leading, spacing: 5) {
                    
                    if let features = features, !features.isEmpty {
                        ForEach(Array(features.enumerated()), id: \.element) { index, feature in
                            HStack(alignment: .top,spacing:10) {
                                Image(ImageUtils.ProductViewImage.check)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 18, height: 18)
                                    .padding(0)
                                MyMontserratText(text: "\(feature)", fontSize: w * 0.0374, color: AppColors.threeText , fontWeight: .medium).accessibilityLabel("Feature \(index + 1): \(feature)")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            //.padding(.horizontal)
                        }
                    } else {
                        ErrorMessageView(message: "msgFeaturesNotAva")
                    }
                }
            }
        }
        
        .background(Color.white)
    }
}

struct ProductDetailsSectionView: View {
    let details: ProductDetail
    let geometry: GeometryProxy
    @Binding var isExpanded: Bool
    
    var body: some View {
        VStack {
            HStack {
                MyMontserratText(
                    text: "Product Details",
                    fontSize: w * 0.0374,
                    color: .black,
                    fontWeight: .bold
                )
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundColor(AppColors.primary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .onTapGesture {
                        withAnimation {
                            isExpanded.toggle()
                        }
                    }
                    .accessibilityLabel(isExpanded ? "Collapse Product Details" : "Expand Product Details")
            }.onTapGesture {
                withAnimation {
                    isExpanded.toggle()
                }
            }
            
            .padding(.vertical, 10)
            if isExpanded {
                VStack(alignment: .leading, spacing: 10) {
                    // showProductDetails("Brand",  details.brandname ?? "", geometry)
                    if let name = details.name {
                        showProductDetails("Product Name", name.capitalized, geometry)
                    }
                    if let material = details.material, !material.isEmpty {
                        showProductDetails("Material", material.capitalized, geometry)
                    }
                    if let shape = details.shape, !shape.isEmpty {
                        showProductDetails("Shape", shape.capitalized, geometry)
                    }
                    if let usage = details.usage, !usage.isEmpty {
                        showProductDetails("Usage", usage.capitalized, geometry)
                    }
                }
            }
        }
        .foregroundColor(.black)
        .background(Color.white)
    }
    
    func showProductDetails(_ key: String,_ value: String?,_ geometry: GeometryProxy) -> some View {
        VStack {
            HStack {
                MyMontserratText(text: "\(key)", fontSize: geometry.size.width * 0.032, color: AppColors.threeText , fontWeight: .medium)
                
                Spacer()
                MyMontserratText(text: value ?? "", fontSize: geometry.size.width * 0.032, color: .black, fontWeight: .medium)
            }
            // .padding(.horizontal)
            .padding(.bottom, 10)
        }
    }
}

#Preview {
    ProductDetailView(productId: 983, attributesSeletedChoosen: nil)
}


struct ExpandableTextView: View {
    let text: String
    let lineLimit: Int
    
    @State private var expanded = false
    @State private var isTruncated = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ZStack(alignment: .topLeading) {
                Text(text)
                    .font(localizationManager.currentLanguage == "ar" ? .custom("Rubik", size: 16): .custom("Montserrat", size: 16))
                    .foregroundColor(AppColors.threeText)
                    .lineLimit(expanded ? nil : lineLimit)
                    .background(
                        Text(text)
                            .font(.custom("Montserrat-Regular", size: 16))
                            .lineLimit(lineLimit)
                            .background(GeometryReader { proxy in
                                Color.clear.onAppear {
                                    let totalHeight = proxy.size.height
                                    let lineHeight = UIFont(name: localizationManager.currentLanguage == "ar" ? "Rubik" : "Montserrat", size: 16)?.lineHeight ?? 20
                                    
                                    // If text takes more than lineLimit * lineHeight, it's truncated
                                    if totalHeight > lineHeight * CGFloat(lineLimit) {
                                        isTruncated = true
                                    }
                                }
                            })
                            .hidden()
                    )
                    .animation(.easeInOut, value: expanded)
            }
            
            if isTruncated {
                Button(action: {
                    expanded.toggle()
                }) {
                    Text(expanded ? "Show Less" : "Read More")
                        .font(localizationManager.currentLanguage == "ar" ? .custom("Rubik", size: 14): .custom("Montserrat", size: 14))
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct ZoomableImageView: View {
    var animation: Namespace.ID
    @Binding var isZoomedIn: Bool
    @State private var isScrollingView = true
    
    let images: [String]?
    @Binding var currentPage: Int
    
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    @State private var isImageZoomed = true
    var body: some View {
        GeometryReader { geometry in
            
            VStack {
                if let images = images, !images.isEmpty {
                    
                    VStack {
                        // Close Button
                        HStack {
                            Spacer()
                            Button {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isZoomedIn = false
                                }
                            } label: {
                                Image("imgCancel")
                                    .padding(geometry.size.width * 0.03)
                                    .background(AppColors.textFieldBgColor)
                                    .frame(width: geometry.size.width * 0.1067,
                                           height: geometry.size.width * 0.1067)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Zoomable Images in TabView
                        TabView(selection: $currentPage) {
                            ForEach(Array(images.enumerated()), id: \.element) { index, url in
                                ZoomableImageViewSingle(imageURL: url, currentPage: $currentPage)
                                    .tag(index)
                            }
                        }
                        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                        .matchedGeometryEffect(id: "image", in: animation)
                        .frame(height: geometry.size.height - 70)
                        .scrollDisabled(isImageZoomed)
                        .indexViewStyle(.page(backgroundDisplayMode: .always))
                        .onAppear {
                            UIPageControl.appearance().currentPageIndicatorTintColor = .brown
                            UIPageControl.appearance().pageIndicatorTintColor = .systemGray
                        }
                        
                        
                        Spacer()
                    }
                    
                }
            }
            .background(.ultraThinMaterial)
            .frame(height: h)
     
        }
    }
}


struct ZoomableImageViewSingle: View {
    let imageURL: String
    @Binding var currentPage: Int
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    var body: some View {
        GeometryReader { geo in
            WebImage(url: URL(string:imageURL),
                     options: [.highPriority, .retryFailed]) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: scale > 1 ? .fill : .fit)
                    .scaleEffect(scale)
                    .offset(offset)
                // ✅ Gestures go on image instead of TabView
                // Add this to your WebImage gestures
                    .onTapGesture(count: 2) {
                        withAnimation(.spring()) {
                            if scale == 1.0 {
                                scale = 2.0 // Or a predefined zoom level
                            } else {
                                scale = 1.0
                            }
                            lastScale = scale
                            offset = .zero
                            lastOffset = .zero
                        }
                    }
                    .gesture(
                        SimultaneousGesture(
                            // Pinch-to-zoom
                            MagnificationGesture()
                                .onChanged { value in
                                    let delta = value / lastScale
                                    lastScale = value
                                    var newScale = scale * delta
                                    newScale = min(max(newScale, 1), 4)
                                    scale = newScale
                                }
                                .onEnded { _ in
                                    lastScale = 1
                                },
                            // Only allow drag when zoomed
                            scale > 1 ?  DragGesture()
                                .onChanged { value in
                                    guard scale > 1 else { return }
                                    
                                    // Detect layout direction
                                    let isRTL = localizationManager.currentLanguage == "ar"
                                    let directionMultiplier: CGFloat = isRTL ? -1 : 1
                                    
                                    offset = CGSize(
                                        width: lastOffset.width + value.translation.width * directionMultiplier,
                                        height: lastOffset.height + value.translation.height
                                    )
                                }
                                .onEnded { _ in
                                    guard scale > 1 else { return }
                                    withAnimation {
                                        offset = boundedOffset(for: offset, in: geo.size)
                                        lastOffset = offset
                                    }
                                } : nil
                        )
                    )
                
                
            } placeholder: {
                Image("placeholder_image")
                    .resizable()
                    .scaledToFit()
                    .padding(10)
            }
          
            .indicator(.activity)
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .frame(width: geo.size.width,
                   height: geo.size.height)
            
        }
        .onChange(of: currentPage) { oldValue, newValue in
            withAnimation(.spring()) {
                scale = 1.0
                lastScale = 1.0
                offset = .zero
                lastOffset = .zero
            }
        }
//        .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
//        .environmentObject(localizationManager)
      
      
    }
    
    
    
    private func boundedOffset(for offset: CGSize, in size: CGSize) -> CGSize {
        let maxX = (scale - 1) * size.width / 2
        let maxY = (scale - 1) * size.height / 2
        
        let newX = min(max(offset.width, -maxX), maxX)
        let newY = min(max(offset.height, -maxY), maxY)
        
        return CGSize(width: newX, height: newY)
    }
}
