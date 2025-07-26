import SwiftUI

struct CategoryDetailView: View {
    var category: CategoryModel?
    @StateObject private var viewModel = CategoriesDetailViewModel()
    @State private var selectedTab: SubCategoryModel?
    @Environment(\.dismiss) var dismiss

    let maxNavBarHeightFactor: CGFloat = 0.08
    let minNavBarHeightFactor: CGFloat = 0.065

    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0
    @Namespace private var teddyNamespace

    @EnvironmentObject var router: AppRouter
    @State private var accentColor: Color = .yellow
    @State private var imageName: String = "newToys"
    @State private var hasLoaded = false

    var body: some View {
        GeometryReader { geo in
            let safeAreaTop = geo.safeAreaInsets.top
            let maxNavBarHeight = geo.size.height * maxNavBarHeightFactor
            let minNavBarHeight = geo.size.height * minNavBarHeightFactor
            let expandedExtraHeight = geo.size.width * 0.25 + geo.size.width * 0.025 * 2 + geo.size.height * 0.065
            let delta = maxNavBarHeight - minNavBarHeight
            let rawHeight = maxNavBarHeight - scrollOffset
            let clampedHeight = min(max(rawHeight, minNavBarHeight), maxNavBarHeight)
            let navHeight = max(minNavBarHeight, min(maxNavBarHeight, maxNavBarHeight - scrollOffset)) + safeAreaTop
            let navBarHeight = clampedHeight + safeAreaTop

            VStack(spacing: 0) {
                VStack(alignment:.center, spacing: 0) {
                    headerBar(geo: geo, navHeight: navHeight, safeTop: safeAreaTop, delta: delta)

                    Spacer(minLength: 5)
                  
                    if scrollOffset < (maxNavBarHeight - minNavBarHeight) {
                       
                        ImageView(urlString:  imageName)
                            .scaledToFit()
                            .frame(width: geo.size.width * 0.18 , height: geo.size.width * 0.18)
                            .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                            .zIndex(4)
                            //.background(Color.red)
                            //.padding(.bottom)
                        //Spacer(minLength: 5)
                    }
                   
                    subcategoryTabBar(geo: geo)
                        .padding(.top ,10 )
                   
                }
                .frame(width: geo.size.width, height: navBarHeight + (scrollOffset < (maxNavBarHeight - minNavBarHeight) ? expandedExtraHeight : 70))
                .background(Color.clear)

                productListView(geo: geo)
            }
         
            .edgesIgnoringSafeArea(.top)
            .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
     
        }
        .gesture(
           DragGesture(minimumDistance: 20)
               .onEnded { value in
                   if value.startLocation.x < 30, value.translation.width > 100 {
                       withAnimation(.interactiveSpring(response: 0.4, dampingFraction: 0.8)) {
                           router.navigateBack()
                       }
                   }
               }
        )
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
    
    // MARK: - Header
      func headerBar(geo: GeometryProxy, navHeight: CGFloat, safeTop: CGFloat, delta: CGFloat) -> some View {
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
              
              HStack(spacing: geo.size.width * 0.02) {
                 // let iconSize = (navHeight - safeTop) / (geo.size.height * 0.08) * (geo.size.width * 0.12)
                  
                  if scrollOffset >= delta {
                      ImageView(urlString: imageName)
                          .frame(width: geo.size.width * 0.064, height: geo.size.width * 0.064)
                          .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                  }
                  
                  MyMontserratText(text: category?.name ?? "Demo", fontSize: geo.size.width * 0.052, fontWeight: .bold)
              }
              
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
          .padding(.top, safeTop)
          .padding(.horizontal, geo.size.width * 0.045)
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
                    .background(
                        GeometryReader { proxy -> Color in
                            let offset = -proxy.frame(in: .named("scroll")).origin.y
                            DispatchQueue.main.async {
                                if abs(offset - lastScrollOffset) > 5 {
                                    withAnimation(.spring()) {
                                        scrollOffset = offset
                                    }
                                    lastScrollOffset = offset
                                }
                            }
                            return Color.clear
                        }
                    )
                }
                .scrollDisabled(productList.count <= 4)
                .coordinateSpace(name: "scroll")
            }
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
