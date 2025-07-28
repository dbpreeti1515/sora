import SwiftUI

struct CategoryDetailView: View {
    var category: CategoryModel?
    @StateObject private var viewModel = CategoriesDetailViewModel()
    @State private var selectedTab: SubCategoryModel?
    @Environment(\.dismiss) var dismiss


    @State private var scrollOffset: CGFloat = 0
    @Namespace private var teddyNamespace

    @EnvironmentObject var router: AppRouter
    @State private var accentColor: Color = .yellow
    @State private var imageName: String = "newToys"
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false
    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            let maxHeight = geo.size.height * 0.25
            let minHeight = geo.size.height * 0.1
            let scrollRange = maxHeight - minHeight

            ZStack{
                VStack(spacing: 0) {
                    headerView(geo:geo,safeTop: safeTop, maxHeight: maxHeight, minHeight: minHeight, scrollRange: scrollRange)
                        .zIndex(2)
                    productListView(geo: geo)
                }
                if newLoader {
                    Color.white
                        .ignoresSafeArea()
                        .opacity(overlayOpacity) // Apply opacity to the entire overlay
                        .overlay(
                            VStack {
                                LottieView1("loading_animation")
                                    .frame(width: 180, height: 180) .transition(.opacity) // This transition applies when 'newLoader' changes
                                   
                            }
                        )
                        .transition(.opacity) // This transition applies when 'newLoader' changes
                        .zIndex(1)
                }


            }
          
