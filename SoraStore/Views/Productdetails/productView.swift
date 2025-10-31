import SwiftUI
import SDWebImageSwiftUI
import CoreData



struct ProductDetailView: View {
    @StateObject private var viewModel = ProductDetailViewModel()
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    @StateObject private var store = ProductStore.shared
    @StateObject private var globalViewModel = GlobalApisViewModel()
    @State private var isFeaturesExpanded = false
    @State private var currentPage = 0
    @State private var isProductDetailsExpanded = false
    @State private var selectedValues: [[String: String]] = [[:]]
    @State private var showValidationError: Bool = false
    let productId: Int
    // let attributesSeletedChoosen: [AttributesChoosenModel]?
    //   let addStockInCart:Int?
    
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var router: AppRouter
    @State private var selectedColor = false
    @State private var showShareSheet = false
    @State private var downloadedImage: UIImage?
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = DebounceVM()
    @Namespace private var animationZoom
    @State private var isZoomedIn = false
    @State private var offsetY: CGFloat = -4
    
    @State private var isConfirmCard = false
    
    @State private  var strSize = ""
    @State private  var stockQuantity = 0
    @State private  var isAddStockAlready = false
    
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
                    ZStack{
                    if let details = viewModel.productDetail {
                       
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
                                                            store.addOrUpdateProduct(productId: productId.description, count: 0, favourite: details.isfavourite ?? false)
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
                                        
                                        ExpandableTextView(text: details.description ?? "", lineLimit: 1)
                                        
                                        // Group {
                                        // Color
                                        if let color = details.variants?.color, !color.isEmpty {
                                            ColorsView(colors: color, geometry: geometry, selectedValues: $selectedValues, selected: $selectedColor) { imageUrl in
                                                viewModel.productDetail?.images = [imageUrl]
                                                viewModel.productDetail?.cartCounts = 0
                                                
                                            }
                                            // Size And Color
                                        } else if let sizeAndColor = details.variants?.sizeColor, !sizeAndColor.isEmpty {
                                            ColorsAndSizeViewPreview(variants: sizeAndColor,geometry: geometry, selectedValues: $selectedValues, selected:  $selectedColor) { imageUrl in
                                                viewModel.productDetail?.images = [imageUrl]
                                            } onSelectColorAndSize: {
                                                viewModel.productDetail?.cartCounts = 0
                                            }

                                        } else if let sizedOnlyList = details.variants?.size, !sizedOnlyList.isEmpty {
                                            SizeVariantTypeView(sizedList: sizedOnlyList, geometry: geometry, selectedValues:  $selectedValues) {
                                                viewModel.productDetail?.cartCounts = 0
                                            }
                                        }
                                        
                                        //  AttributesView(attributes: details.attributes, geometry: geometry, selectedValues: $selectedValues)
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
                            
                        
                    } else if !viewModel.errorMessage.isEmpty {
                        VStack {
                            Spacer()
                            ErrorMessageView(message: viewModel.errorMessage)
                                .foregroundColor(.red)
                                .padding()
                            Spacer()
                        }
                        
                    }
                        if newLoader {
                            Color.white
                                .ignoresSafeArea()
                                .opacity(overlayOpacity) // Apply opacity to the entire overlay
                                .overlay(
                                    VStack {
                                        LottieView1( "loading_animation")
                                            .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                        
                                    }
                                )
                                .transition(.opacity) // This transition applies when 'newLoader' changes
                                .zIndex(1)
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
           // localizationManager.changeLanguage(to: "ar")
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
        overlayOpacity = 1.0 // Ensure full opacity at the start
        await viewModel.fetchProductDetail(id: productId)
        
       
        
       // DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { // Increased initial delay
           // withAnimation(.easeInOut(duration: 0.1)) { // Adjusted fade-out duration
                overlayOpacity = 0.0 // Start the fade-out animation
           // }
       
       //     DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { // Matches fade-out duration
                newLoader = false // Remove the loader entirely
            preloadAllProductImages(viewModel.productDetail?.images ?? [""])
           // }
       // }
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
            if details.outOfStock ?? false {
                outOfStockButton()
            } else {
                addToCartButton(details: details)
            }
        }
        .padding(w * 0.02)
        .frame(height: h * 0.08)
        .frame(maxWidth: w)
        .background(AppColors.primary)
        .clipShape(RoundedRectangle(cornerRadius: w * 0.0427))
        .onTapGesture {
            #if os(iOS)
            let impactMed = UIImpactFeedbackGenerator(style: .medium)
            impactMed.impactOccurred()
            #endif
            handleAddTap(details: details)
        }
        
        
        
        .fullScreenCover(isPresented:  $isConfirmCard, content: {
            let addToCartQuantity = details.cartCounts
          
            AddToCartConfirmCard(imageURL: details.images?.first, title: details.name ?? "", variantSummary: strSize, quantity: addToCartQuantity == 0 ? 1: addToCartQuantity, stockQuantity: stockQuantity, isAddStockAlready: isAddStockAlready) {
                isConfirmCard = false
            } onAddToCart: { stockAddToCart in
                viewModel.productDetail?.cartCounts = stockAddToCart
                addToCardApiCall(details: details)
            }
            .ignoresSafeArea()
            .presentationBackground(AppColors.presentViewColor.opacity(0.1))
            .transition(.opacity.animation(.easeOut(duration: 0.2)))
        })
      
    }
    
