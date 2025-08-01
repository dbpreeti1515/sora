import SwiftUI
import SDWebImageSwiftUI
import CoreData

struct ProductDetailView: View {
    @StateObject private var viewModel = ProductDetailViewModel()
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
    private func addToCart() {
//        guard let stock = viewModel.productDetail?.available_stock, stock > 0 else {
//            SnackBarManager.shared.show(
//                title: "outofStock",
//                message: "msgProductQty",
//                type: .warning
//            )
//            return
//        }

  
        
        if let missing = isSelectionValid {
            let message = LocalizationManager.shared.currentLanguage == "en" ? "Please select \(missing) before adding to cart." : "يرجى اختيار \(missing) قبل الإضافة إلى السلة."
            let title = LocalizationManager.shared.currentLanguage == "en" ? "Missing \(missing.capitalized)" : "\(missing.capitalized) مفقود"

            SnackBarManager.shared.show(
                title: title,
                message:  message,
                type: .warning
            )
            return
        }
 

        if SessionManager.shared.isGuest {
            if let quantity = CoreDataManager.shared.getCartItemQuantity(productId: productId.description) {
                print("Already in cart: quantity = \(quantity)")
                SnackBarManager.shared.show(
                    title: "addedtoCart",
                    message: "msgAddToCartSuccessfully",
                    type: .warning
                )
            } else {
                print("First time adding")
                self.viewModel.productDetail?.added_to_cart = "true"
                let price = viewModel.productDetail?.discounted_price ?? ""
                
                let filtered = price.filter { "0123456789.".contains($0) }
                CoreDataManager.shared.addCartItem(productId: productId.description, quantity: 1, price:  filtered, attribute: selectedValues.toJSON() ?? "")
                
                SnackBarManager.shared.show (
                    title: "addedtoCart",
                    message: "msgAddToCartSuccessfully",
                    type: .success
                )
            }
        } else if SessionManager.shared.isLoggedIn {
            Task {
                // selectedValues is already in the correct format for your API if it matches the JSON example
                await viewModel.addToCard(product_id: productId.description, attributesChoosen: selectedValues)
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
            GeometryReader { geometry in
                VStack {
                    if let details = viewModel.productDetail {
                        ZStack{
                            ScrollView {
                                LazyVStack(alignment: .leading, spacing: 12) {
                                    ZStack(alignment: .top) {
                                        CarouselView(images: details.images, geometry: geometry, currentPage: $currentPage)
                                        
                                        HeaderButtonsView(
                                            geometry: geometry,
                                            details: viewModel.productDetail,
                                            
                                            shareProduct: {
                                                //                                        SnackBarManager.shared.show(
                                                //                                          title: "Under Development", // A more friendly title
                                                //                                          message: "This product is currently under development. Stay tuned for updates!", // More user-friendly message
                                                //                                          type: .info
                                                //                                        )
                                                
                                                // downloadImage(from:  details.images?.first ?? "")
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
                                                    Task { await viewModel.addToFavorite(product_id: productId.description) }
                                                }
                                            }
                                        )
                                        .sheet(isPresented: $showShareSheet) {
                                            //  if let image = downloadedImage {
                                            ShareSheet(activityItems: [
                                                details.name ?? "",
                                                details.description ?? "",
                                                URL(string: APIConstants.shareUrl + "/product/\(productId)")!,
                                            ])
                                            // }
                                        }
                                    }
                                    
                                    VStack(spacing: 12) {
                                        ProductInfoView(details: details, geometry: geometry)
                                        
                                        ExpandableTextView(text: details.description ?? "", lineLimit: 3)
                                        
                                        
                                        ColorsView(colors: details.available_colors, geometry: geometry, selectedValues: $selectedValues, selected: $selectedColor)
                                        
                                        
                                        AttributesView(attributes: details.attributes, geometry: geometry, selectedValues: $selectedValues)
                                        
                                        if let attributes = attributesSeletedChoosen, !attributes.isEmpty {
                                            
                                            CustomButton(title:  "alreadyCart",height: w * 0.16, fontWeight: .bold) {
                                                SnackBarManager.shared.show(
                                                    title: "",
                                                    message: "alreadyInCart",
                                                    type: .warning
                                                )
                                            }
                                            .padding(.top , 12)
                                            
                                        } else {
                                            
                                            CustomButton(title: "Add to Cart",height: w * 0.16, fontWeight: .bold) {
                                                addToCart()
                                            }
                                            .padding(.top , 12)
                                        }
                                        
                                        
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
                                        products: details.similarProducts
                                    )
                                    .padding(.top , 12)
                                }
                                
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
                            HeaderView(title: "")
                            Spacer()
                            ErrorMessageView(message: viewModel.errorMessage)
                                .foregroundColor(.red)
                                .padding()
                            Spacer()
                        }
                        
                    } else {
                        VStack {
                            HeaderView(title: "")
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
                .task {
                    newLoader = true     // Show loader initially

                    overlayOpacity = 0.8 // Ensure full opacity at the start
                    await viewModel.fetchProductDetail(id: productId)
                    for items in attributesSeletedChoosen ?? [] {
                        selectedValues.append(["name":items.name ?? "", "value":items.value ?? ""])
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                        withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                            overlayOpacity = 0.0 // Start the fade-out animation
                        }

                        // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                        // This duration should match or be slightly longer than the 'withAnimation' duration.
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                            newLoader = false // Remove the loader entirely
                        }
                    }

                }
                .scrollIndicators(.hidden)
               //
            }
            
        }
        .enableSwipeBack()
   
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
}

struct SimilarProducts: View {
    var title: String?
    var id: Int?
    var products: [ProductModel]?
    @EnvironmentObject var router: AppRouter
    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width
    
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
                            ProductCard1(
                                product: product,
                                onHeartTap: { print("Added to favorites") },
                                onCartTap: { print("Added to cart") }
                            )
                        }
                    }
                }
                .padding(.horizontal, screenWidth * 0.04)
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
  