            .edgesIgnoringSafeArea(.top)
            .navigationBarHidden(true)
            .navigationBarBackButtonHidden(true)
     
        }
        .enableSwipeBack()
 
        .onAppear {
             accentColor =  Color(hex: category?.color_code_dark ?? "#FFFFFF")
             imageName = category?.icon  ?? "newToys"
            // SessionManager.shared.tabBarViewColor = category?.color_code_dark
            
            guard !hasLoaded else { return }
            self.hasLoaded = true
           // LoaderManager.shared.show()
            Task {
                await getSubCategoryApi()
               // LoaderManager.shared.hide()
            }
            overlayOpacity = 0.8
            newLoader = true
            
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
     
      
        .background(
             // MARK: Example 3: Horizontal Gradient with Color Stops
             LinearGradient(
                 gradient: Gradient(stops: [
                    .init(color: accentColor, location: 0.0),
                    .init(color: .white, location: 0.5),
                     .init(color: .white, location: 1.0)
                 ]),
                 startPoint: .top, // Starts green on the left
                 endPoint: .bottom   // Ends blue on the right
             )
         )
        //.navigationBarHidden(true)
       // .edgesIgnoringSafeArea(.top)

       
    }
    
    // MARK: - Header View
    @ViewBuilder
    private func headerView(geo: GeometryProxy, safeTop: CGFloat, maxHeight: CGFloat, minHeight: CGFloat, scrollRange: CGFloat) -> some View {
        let maxHeight: CGFloat = 100
               let minHeight: CGFloat = 0
        let currentHeight = max(minHeight, maxHeight - scrollOffset)
        let progress = min(max(scrollOffset / scrollRange, 0), 1)
        let scale = 1.0 - (progress * 0.4) // scale from 1.0 to 0.6
        let yOffset = -progress * 40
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
                
               
                
                if progress >= 1 {
                    ImageView(urlString: imageName)
                        .frame(width: 32, height: 32)
                        .transition(.opacity)
                       
                        .animation(.easeInOut(duration: 0.2), value: scrollOffset)
                        //.matchedGeometryEffect(id: "teddy", in: imageName)
                        
                } else {
                    Image("")
                        .frame(width: 32, height: 32)
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.2), value: scrollOffset)
                }
                
                Spacer()
                MyMontserratText(text: category?.name ?? "Demo", fontSize: geo.size.width * 0.052, fontWeight: .bold)
                
                Spacer()
                
                Button(action: {
                    router.navigate(to: .cartView(fromWare: "showBackButton", index: 1))
                }) {
                    Image(ImageUtils.ProductViewImage.cart)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(accentColor)
                        .padding(geo.size.width * 0.03)
                        .frame(width: geo.size.width * 0.12, height: geo.size.width * 0.12)
                        .background(Color.white.opacity(0.5))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal)
            .padding(.top, safeTop + 10)
            //.background(Color.red)
            if progress < 1 {
                VStack {
                    // Spacer(minLength: 10)
                    ImageView(urlString: imageName)
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .scaleEffect(scale)
                        .offset(x: progress * -100, y: yOffset)
                        .transition(.move(edge: .top))
                        .animation(.easeInOut(duration: 0.2), value: scrollOffset)
                       // .matchedGeometryEffect(id: "teddy", in: imageName)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom ,10 )
                .frame(height: currentHeight)
              
            }
           // Spacer(minLength: 5)
            subcategoryTabBar(geo: geo)
                .padding(.top ,10 )
            
        }
        .frame(width: geo.size.width, alignment: .center)
        .animation(.easeInOut(duration: 0.2), value: scrollOffset)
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
                ErrorMessageView(message: "sorryMessage")
                Spacer()
            } else if let data = viewModel.subCategoryResponse?.data, !data.isEmpty {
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
                                    overlayOpacity = 0.7
                                    newLoader = true
                                    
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
                              
                            }) {
                                
                                MyMontserratText(text:  category.name ?? "", fontSize: geo.size.width * 0.028,
                                                 color: selectedTab?.name == category.name ? Color.white : Color.black, fontWeight: selectedTab?.name == category.name ? .bold : .medium)
                                .padding(.vertical, geo.size.height * 0.015)
                                .padding(.horizontal, geo.size.width * 0.04)
                                .background(selectedTab?.name == category.name ? accentColor : AppColors.lightYelloColour)
                                .cornerRadius(geo.size.height * 0.020)
                            }
                        }
                    }
                   // .padding(.horizontal, geo.size.width * 0.01)
                    .padding(.bottom, geo.size.height * 0.01)
                    .padding(.leading, w * 0.045)
                }
                .zIndex(2)
              
            }
        }
        .background(.clear)
    }

    @ViewBuilder
    func productListView(geo: GeometryProxy) -> some View {
        VStack {
            if viewModel.isLoadingProduct {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                    ForEach(0..<6, id: \.self) { _ in
                        ProductCardShimmer()
                    }
                }.padding(.horizontal, 12)
            } else if let productList = viewModel.productResponse, productList.isEmpty {
                Spacer()
                ErrorMessageView(message: "sorryMessage")
                Spacer()
            } else if let productList = viewModel.productResponse, !productList.isEmpty {
                ScrollView(showsIndicators: false) {
                    GeometryReader { proxy in
                        Color.clear
                            .preference(key: ScrollOffsetKey.self, value: -proxy.frame(in: .named("scroll")).origin.y)
                            .onPreferenceChange(ScrollOffsetKey.self) { value in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    scrollOffset = value
                                }
                            }
                    }
                    .frame(height: 0)
                    
                    VStack {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                            ForEach(productList) { productDetail in
                                Button(action: {
                                    router.navigate(to: .productDetailView(productId: productDetail.id, attributesSeletedChoosen: nil))
                                }) {
                                    ProductCard1(
                                        product: productDetail,
                                        onHeartTap: {
                                            print("Product added to wishlist")
                                        },
                                        onCartTap: {
                                            Task {
                                             //   await addtoCardApiCall(product_id: productDetail.id ?? 0)
                                            }
                                        }
                                    )
                                    .padding(.bottom, w * 0.012)
                                }
                                .onAppear {
                                    // Check if this is the last product, and if we can and should load more
                                    if productDetail.id == productList.last?.id && viewModel.canLoadMorePages && !viewModel.isLoadingProduct {
                                        Task {
                                            await getSubCategoryAccodingProductList(subCategoryId: selectedTab?.id ?? 0)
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
                .coordinateSpace(name: "scroll")
                .onPreferenceChange(ScrollOffsetKey.self) { value in
                       withAnimation(.easeInOut(duration: 0.2)) {
                           scrollOffset = max(0, -value)
                       }
                }
            }
        }
       .frame(alignment: .center)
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
        "id": 197,
        "icon": "https://sorastore-media.s3.me-south-1.amazonaws.com/category/icon/197.png",
        "name": "Toys",
        "background_image": "",
        "color_code": "#FFFAF1",
        "color_code_dark": "#FADA7A"
    ] as [String: Any]

    static var previews: some View {
        CategoryDetailView(category: CategoryModel(JSON: json))
    }
}