    private func addToCartButton(details: ProductDetail) -> some View {
        MyMontserratText(text: "Add to Cart", color: .white, fontWeight: .bold)
            .frame(height: h * 0.07)
        
    }
    
    private func outOfStockButton() -> some View {
        MyMontserratText(text: "outofStock", color: AppColors.primary, fontWeight: .bold)
            .frame(height: h * 0.07)
            .frame(maxWidth: w)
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
            MyMontserratText(text: "\(details.cartCounts ?? 0)", color: .white, fontWeight: .bold)
                .scaleEffect(details.cartCounts == 0 ? 1.0 : 1.1)
                .animation(.easeInOut(duration: 0.3), value: details.cartCounts)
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
    
    func getSelectedValues() -> (selectedSize: String, selectedColor: String) {
        let selectedSize = selectedValues.first { $0["name"] == "size" }?["value"] ?? "Not Selected"
        let selectedColor = selectedValues.first { $0["name"] == "color" }?["value"] ?? "Not Selected"
        return (selectedSize, selectedColor)
    }
    
    
    private func handleAddTap(details: ProductDetail) {
//         if SessionManager.shared.isGuest {
//             router.navigate(to: .login)
//             return
//        }
        vm.tapped = true
        let quantity = details.cartCounts ?? 0
   
        if  details.variants?.single?.isAvailable ?? false {
            if Int(details.variants?.single?.stock ?? "0") ?? 0 <= quantity {
                SnackBarManager.shared.show(
                    title: "QuantityReached",
                    message: "outofStockMessage", // Changed message to indicate stock limit
                    type: .error // Assuming a .error type exists for visual indication of a problem
                )
                return
            }
            strSize =  ""
            stockQuantity = Int(details.variants?.single?.stock ?? "0") ?? 0
        } else if let sizeColor = details.variants?.sizeColor, !sizeColor.isEmpty  {
            let filteredSizeColor = sizeColor.first { $0.color == getSelectedValues().selectedColor }
            let getStock = filteredSizeColor?.sizes?.first {$0.size == getSelectedValues().selectedSize}
            
            if getStock == nil {
                SnackBarManager.shared.show(
                    title: "",
                    message: "productDetails",
                    type: .error
                )
                
                return
            }
            
            if Int(getStock?.stock ?? "0") ?? 0 <= quantity {
                SnackBarManager.shared.show(
                    title: "QuantityReached",
                    message: "outofStockMessage", // Changed message to indicate stock limit
                    type: .error // Assuming a .error type exists for visual indication of a problem
                )
                return
            }
            if let selectedVariant = viewModel.productDetail?.cartVariant {
                // Filter for the first cartVariant where the first attribute's value matches the selectedColor and selectedSize
                if let filteredSizeColor = selectedVariant.first(where: { variant in
                    // Ensure that both selectedColor and selectedSize are found in the attributes_choosen
                    let colorMatch = variant.attributes_choosen?.first(where: { $0.value?.lowercased() == getSelectedValues().selectedColor.lowercased() }) != nil
                    let sizeMatch = variant.attributes_choosen?.first(where: { $0.value?.lowercased() == getSelectedValues().selectedSize.lowercased() }) != nil
                    
                    return colorMatch && sizeMatch // Only return the variant if both attributes match
                }) {
                    // You found a matching cartVariant, handle it here
                    print("Found matching variant: \(filteredSizeColor)")
                    viewModel.productDetail?.cartCounts = filteredSizeColor.quantity
                    isAddStockAlready = true
                } else {
                    isAddStockAlready = false
                }
            }
            
            strSize = getStock?.size ?? ""
            stockQuantity = Int(getStock?.stock ?? "0") ?? 0
        
        } else if let color = details.variants?.color, !color.isEmpty {
            let selectedColor = selectedValues.first { $0["name"] == "color" }?["value"] ?? "Not Selected"
            let getStock = color.first {$0.color?.lowercased() == selectedColor.lowercased()}
            
            if getStock == nil {
                SnackBarManager.shared.show(
                    title: "",
                    message: "productDetails",
                    type: .error
                )
                
                return
            }
            
            if Int(getStock?.stock ?? "0") ?? 0 <= quantity {
                SnackBarManager.shared.show(
                    title: "QuantityReached",
                    message: "outofStockMessage", // Changed message to indicate stock limit
                    type: .error // Assuming a .error type exists for visual indication of a problem
                )
                return
            }
            if let selectedVariant = viewModel.productDetail?.cartVariant {
                // Filter for the first cartVariant where the first attribute's value matches the selectedColor and selectedSize
                if let filteredSizeColor = selectedVariant.first(where: { variant in
                    // Ensure that both selectedColor and selectedSize are found in the attributes_choosen
                    let colorMatch = variant.attributes_choosen?.first(where: { $0.value?.lowercased() == getSelectedValues().selectedColor.lowercased() }) != nil
                   
                    
                    return colorMatch // Only return the variant if both attributes match
                }) {
                    // You found a matching cartVariant, handle it here
                    print("Found matching variant: \(filteredSizeColor)")
                    viewModel.productDetail?.cartCounts = filteredSizeColor.quantity
                    isAddStockAlready = true
                } else {
                    isAddStockAlready = false
                }
            }
            strSize = getStock?.color ?? ""
            stockQuantity = Int(getStock?.stock ?? "0") ?? 0
        } else if let sized = details.variants?.size, !sized.isEmpty {
            let selectedSize = selectedValues.first { $0["name"] == "size" }?["value"] ?? "Not Selected"
            let getStock = sized.first {$0.size == selectedSize}
        
            if getStock == nil {
                SnackBarManager.shared.show(
                    title: "",
                    message: "productDetails",
                    type: .error
                )
                return
            }
            
            if Int(getStock?.stock ?? "0") ?? 0 <= quantity {
                SnackBarManager.shared.show(
                    title: "QuantityReached",
                    message: "outofStockMessage", // Changed message to indicate stock limit
                    type: .error // Assuming a .error type exists for visual indication of a problem
                )
                
                return
            }
            if let selectedVariant = viewModel.productDetail?.cartVariant {
                if let filteredSize = selectedVariant.first(where: { variant in
                    let sizeMatch = variant.attributes_choosen?.first(where: { $0.value?.lowercased() == getSelectedValues().selectedSize.lowercased() }) != nil
                    
                    return sizeMatch // Only return the variant if both attributes match
                }) {
                    viewModel.productDetail?.cartCounts = filteredSize.quantity
                    isAddStockAlready = true
                } else {
                    isAddStockAlready = false
                }
            }
            strSize = getStock?.size ?? ""
           
            stockQuantity = Int(getStock?.stock ?? "0") ?? 0
        }
        
     
        
        withAnimation {
            isConfirmCard = true
        }
    }
    
    private func addToCardApiCall(details: ProductDetail) {
        
        offsetY = -80
        withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
      //  if SessionManager.shared.isLoggedIn {
            let cartCount = viewModel.productDetail?.cartCounts ?? 0
            Task {
               
                await viewModel.addToCart(product_id: productId.description, attributesChoosen: selectedValues, quantity: cartCount.description) { response in
                    bottomValueUpdate.cartItemCount = response?.cartCount ?? 0
                    if response?.status ?? false {
                        viewModel.productDetail?.cartCounts = cartCount
                        isConfirmCard = false
                    }
                }
                await apiCall()
            }
       // }
            offsetY = -4
        }
    }
    