    var body: some View {
        HStack(alignment: .top) {
            Button(action: {
                router.navigateBack()
            }) {
                Image("imgbackArrow")
                    .padding(geometry.size.width * 0.03)
                    .background(AppColors.textFieldBgColor)
                    .frame(width: geometry.size.width * 0.1067, height: geometry.size.width * 0.1067)
                    .clipShape(Circle())
            }
            Spacer()
            VStack {
                Button(action: addToFavorite) {
                    Image(details?.wishlist_status == "true" ? "imglike" : "heartt") // Conditional image
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geometry.size.width * 0.06, height: geometry.size.height * 0.04)
                                    .padding(10)
                                    .background(AppColors.textFieldBgColor)
                                    .clipShape(Circle())
                                    .foregroundColor(details?.wishlist_status == "true"  ? .red : AppColors.primary) // Change color based on state
                                    .accessibilityLabel(details?.wishlist_status == "true"  ? "Remove from favorites" : "Add to favorites")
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
    @Binding var currentPage: Int

    var body: some View {
        if let images = images, !images.isEmpty {
            VStack {
                Spacer(minLength: w * 0.1)
                TabView(selection: $currentPage) {
                    ForEach(Array(images.enumerated()), id: \.element) { index, image in
                        WebImage(url: URL(string: image),options: [.highPriority, .retryFailed]) { image in
                            image
                                .resizable()
                                .scaledToFit()
                            
                        } placeholder: {
                            
                            ProgressView()
                                .tint(AppColors.primary)
                                .frame(width: 42, height: 42, alignment: .center)
                               
                        }
                            .indicator(.activity)
                            .scaledToFit()
                            .frame(width: geometry.size.width * 0.6, height: geometry.size.height * 0.4)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                          
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: geometry.size.height * 0.4)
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
                Spacer()
            }
            .background(AppColors.cartBgColor)
            
        } else {
            ErrorMessageView(message: "ImagesAvailable")
        }
    }
}

struct ProductInfoView: View {
    let details: ProductDetail
    let geometry: GeometryProxy

    var body: some View {
            VStack(spacing: 6) {
                MyMontserratText(text: details.name ?? "", fontSize: w * 0.0534, fontWeight: .bold)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top,14)
        
                HStack(spacing: 6) {
                
                    MyMontserratText(text: details.discounted_price ?? "",color: AppColors.threeText,
                                     fontWeight: .bold)
                       
                    MyMontserratText(text: details.price ?? "",fontSize: w*0.033,color: AppColors.threeText, fontWeight: .regular)
                        .strikethrough()
                    if let discount = details.discount_percentage, !discount.isEmpty {
                        MyMontserratText(
                            text: discount,
                            fontSize: w * 0.03,
                            color: AppColors.redColor,
                            fontWeight: .bold
                        )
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
//                       
//                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
            }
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
            .scaledToFit()
            .padding(w * 0.02)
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
         
                
                LazyHStack(spacing: w * 0.032) {
                    LazyVGrid(columns: dynamicColumns, alignment: .leading,
                              spacing: geometry.size.width * 0.02) {
                        ForEach(Array(values.enumerated()), id: \.element) { valueIndex, value in
                            AttributeValueView(
                                value: value,
                                valueIndex: valueIndex,
                                attributeKey: attributeKey,
                                geometry: geometry,
                                selectedValues: $selectedValues
                            )
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

struct AttributeValueView: View {
    let value: String
    let valueIndex: Int
    let attributeKey: String
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]] // Correct type

    private var isSelected: Bool {
        selectedValues.contains { dict in
            dict["name"] == attributeKey && dict["value"] == value
        }
    }

    var body: some View {
        MyMontserratText(
            text: value,
            fontSize: 10,
            color: isSelected ? .white : .black,
            fontWeight: .bold
        )
        .frame(width: geometry.size.width * 0.2, height: geometry.size.height * 0.04)
        .background(isSelected ? AppColors.primary : AppColors.primaryLight)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .onTapGesture {
            // Remove any existing selection for this attributeKey
            selectedValues.removeAll { $0["name"] == attributeKey }
            // Add the new selection
            selectedValues.append(["name": attributeKey, "value": value])
            print("Selected value for attribute \(attributeKey): \(value)")
        }
        .accessibilityLabel("Select \(value) for \(attributeKey), \(isSelected ? "selected" : "not selected"), at index \(valueIndex)")
    }
}



struct FeaturesSectionView: View {
    let features: [String]?
    @Binding var isExpanded: Bool

    var body: some View {
        VStack {
            HStack {
                Text("Features")
                    .font(TextStyle.Bold16.font)
                    .foregroundColor(TextStyle.Bold16.color)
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
                Text("Product Details")
                    .font(TextStyle.Bold16.font)
                    .foregroundColor(TextStyle.Bold16.color)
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
                    showProductDetails("Product Name", details.name ?? "", geometry)
                    showProductDetails("Material", details.material ?? "", geometry)
                    showProductDetails("Shape", details.shape ?? "", geometry)
                    showProductDetails("Usage", details.usage ?? "", geometry)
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
    ProductDetailView(productId: 535, attributesSeletedChoosen: nil)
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
                    .font(.custom("Montserrat-Regular", size: 16))
                    .foregroundColor(.black)
                    .lineLimit(expanded ? nil : lineLimit)
                    .background(
                        Text(text)
                            .font(.custom("Montserrat-Regular", size: 16))
                            .lineLimit(lineLimit)
                            .background(GeometryReader { proxy in
                                Color.clear.onAppear {
                                    let totalHeight = proxy.size.height
                                    let lineHeight = UIFont(name: "Montserrat-Regular", size: 16)?.lineHeight ?? 20
                                    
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
                        .font(.custom("Montserrat-SemiBold", size: 14))
                        .foregroundColor(AppColors.primary)
                }
            }
        }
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


struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

