import SwiftUI

struct CategoryDetailView: View {
    var category: CategoryModel?
    @StateObject private var viewModel = CategoriesDetailViewModel()
    
    @StateObject private var favoriteModel = ProductDetailViewModel()
    @StateObject private var bottomValueUpdate = BottomViewModel.shared
    @StateObject private var store = ProductStore.shared
    
    @State private var selectedTab: SubCategoryModel?
    @Environment(\.dismiss) var dismiss


    @State private var scrollOffset: CGFloat = 100
    @Namespace private var teddyNamespace

    @EnvironmentObject var router: AppRouter
    @State private var accentColor: Color = .yellow
    @State private var imageName: URL?
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false
    @State private var scrolling = false
    @State private var offsetY: CGFloat = -4
    
    @State private var selectedSortOption: String? = nil
    @State private var showSortModal: Bool = false
    
    @State private var showFilterbyModal: Bool = false
    @State private var offersEnabled: Bool?
    @State private var outOfStockHideEnabled: Bool?
    @State private var minPrice: Double = 0
    @State private var maxPrice: Double = 1200
    
    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            let maxHeight = geo.size.height * 0.25
            let minHeight = geo.size.height * 0.1
            let scrollRange = maxHeight - minHeight
            
            let baseHeight = max(minHeight, (maxHeight - scrollOffset) - 80)
            let currentHeight = max(0, baseHeight - scrollOffset)
            ZStack{
                VStack(spacing: 0) {
                    
                  
                    //
                    ScrollView(showsIndicators: false) {
                        GeometryReader { proxy in
                          Color.clear
                            .preference(key: ScrollOffsetKey.self, value: -proxy.frame(in: .named("scroll")).origin.y)
                            .onPreferenceChange(ScrollOffsetKey.self) { value in
                            //  withAnimation(.easeInOut(duration: 0.2)) {
                                scrollOffset = value
                            //  }
                            }
                        }
                        .frame(height: 0)
                        VStack {
                            
                        }.frame(height: geo.size.height * 0.380)
                        productListView(geo: geo)
                    }
                    //.background(Color.pink)
                   
                    .overlay(alignment: .top, content: {
                       
                        headerView(geo:geo,safeTop: safeTop, maxHeight: maxHeight, minHeight: minHeight, scrollRange: scrollRange)
                           // .background(currentHeight == 0.0 ? accentColor : .clear)
                            .background(
                                 // MARK: Example 3: Horizontal Gradient with Color Stops
                                 LinearGradient(
                                     gradient: Gradient(stops: [
                                        .init(color: accentColor, location: 0.0),
                                        .init(color: .white, location: 0.99),
                                        
                                     ]),
                                     startPoint: .top, // Starts green on the left
                                     endPoint: .bottom   // Ends blue on the right
                                 )
                             )
                    })
                   // .background(Color.red)
                   // .scrollDisabled(viewModel.productResponse?.count ?? 0 <= 4)
                    .coordinateSpace(name: "scroll")
                }
            
                
//                if newLoader {
//                    Color.white
//                        .ignoresSafeArea()
//                        .opacity(overlayOpacity) // Apply opacity to the entire overlay
//                        .overlay(
//                            VStack {
//                                LottieView1("loading_animation")
//                                    .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
//                                   
//                            }
//                        )
//                        .transition(.opacity) // This transition applies when 'newLoader' changes
//                        .zIndex(1)
//                }

            }
          
//            .background(
//                 // MARK: Example 3: Horizontal Gradient with Color Stops
//                scrollOffset != 0.0 ?
//                 AnyView(Color.white) : AnyView(LinearGradient(
//                    gradient: Gradient(stops: [
//                        .init(color: accentColor, location: 0.0),
//                        .init(color: .white, location: 0.0),
//                        .init(color: .white, location: 1.0),
//                        
//                    ]),
//                    startPoint: .top,
//                    endPoint: .bottom
//                ))  // Make both branches return AnyView
//             )
            .animation(.easeInOut(duration: 0.2), value: scrollOffset)
            .edgesIgnoringSafeArea(.top)
            .navigationBarHidden(true)
           .navigationBarBackButtonHidden(true)
           
        }
        .enableSwipeBack()
   
        .onAppear {
             accentColor =  Color(hex: category?.color_code_dark ?? "#FFFFFF")
            imageName = URL(string: category?.icon  ?? "https://sorastore-media.s3.me-south-1.amazonaws.com/category/icon/223.png")
            // SessionManager.shared.tabBarViewColor = category?.color_code_dark
            
            guard !hasLoaded else { return }
            self.hasLoaded = true
           // LoaderManager.shared.show()
//            overlayOpacity = 0.8
//            newLoader = true
            Task {
                await getSubCategoryApi()
               // LoaderManager.shared.hide()
            }
//        
//            
//            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
//                withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
//                    overlayOpacity = 0.0 // Start the fade-out animation
//                }
//
//                // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
//                // This duration should match or be slightly longer than the 'withAnimation' duration.
//                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
//                    newLoader = false // Remove the loader entirely
//                }
//            }

        }
     
      
     
        //.navigationBarHidden(true)
       // .edgesIgnoringSafeArea(.top)

       
    }
    
    // MARK: - Header View
    @ViewBuilder
    private func headerView(geo: GeometryProxy, safeTop: CGFloat, maxHeight: CGFloat, minHeight: CGFloat, scrollRange: CGFloat) -> some View {
        let baseHeight = max(minHeight, (maxHeight - scrollOffset) - 80)
        let currentHeight = max(0, baseHeight - scrollOffset)
        let progress = min(max(scrollOffset / scrollRange, 0), 1)
        let scale = 1.0 - (progress * 0.60) // scale from 1.0 to 0.6
        let yOffset = -progress * 35
        @State var overlayOpacity: CGFloat = scale
      
        
        VStack {
            
            HStack {
                Button(action: {
                    SessionManager.shared.tabBarViewColor = nil
                    router.navigateBack()
                }) {
                    Image("imgbackArrowCategory")
                        .padding(geo.size.width * 0.03)
                        .background(Color.white.opacity(0.5))
                        .foregroundStyle(accentColor)
                        .frame(width: geo.size.width * 0.11, height: geo.size.width * 0.11)
                        .clipShape(Circle())
                }
                
           
                
                Spacer()
                MyMontserratText(text: category?.name ?? "Demo",fontSize: geo.size.width * 0.042, color: .black, fontWeight: .bold)
                    .offset(x: progress * 10)
               
                
                Spacer()
              
                Button(action: {
                    router.navigate(to: .cartView(fromWare: "showBackButton", index: 1))
                }) {
                    CartCategoryMenu(iconColor:accentColor,bottomValueUpdate: bottomValueUpdate, offsetY: $offsetY)
                  
                }
            }
            .padding(.horizontal)
            .padding(.top, safeTop)
            VStack {
              //  if progress <= 0.9999 {
                
            
                    ImageView(urlString: imageName?.description ?? "https://sorastore-media.s3.me-south-1.amazonaws.com/category/icon/223.png")
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.2667 , height: geo.size.width * 0.2667)
                        .scaleEffect(scale)
                        .offset(x: progress * -105, y: yOffset )
                        .animation(.easeInOut(duration: 0.2), value: scrollOffset)
               // }
            }
            .frame(height: currentHeight)
            .animation(.easeInOut(duration: 0.2), value: scrollOffset)
                   
                       // .matchedGeometryEffect(id: "teddy", in: teddyNamespace)

            subcategoryTabBar(geo: geo)
            HStack {
                MyMontserratText(text:localizationManager.currentLanguage == "ar" ? "\(viewModel.meta?.totalProducts ?? 0) نتيجة" : "\(viewModel.meta?.totalProducts ?? 0) Results",fontSize: geo.size.width * 0.028, color: AppColors.threeText, fontWeight: .bold)
                Spacer()
                 
                HStack(spacing: 4) {
                    Image("imgSortBy")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundStyle(AppColors.threeText)
                        .frame(width: geo.size.width * 0.064, height: geo.size.width * 0.064)
                    
                    MyMontserratText(
                        text: "Sort by",
                        fontSize: geo.size.width * 0.028,
                        color: AppColors.threeText,
                        fontWeight: .bold
                    )
                }
                .onTapGesture {
                    showSortModal.toggle()
                }
              
                .sheet(isPresented: $showSortModal) {
                    SortOptionsView(selectedSortOption: $selectedSortOption, completionHandle: { value in
                        viewModel.selectedSortOption = value
                        Task {
                            await viewModel.getSubCategoryAccordingProductList(subCategory_id: (selectedTab?.id ?? 0).description) { status in
                                    if status {
                                        debugPrint("Product list fetch Success")
                                    } else {
                                        debugPrint("Product list fetch Failed")
                                    }
                            }
                        }
                    })
                        .presentationBackground(AppColors.presentViewColor.opacity(0.2))
                        .transition(.opacity.animation(.easeOut(duration: 0.2)))
                        
                    
                }

                HStack(spacing: 4) {
                    Image("imgFilterBy")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .foregroundStyle(AppColors.threeText)
                        .frame(width: geo.size.width * 0.045, height: geo.size.width * 0.045)
                    
                    MyMontserratText(
                        text: "Filterby",
                        fontSize: geo.size.width * 0.028,
                        color: AppColors.threeText,
                        fontWeight: .bold
                    )
                }
                .onTapGesture {
                    showFilterbyModal.toggle()
                }
                .sheet(isPresented: $showFilterbyModal) {
                    FilterOptionsView(offersEnabled: $offersEnabled, outOfStockHideEnabled: $outOfStockHideEnabled,minPrice: $minPrice,maxPrice: $maxPrice,completionHandle: { offersEnabled, outofStock, minPrice, maxPrice in
                        viewModel.offersEnabled = offersEnabled
                        viewModel.outOfStockHideEnabled = outofStock
                        viewModel.minPrice = minPrice
                        viewModel.maxPrice = maxPrice
                        
                        Task {
                            await viewModel.getSubCategoryAccordingProductList(subCategory_id: (selectedTab?.id ?? 0).description) { status in
                                    if status {
                                        debugPrint("Product list fetch Success")
                                    } else {
                                        debugPrint("Product list fetch Failed")
                                    }
                            }
                        }
                        
                    })
                        .presentationBackground(AppColors.presentViewColor.opacity(0.2))
                        .transition(.opacity.animation(.easeOut(duration: 0.2)))
                }
            }
            .padding(.horizontal, w * 0.055)
          
        }
        .onChange(of: scale, { oldValue, newValue in
            withAnimation {
               // currentHeight = -scrollOffset
                 //if progress <= 0.99 {
                overlayOpacity  = scale * 4
              //  }
                print("scrollRange \(newValue)")
            }
           
        })
        .frame(width: geo.size.width, alignment: .center)
        //.animation(.easeInOut(duration: 0.2), value: scrollOffset)
    }

    @ViewBuilder
    func subcategoryTabBar(geo: GeometryProxy) -> some View {
        VStack {
            if viewModel.isLoading {
                HStack(spacing: w * 0.03) {
                    ForEach(0..<6, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 100,height: 30)
                            .shimmer()
                    }
                }
            } else if !viewModel.errorMessage.isEmpty {
                Spacer()
                EmptyProductView(colors: accentColor)
                Spacer()
            } else if let data = viewModel.subCategoryResponse?.data, !data.isEmpty {
                ScrollViewReader { scrollView in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: geo.size.width * 0.03) {
                            ForEach(data, id: \.name) { category in
                                Button(action:  {
                                    if selectedTab?.id == category.id {
                                        
                                    } else {
                                        selectedTab = category
                                        Task {
                                            viewModel.page = 1
                                            viewModel.canLoadMorePages = true
                                            viewModel.isLoadingProduct = true
                                            await getSubCategoryAccodingProductList(subCategoryId: selectedTab?.id ?? 0)
                                        }
//                                        overlayOpacity = 0.7
//                                        newLoader = true
//                                        
//                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
//                                            withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
//                                                overlayOpacity = 0.0 // Start the fade-out animation
//                                            }
//
//                                            // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
//                                            // This duration should match or be slightly longer than the 'withAnimation' duration.
//                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
//                                                newLoader = false // Remove the loader entirely
//                                            }
//                                        }

                                    }
                                  
                                }) {
                                    
                                    MyMontserratText(text:  category.name ?? "", fontSize: geo.size.width * 0.028,
                                                     color: selectedTab?.name == category.name ? Color.white : Color.black, fontWeight: selectedTab?.name == category.name ? .bold : .medium)
                                    .padding(.vertical, geo.size.height * 0.015)
                                    .padding(.horizontal, geo.size.width * 0.04)
                                    .background(selectedTab?.name == category.name ? accentColor : AppColors.lightYelloColour)
                                    .cornerRadius(geo.size.height * 0.020)
                                }
                                .id(selectedTab?.name)
                            }
                        }
                       
                       // .padding(.horizontal, geo.size.width * 0.01)
                        .padding(.bottom, geo.size.height * 0.01)
                        .padding(.leading, w * 0.045)
                    }
                   
                    .zIndex(2)
                    .onAppear {
                        withAnimation {
                            scrollView.scrollTo(selectedTab?.name, anchor: .center)
                        }
                    }
                
                }
                
         
              
            }
        }
        .background(.clear)
    }
    
    @ViewBuilder
    func productListView(geo: GeometryProxy) -> some View {
        VStack {
            if let productList = viewModel.productResponse, productList.isEmpty {
                Spacer()
                EmptyProductView(colors: accentColor)
                Spacer()
            } else if let productList = viewModel.productResponse, !productList.isEmpty {
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                        ForEach(productList, id: \.id) { product in
                            productCardView(product: product, geo: geo)
                                .onAppear {
                                    if product.id == productList.last?.id,
                                       viewModel.canLoadMorePages,
                                       !viewModel.isLoadingProduct {
                                        Task {
                                            await getSubCategoryAccodingProductList(subCategoryId: selectedTab?.id ?? 0)
                                        }
                                    }
                                    if SessionManager.shared.isGuest {
                                        if let id = product.id?.description {
                                             let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: id) ?? 0
                                            if let index = viewModel.productResponse?.firstIndex(where: { $0.id == product.id }) {
                                                viewModel.productResponse?[index].quantity = currentQuantity
                                             }
                                        }
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, w * 0.045)
                    .padding(.top, w * 0.03)
                }
                .scrollDisabled(productList.count <= 4)
            }
        }
        .frame(alignment: .center)
    }

    @ViewBuilder
    func productCardView(product: ProductModel, geo: GeometryProxy) -> some View {
        Button(action: {
            router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
        }) {
            ProductGridCard(product: product, color: accentColor) {
                Task {
                    await favoriteModel.addToFavorite(product_id: product.id?.description ?? "0")
                    if favoriteModel.addCardResponse?.status ?? false,
                       let index = viewModel.productResponse?.firstIndex(where: { $0.id == product.id }) {
                        viewModel.productResponse?[index].isfavourite?.toggle()
                        store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: viewModel.productResponse?[index].quantity ?? 0, favourite: viewModel.productResponse?[index].isfavourite  ?? false)
                        
                    }
                }
            } onAddProductQuantity: {
                offsetY = -80
                
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                if SessionManager.shared.isLoggedIn {
                    let currentQuantity = product.quantity ?? 0
                    let updatedQuantity = currentQuantity + 1
                  
                    Task {
                        await favoriteModel.addToCartNew(
                            product_id: product.id?.description ?? "0",
                            quantity: "\(updatedQuantity)"
                        )
                        
                        if favoriteModel.addCardResponse?.status ?? false,
                           let index = viewModel.productResponse?.firstIndex(where: { $0.id == product.id }) {
                            viewModel.productResponse?[index].quantity = updatedQuantity
                            bottomValueUpdate.cartItemCount += 1
                            store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: viewModel.productResponse?[index].quantity ?? 0, favourite: viewModel.productResponse?[index].isfavourite  ?? false)
                        }
                    }
                } else if SessionManager.shared.isGuest {
                    guard let id = product.id?.description else {
                            print("Invalid product")
                            return
                        }

                        let productId = id
                        let price = product.price ?? "0"
                        let filteredPrice = price.filter { "0123456789.".contains($0) }
                        let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) ?? 0
                        let newQuantity = currentQuantity + 1

                           if let index = viewModel.productResponse?.firstIndex(where: { $0.id == product.id }) {
                               viewModel.productResponse?[index].quantity = newQuantity
                            }
                        // Update local quantity
                     

                        // Add/update Core Data
                        CoreDataManager.shared.addOrUpdateCartItem(
                            productId: productId,
                            quantity: newQuantity,
                            price: filteredPrice,
                            attribute: nil
                        )

                        // Update cart count
                        bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount + 1

                        if currentQuantity == 0 {
                            print("First time adding")
                        }
                }
             
                    offsetY = -4
                }
                
            } onRemovePrudctQuantity: {
              
                offsetY = -80
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.5)) {
                if SessionManager.shared.isLoggedIn {
                    let updatedQuantity = max((product.quantity ?? 0) - 1, 0)
                    Task {
                        await favoriteModel.addToCartNew(
                            product_id: product.id?.description ?? "0",
                            quantity: "\(updatedQuantity)"
                        )
                        
                        if favoriteModel.addCardResponse?.status ?? false,
                           let index = viewModel.productResponse?.firstIndex(where: { $0.id == product.id }) {
                            viewModel.productResponse?[index].quantity = updatedQuantity
                            
                            store.addOrUpdateProduct(productId:  product.id?.description ?? "0", count: viewModel.productResponse?[index].quantity ?? 0, favourite: viewModel.productResponse?[index].isfavourite  ?? false)
                            
                            if updatedQuantity != 0 {
                                bottomValueUpdate.cartItemCount -= 1
                            }
                        }
                    }
                } else if SessionManager.shared.isGuest {
                    guard let id = product.id?.description else {
                            print("Invalid product")
                            return
                        }

                        let productId = id
                        let price = product.price ?? "0"
                        let filteredPrice = price.filter { "0123456789.".contains($0) }
                        let currentQuantity = CoreDataManager.shared.getCartItemQuantity(productId: productId) ?? 0
                        let updatedLocal = max((currentQuantity) - 1, 0)
                            if updatedLocal == 0 {
                              let status =  CoreDataManager.shared.deleteCardProduct(productId: productId)
                                if let index = viewModel.productResponse?.firstIndex(where: { $0.id == product.id }) {
                                    viewModel.productResponse?[index].quantity = 0
                                    
                                 }
                                if status {
                                    bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount - 1
                                }
                            } else {
                                let newQuantity = currentQuantity - 1

                                // Update local quantity
                               
                                if let index = viewModel.productResponse?.firstIndex(where: { $0.id == product.id }) {
                                    viewModel.productResponse?[index].quantity = newQuantity
                                    
                                 }
                                // Add/update Core Data
                                CoreDataManager.shared.addOrUpdateCartItem(
                                    productId: productId,
                                    quantity: newQuantity,
                                    price: filteredPrice,
                                    attribute: nil
                                )

                                // Update cart count
                                bottomValueUpdate.cartItemCount = bottomValueUpdate.cartItemCount - 1

                                if currentQuantity == 0 {
                                    print("First time adding")
                                }
                            }
                      }
             
                   
                        offsetY = -4
                    }
                
            }
            .padding(.bottom, geo.size.width * 0.012)
        }
    }

    func getSubCategoryApi() async {
        await viewModel.getSubCategory(category_id: category?.id?.description ?? "1") { status in
            if status {
                debugPrint("Category details fetch Success")
                selectedTab = viewModel.subCategoryResponse?.data?.first
            } else {
                debugPrint("Category details fetch Failed")
            }
        }
        await getSubCategoryAccodingProductList(subCategoryId: selectedTab?.id ?? 0)
    }

    func getSubCategoryAccodingProductList(subCategoryId: Int) async {
        await viewModel.getSubCategoryAccordingProductList(subCategory_id: subCategoryId.description) { status in
            if status {
                debugPrint("Product list fetch Success")
            } else {
                debugPrint("Product list fetch Failed")
            }
        }
    }

    func addtoCardApiCall(product_id: Int) async {
        await viewModel.addToCard(product_id: product_id.description) { status in
            if status {
                debugPrint("Add to cart Success")
            } else {
                debugPrint("Add to cart Failed")
            }
        }
    }
}

// MARK: - Scroll Offset Key
struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct CategoryDetailView_Previews: PreviewProvider {
    static let json = [
          "id": 233,
              "icon": "https://sorastore-media.s3.me-south-1.amazonaws.com/category/icon/222-1753705160258.png",
              "name": "Energy and Fitness",
              "background_image": "",
              "color_code": "#fff3B0",
              "color_code_dark": "#CA26FF"
    ] as [String: Any]

    static var previews: some View {
        CategoryDetailView(category: CategoryModel(JSON: json))
    }
}