    private func handleRemoveTap(details: ProductDetail) {
        if let missing = isSelectionValid {
            showMissingSelectionMessage(missing: missing)
            return
        }
        
        offsetY = -80
        withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
        //if SessionManager.shared.isLoggedIn {
            let updatedQuantity = max((details.cartCounts ?? 0) - 1, 0)
            Task {
                await viewModel.addToCart(product_id: productId.description, attributesChoosen: selectedValues, quantity: updatedQuantity.description) { response in
                    if response?.status ?? false {
                        viewModel.productDetail?.cartCounts = updatedQuantity
                        bottomValueUpdate.cartItemCount -= 1
                        store.addOrUpdateProduct(productId: productId.description, count: updatedQuantity, favourite: viewModel.productDetail?.isfavourite ?? false)
                    }
                }
            }
//        } else if SessionManager.shared.isGuest {
//            let updatedQuantity = max((details.cartCounts ?? 0) - 1, 0)
//            addToCart(quantity: "\(updatedQuantity)")
//            viewModel.productDetail?.cartCounts = updatedQuantity
//            bottomValueUpdate.cartItemCount -= 1
//        }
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
                            router.navigate(to: .productDetailView(productId: product.id))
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
            router.navigate(to: .productDetailView(productId: product.id))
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
                        ImageViewDetails(urlString: image)
                            .scaledToFill() // keep correct aspect
                            .tag(index)
                            .onTapGesture {
                                withAnimation(.spring()) {
                                    actionZoomHandle()
                                }
                            }
                        
//                                WebImage(url: URL(string: image),options: [.highPriority, .retryFailed]) { image in
//                                    image
//                                        .resizable()
//                                        .scaledToFit()
//                                        .opacity(imageOpacity)
//                                        .onAppear {
//                                            withAnimation(.easeInOut(duration: 0.1)) {
//                                                imageOpacity = 1.0
//                                            }
//        
//                                        }
//        
//                                } placeholder: {
//                                    Image("placeholder_image")
//                                        .resizable()
//                                        .scaledToFit()
//                                        .frame(width: geometry.size.width, height: geometry.size.height * 0.4)
//                                        .padding(10)
//        
//                                }
//                                .onSuccess { uiImage, _, _ in
//                                    let size = uiImage.size
//                                    DispatchQueue.main.async {
//                                        withAnimation(.easeInOut(duration: 0.1)) {   // 👈 smooth animation
//                                            imageWidth = size.width
//                                            imageHeight = size.height
//                                        }
//                                    }
//                                }
//                                .scaledToFill() // keep correct aspect
//                                .transition(.fade(duration: 0.25))
//                                .tag(index)
//                                .onTapGesture {
//                                    actionZoomHandle()
//                                }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .matchedGeometryEffect(id: "image", in: animation)
                .frame(width: geometry.size.width,
                       height: imageWidth > 0 ? geometry.size.width * (imageHeight  / imageWidth) + 60 : (geometry.size.height * 0.52) + 60)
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
    let colors: [ColorVariant]?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type
    @Binding var selected: Bool // Still tracks if *any* color is selected
    let onSelectColorImage: (_ imageUrl:String) -> Void
  //  let onSeletedColor:()->Void
    
    var body: some View {
        VStack (alignment: .leading) {
            if let colors = colors, !colors.isEmpty {
                MyMontserratText(text: TextUtils.ProductViewText.availableColors, fontWeight: .bold)
                ColorsListView(colors: colors, geometry: geometry, selectedValues: $selectedValues, selected: $selected,onSelectColorImage: onSelectColorImage)
            }
            
        }
    }
}

struct ColorsListView: View {
    let colors: [ColorVariant]
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type
    @Binding var selected: Bool
    @StateObject private var viewModel = ProductDetailViewModel()
    let onSelectColorImage: (_ imageUrl:String) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            Spacer(minLength: 5)
            HStack(spacing: w * 0.032) {
                ForEach(Array(colors.enumerated()), id: \.1.id) { index, color in
                    let isColorSelected = selectedValues.contains { dict in
                        dict["name"] == "color" && dict["value"] == color.color
                    }
                    ZStack(alignment: .topTrailing) {
                        ColorItemView(
                            color: color,
                            geometry: geometry,
                            isSelected: isColorSelected,
                            onSelect: {
                                guard let availableStock = Int(color.stock ?? "0") else { return }
                                let currentCartCount = viewModel.productDetail?.cartCounts ?? 0
                                
                                if currentCartCount >= availableStock {
                                    return
                                }
                                onSelectColorImage(color.colorImage ?? "")
                                // Remove existing color selection if any
                                selectedValues.removeAll { $0["name"] == "color" }
                                //selectedValues.removeAll { $0["name"] == "Color" }
                                // Add the new color selection
                                selectedValues.append(["name": "color", "value": color.color ?? ""])
                                selected = true // Mark that a color has been selected
                                print("Selected color: \(color.color ?? "N/A")")
                            }
                            //
                        )
                        .padding(.leading ,4)
                        .padding(.trailing ,4)
                        
                        
                        if color.stock == "0" {
                            badge(text: "outofStock")
                        }
                        
                        
                    }
                }
            }
            //  .matchedGeometryEffect(id: "image", in: animationZoom)
            Spacer(minLength: 5)
        }
        
    }
    
    private func badge(text: String) -> some View {
        MyMontserratText(
            text: text,
            fontSize: geometry.size.width * 0.02,
            color: .white,
            fontWeight: .bold
        )
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(AppColors.redColor)
        .clipShape(Capsule())
        .offset(x: 6, y: -6)
    }
}



struct ColorItemView: View {
    let color: ColorVariant
    let geometry: GeometryProxy
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        
        ImageView(urlString: color.colorImage ?? "")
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
    ProductDetailView(productId: 905)
}


struct ExpandableTextView: View {
    let text: String
    let lineLimit: Int

    @State private var expanded = false
    @State private var isTruncated = false
    @ObservedObject var localizationManager = LocalizationManager.shared

    var body: some View {
        // ✅ Clean text before displaying
        let cleanText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        VStack(
            alignment: localizationManager.currentLanguage == "ar" ? .trailing : .leading,
            spacing: 4
        ) {
            // MARK: - Main Text
            Text(cleanText)
                .font(localizationManager.currentLanguage == "ar"
                      ? .custom("Rubik", size: 16)
                      : .custom("Montserrat", size: 16))
                .foregroundColor(AppColors.threeText)
                .lineLimit(expanded ? nil : lineLimit)
                .multilineTextAlignment(localizationManager.currentLanguage == "ar" ? .trailing : .leading)
                .frame(maxWidth: .infinity, alignment: localizationManager.currentLanguage == "ar" ? .trailing : .leading)
                .background(
                    Text(cleanText)
                        .font(localizationManager.currentLanguage == "ar"
                              ? .custom("Rubik", size: 16)
                              : .custom("Montserrat", size: 16))
                        .lineLimit(lineLimit)
                        //.multilineTextAlignment(localizationManager.currentLanguage == "ar" ? .trailing : .leading)
                       // .frame(maxWidth: .infinity, alignment: localizationManager.currentLanguage == "ar" ? .trailing : .leading)
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onAppear {
                                        let size = cleanText.boundingRect(
                                               with: CGSize(width: geometry.size.width, height: .greatestFiniteMagnitude),
                                               options: .usesLineFragmentOrigin,
                                               attributes: [.font: UIFont.systemFont(ofSize: UIFont.systemFontSize)],
                                               context: nil
                                           )
                                        DispatchQueue.main.async {
                                            isTruncated = size.height > geometry.size.height
                                        }
                                    }
                            }
                        )
                        .hidden()
                )
                .animation(.easeInOut, value: expanded)

            // MARK: - Read More / Show Less Button
            if isTruncated {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        expanded.toggle()
                    }
                } label: {
                    Text(expanded
                         ? (localizationManager.currentLanguage == "ar" ? "عرض أقل" : "Show Less")
                         : (localizationManager.currentLanguage == "ar" ? "قراءة المزيد" : "Read More"))
                        .font(localizationManager.currentLanguage == "ar"
                              ? .custom("Rubik", size: 14)
                              : .custom("Montserrat", size: 14))
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                       // .frame(maxWidth: .infinity, alignment: localizationManager.currentLanguage == "ar" ? .trailing : .leading)
                }
            }
        }
       // .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
    }
}


struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
