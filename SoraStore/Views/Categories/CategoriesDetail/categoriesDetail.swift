import SwiftUI
struct CategoryDetailView: View {
    var category: CartCategory?
    @StateObject private var viewModel = CategoriesDetailViewModel()
    
    @State private var selectedTab: SubCategoryModel?
    @Environment(\.dismiss) var dismiss

    //let categories = ["All", "Soft & Cuddly", "Action & Adventure", "Educational"]
    let maxNavBarHeightFactor: CGFloat = 0.08  // Relative to screen height
    let minNavBarHeightFactor: CGFloat = 0.065

    // let products: [Product]

    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0

    @Namespace private var teddyNamespace

    @EnvironmentObject var router: AppRouter
    
    var body: some View {
        GeometryReader { geo in
            let safeAreaTop = geo.safeAreaInsets.top
            let maxNavBarHeight = geo.size.height * maxNavBarHeightFactor
            let minNavBarHeight = geo.size.height * minNavBarHeightFactor

            // Declare expandedExtraHeight here inside GeometryReader scope
            let expandedExtraHeight = geo.size.width * 0.25 + geo.size.width * 0.025 * 2 + geo.size.height * 0.065

            let rawHeight = maxNavBarHeight - scrollOffset
            let clampedHeight = min(max(rawHeight, minNavBarHeight), maxNavBarHeight)
            let navBarHeight = clampedHeight + safeAreaTop

            VStack {
                VStack {
                    HStack() {
                        
                        BackButton()

                        Spacer()

                        HStack(spacing: geo.size.width * 0.02) {
                            let iconSize = (navBarHeight - safeAreaTop) / maxNavBarHeight * (geo.size.width * 0.12)
                            if scrollOffset >= (maxNavBarHeight - minNavBarHeight) {
                                
                                AsyncImage(url: URL(string: category?.icon ?? "")) { phase in
                                                   switch phase {
                                                   case .empty:
                                                       // Placeholder while loading
                                                       ShimmerView().frame(width: iconSize, height: iconSize)
                                                      
                                                   case .success(let image):
                                                       // Image loaded successfully
                                                       image
                                                           .resizable()
                                                           .scaledToFill()
                                                           .frame(maxWidth: iconSize, maxHeight: iconSize) // Larger frame for detail
                                                           .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                                           .transition(.scale) // Smooth scaling transition
                                                           .cornerRadius(10)
                                                           .shadow(radius: 5)
                                                   case .failure:
                                                       // Error placeholder if image fails to load
                                                
                                                       Image(ImageUtils.HomeViewImages.tedy)
                                                                        .resizable()
                                                                        .scaledToFit()
                                                                        .frame(width: iconSize, height: iconSize)
                                                                            .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                                      //                                    .transition(.scale) // Smooth scaling transition
                                                   @unknown default:
                                                       EmptyView()
                                                   }
                                               }

                            }

                            MyMontserratText(text: category?.name ?? "Demo" ,fontSize: w*0.052,fontWeight: .bold)
                        }

                        Spacer()

                        Button(action: {
                            router.navigate(to: .cartView(fromWare: "showBackButton", index: 0))
                            // Cart action
                        }) {
                            Image(ImageUtils.ProductViewImage.cart)
                                .resizable()
                                .scaledToFit()
                                .padding(geo.size.width * 0.03)
                                .frame(width: geo.size.width * 0.12, height: geo.size.width * 0.12)
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                        
                    }
                    .padding(.top, safeAreaTop).padding(.horizontal,w*0.045)
//                    .frame(height: navBarHeight)

                    Spacer()
                    if scrollOffset < (maxNavBarHeight - minNavBarHeight) {
                        
                        AsyncImage(url: URL(string: category?.icon ?? "")) { phase in
                                           switch phase {
                                           case .empty:
                                               // Placeholder while loading
                                            
                                               ShimmerView().frame(width:  geo.size.width * 0.18, height:  geo.size.width * 0.18)
                                           case .success(let image):
                                               // Image loaded successfully
                                               image
                                                   .resizable()
                                                   .scaledToFit()
                                                   .frame(width: geo.size.width * 0.18, height: geo.size.width * 0.18)
                                                   .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                                   .transition(.opacity)
                                                   .zIndex(4)
                                                   .scaleEffect(scrollOffset < (maxNavBarHeight - minNavBarHeight) ? 1 : 0.5)// Smooth scaling
                                           case .failure:
                                               // Error placeholder if image fails to load
                                               Image(ImageUtils.HomeViewImages.tedy)
                                                   .resizable()
                                                   .scaledToFit()
                                                   .frame(width: geo.size.width * 0.18, height: geo.size.width * 0.18)
                                                   .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                                   .transition(.opacity)
                                                   .zIndex(4)
                                                   .scaleEffect(scrollOffset < (maxNavBarHeight - minNavBarHeight) ? 1 : 0.5)// Smooth scaling transition
                                           @unknown default:
                                               EmptyView()
                                           }
                                       }
                                }
                    
                    Spacer()
                    
                    // SubCategory List
                    VStack {
                        if viewModel.isLoading {
                           HStack(spacing: 16) {
                               ForEach(0..<6, id: \.self) { _ in
                                   //ShimmerView(cornerRadius: 15, height: geo.size.height * 0.08 , width: geo.size.width * 0.16 )
                                   ShimmerView().frame(width:  geo.size.width *  0.08, height:  geo.size.width * 0.08)
                                      
                               }
                           }
                       } else if !viewModel.errorMessage.isEmpty {
                           ErrorMessageView(message: viewModel.errorMessage)
                       } else if let category = viewModel.subCategoryResponse, let data = category.data, !data.isEmpty {
                           ScrollView(.horizontal, showsIndicators: false) {
                               HStack(spacing: geo.size.width * 0.03) {
                                   ForEach(data, id: \.name) { category in
                                       Button(action:  {
                                           selectedTab = category
                                           Task {
                                               await getSubCategoryAccodingProductList(subCategoryId: selectedTab?.id ?? 0)
                                           }
                                          
                                       }
                                       ) {
                                           
                                           MyMontserratText(text: category.name,fontSize: w*0.028,color: selectedTab?.name == category.name ? Color.black : Color.white,fontWeight: .medium)
                                               .padding(.vertical, geo.size.height * 0.01)
                                               .padding(.horizontal, geo.size.width * 0.03)
                                               .background(selectedTab?.name == category.name ? Color.white : AppColors.lightYelloColour)
                                               .cornerRadius(geo.size.height * 0.020)
                                       }
                                   }
                               }
                               
                               .padding(.horizontal, geo.size.width * 0.01)
                               .padding(.bottom, geo.size.height * 0.02)
                               .background(Color.clear)
                           }
                           .zIndex(2).padding(.leading,w*0.045)
                       }
                    }
                    .onAppear {
                        Task {
                            await getSubCategoryApi()
                        }
                    }
                    
                
                }
                .frame(height: navBarHeight + (scrollOffset < (maxNavBarHeight - minNavBarHeight) ? expandedExtraHeight : 70))
                
                .background(Color(hex: category?.colorCode ?? "#FF5733"))
                
                VStack  {
                    if viewModel.isLoadingProduct {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                            ForEach(0..<6, id: \.self) { _ in
                                ProductCardShimmer()
                            }
                        }.padding(.horizontal, 12)
                    } else if !viewModel.errorMessage.isEmpty {
                        ErrorMessageView(message: viewModel.errorMessage)
                    } else if let product = viewModel.productResponse, let productList = product.data, productList.isEmpty  {
                     
                        ErrorMessageView(message: viewModel.productResponse?.message ?? "")
                    }  else if let product = viewModel.productResponse, let productList = product.data, !productList.isEmpty  {
                        ScrollView {
                            VStack() {
                              
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                                    // FIXED: Changed 'id: \.name' to 'id: \.id'
                                    ForEach(productList) { productDetail in

                                        Button(action: {
                                            // Navigate to product detail view
                                            router.navigate(to: .productDetailView(productId: productDetail.id))
                                        }) {
                                            ProductCard1(
                                                product: productDetail,
                                                onHeartTap: {
                                                    // Action when heart icon is tapped (e.g., add to wishlist)
                                                    print("Product added to wishlist") // Cleaned up print message
                                                },
                                                onCartTap: {
                                                    // Action when cart icon is tapped
                                                    debugPrint("Adding product with ID: \(productDetail.id ?? 0) to cart")
                                                    // Uncomment the Task block when you are ready to make the API call
                                                     Task {
                                                         await addtoCardApiCall(product_id: productDetail.id ?? 0)
                                                     }
                                                }
                                            )
                                            .padding(.bottom, w * 0.012) // Apply padding to the bottom of the card
                                        }
                                    }
                                }
                               
                            } .padding(.horizontal, w*0.045).padding(.top,w*0.03)
                             .background(
                                GeometryReader { proxy -> Color in
                                    let offset = -proxy.frame(in: .named("scroll")).origin.y
                                    DispatchQueue.main.async {
                                        if abs(offset - lastScrollOffset) > 5 {
                                            withAnimation(.easeInOut(duration: 0.25)) {
                                                scrollOffset = offset
                                            }
                                            lastScrollOffset = offset
                                        }
                                    }
                                    return Color.clear
                                }
                            )
                        }
                        .coordinateSpace(name: "scroll")
                    }
                }

            }
            .toast(
               message: viewModel.addCardResponse?.message ?? "Add card successfully!",
               image: Image(systemName: "checkmark.circle.fill"),
               backgroundColor: .green,
               isShowing: $viewModel.showSuccessToast
            )
            .edgesIgnoringSafeArea(.top)
            .navigationBarHidden(true)
            .navigationBarBackButtonHidden(true)
        }
    }
    
    // get sub category List
    func getSubCategoryApi() async {
        //category?.id ?? 0
        await viewModel.getSubCategory(category_id: category?.id.description ?? 1.description) { status in
            if status {
                debugPrint("Category details fetch Success:")
                selectedTab = viewModel.subCategoryResponse?.data?.first
              
            } else {
                debugPrint("Category details fetch Failer:")
            }
        }
        await getSubCategoryAccodingProductList(subCategoryId: selectedTab?.id ?? 0)
    }
    
    // get product list
    func getSubCategoryAccodingProductList(subCategoryId:Int) async {
        await viewModel.getSubCategoryAccordingProductList(subCategory_id: subCategoryId.description) { status in
            if status {
                debugPrint("Product list fetch Success:")
            } else {
                debugPrint("Product list fetch Failer:")
            }
        }
    }
    
    // Add to Card api Call
    func addtoCardApiCall(product_id:Int) async {
        await viewModel.addToCard(product_id: product_id.description) { status in
            if status {
                debugPrint("add to card added Success:")
            } else {
                debugPrint("add to card Failer:")
            }
        }
    }
    
}

struct CategoryDetailView_Previews: PreviewProvider {
    
    static var previews: some View {
        CategoryDetailView(category: nil)
    }
}



//struct CategoryDetailView: View {
//    var categoryName: String
//    @State private var selectedTab = "All"
//    @Environment(\.dismiss) var dismiss
//
//    let categories = ["All", "Soft & Cuddly", "Action & Adventure", "Educational"]
//    let maxNavBarHeightFactor: CGFloat = 0.13  // Relative to screen height
//    let minNavBarHeightFactor: CGFloat = 0.065
//
//    // let products: [Product]
//
//    @State private var scrollOffset: CGFloat = 0
//    @State private var lastScrollOffset: CGFloat = 0
//
//    @Namespace private var teddyNamespace
//
//    var body: some View {
//        GeometryReader { geo in
//            let safeAreaTop = geo.safeAreaInsets.top
//            let maxNavBarHeight = geo.size.height * maxNavBarHeightFactor
//            let minNavBarHeight = geo.size.height * minNavBarHeightFactor
//
//            // Declare expandedExtraHeight here inside GeometryReader scope
//            let expandedExtraHeight = geo.size.width * 0.25 + geo.size.width * 0.025 * 2 + geo.size.height * 0.065
//
//            let rawHeight = maxNavBarHeight - scrollOffset
//            let clampedHeight = min(max(rawHeight, minNavBarHeight), maxNavBarHeight)
//            let navBarHeight = clampedHeight + safeAreaTop
//
//            VStack() {
//                VStack() {
//                    HStack(spacing: geo.size.width * 0.04) {
//                        Button(action: { dismiss() }) {
//                            Image(systemName: "arrow.left")
//                                .resizable()
//                                .scaledToFit()
//                                .frame(width: geo.size.width * 0.06, height: geo.size.width * 0.06)
//                                .foregroundColor(.black)
//                                .padding(geo.size.width * 0.02)
//                                .background(Color.white.opacity(0.4))
//                                .clipShape(Circle())
//                        }
//                        .padding(.leading, geo.size.width * 0.03)
//
//                        Spacer()
//
//                        HStack(spacing: geo.size.width * 0.02) {
//                            let iconSize = (navBarHeight - safeAreaTop) / maxNavBarHeight * (geo.size.width * 0.1)
//                            if scrollOffset >= (maxNavBarHeight - minNavBarHeight) {
//                                Image(ImageUtils.HomeViewImages.tedy)
//                                    .resizable()
//                                    .scaledToFit()
//                                    .frame(width: iconSize, height: iconSize)
//                                    .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
//                            }
//
//                            Text(categoryName)
//                                .font(.system(size: geo.size.width * 0.05, weight: .bold))
//                                .foregroundColor(.black)
//                                .scaleEffect((navBarHeight - safeAreaTop) / maxNavBarHeight * 1.7)
//                        }
//
//                        Spacer()
//
//                        Button(action: {
//                            // Cart action
//                        }) {
//                            Image(ImageUtils.ProductViewImage.cart)
//                                .resizable()
//                                .scaledToFit()
//                                .padding(geo.size.width * 0.03)
//                                .frame(width: geo.size.width * 0.1, height: geo.size.width * 0.1)
//                                .background(AppColors.primaryLight)
//                                .clipShape(Circle())
//                        }
//                        .padding(.trailing, geo.size.width * 0.03)
//                    }
//                    .padding(.top, safeAreaTop)
//                    .frame(height: navBarHeight)
//
//                    if scrollOffset < (maxNavBarHeight - minNavBarHeight) {
//                        Image(ImageUtils.HomeViewImages.tedy)
//                            .resizable()
//                            .scaledToFit()
//                            .frame(width: geo.size.width * 0.25, height: geo.size.width * 0.25)
//                            .padding(geo.size.width * 0.025)
//                            .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
//                            .transition(.opacity)
//                            .zIndex(4)
//                    }
//
//                    ScrollView(.horizontal, showsIndicators: false) {
//                        HStack(spacing: geo.size.width * 0.03) {
//                            ForEach(categories, id: \.self) { category in
//                                Button(action: { selectedTab = category }) {
//                                    Text(category)
//                                        .fontWeight(.medium)
//                                        .padding(.vertical, geo.size.height * 0.01)
//                                        .padding(.horizontal, geo.size.width * 0.04)
//                                        .background(selectedTab == category ? Color.white : AppColors.lightYelloColour)
//                                        .cornerRadius(geo.size.height * 0.015)
//                                        .foregroundColor(.black)
//                                }
//                            }
//                        }
//                        .padding(.horizontal, geo.size.width * 0.04)
//                        .padding(.vertical, geo.size.height * 0.015)
//                        .background(Color.clear)
//                    }
//                    .frame(height: geo.size.height * 0.065)
//                    .zIndex(2)
//                }
//                .frame(height: navBarHeight + (scrollOffset < (maxNavBarHeight - minNavBarHeight) ? expandedExtraHeight : 70))
//                .background(
//                    ZStack {
//                        // Solid golden background (visible when scrolled down)
//                        AppColors.categoryGold
//                            .opacity(scrollOffset >= (maxNavBarHeight - minNavBarHeight) ? 1 : 0)
//                        
//                        // Gradient background (visible when near top)
//                        LinearGradient(
//                            gradient: Gradient(colors: [
//                                AppColors.categoryGold,
//                                AppColors.categoryGold.opacity(0.8),
//                                AppColors.categoryGold.opacity(0.6),
//                                AppColors.categoryGold.opacity(0.4),
//                                AppColors.categoryGold.opacity(0.3),
//                                AppColors.categoryGold.opacity(0.1),
//                                AppColors.categoryGold.opacity(0.07)
//                            ]),
//                            startPoint: .top,
//                            endPoint: .bottom
//                        )
//                        .opacity(scrollOffset < (maxNavBarHeight - minNavBarHeight) ? 1 : 0)
//                    }
//                    .animation(.easeInOut(duration: 0.25), value: scrollOffset)
//                    .edgesIgnoringSafeArea(.top)
//                )
//
//
//                ScrollView {
//                    VStack(spacing: 0) {
//                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: geo.size.width * 0.04) {
//                            ForEach(products, id: \.name) { product in
//                                CategoryDetailItem(product: product, addToCartAction: {
//                                    print("\(product.name) added to cart")
//                                })
//                            }
//                        }
//                        .padding(geo.size.width * 0.04)
//                    }
//                    .background(
//                        GeometryReader { proxy -> Color in
//                            let offset = -proxy.frame(in: .named("scroll")).origin.y
//                            DispatchQueue.main.async {
//                                if abs(offset - lastScrollOffset) > 5 {
//                                    withAnimation(.easeInOut(duration: 0.25)) {
//                                        scrollOffset = offset
//                                    }
//                                    lastScrollOffset = offset
//                                }
//                            }
//                            return Color.clear
//                        }
//                    )
//                }
//                .coordinateSpace(name: "scroll")
//            }
//            .edgesIgnoringSafeArea(.top)
//            .navigationBarHidden(true)
//            .navigationBarBackButtonHidden(true)
//        }
//    }
//}







//struct CategoryDetailView: View {
//    var categoryName: String
//    @State private var selectedTab = "All"
//    @Environment(\.dismiss) var dismiss
//
//    let categories = ["All", "Soft & Cuddly", "Action & Adventure", "Educational"]
//    let maxNavBarHeight: CGFloat = 100
//    let minNavBarHeight: CGFloat = 50
//
//    // Your existing products array — keep as is, no change here
////    let products: [Product]
//
//    // Needed to track scroll offset and throttle updates
//    @State private var scrollOffset: CGFloat = 0
//    @State private var lastScrollOffset: CGFloat = 0
//
//    @Namespace private var teddyNamespace
//
//    var body: some View {
//        GeometryReader { geo in
//            
//            
//            VStack{
//                let safeAreaTop = geo.safeAreaInsets.top
//                let rawHeight = maxNavBarHeight - scrollOffset
//                let navBarHeight = max(minNavBarHeight, rawHeight) + safeAreaTop
//                ZStack(alignment: .top) {
//                   
//                    AppColors.categoryGold
//                        .edgesIgnoringSafeArea(.top)
//                        .frame(height: navBarHeight)
//                        .opacity(scrollOffset >= (maxNavBarHeight - minNavBarHeight) ? 1 : 0)
//                        .animation(.easeInOut, value: scrollOffset)
//
//                    LinearGradient(
//                        gradient: Gradient(colors: [
//                            AppColors.categoryGold,
//                            AppColors.categoryGold.opacity(0.8),
//                            AppColors.categoryGold.opacity(0.6),
//                            AppColors.categoryGold.opacity(0.4),
//                            AppColors.categoryGold.opacity(0.3),
//                            AppColors.categoryGold.opacity(0.1),
//                            AppColors.categoryGold.opacity(0.07)
//                        ]),
//                        startPoint: .top,
//                        endPoint: .bottom
//                    )
//                    .edgesIgnoringSafeArea(.top)
//                    .frame(height: navBarHeight)
//                    .opacity(scrollOffset < (maxNavBarHeight - minNavBarHeight) ? 1 : 0)
//                    .animation(.easeInOut, value: scrollOffset)
//       
//            
//                        VStack{
//                            HStack {
//                                Button(action: {
//                                    dismiss()
//                                }) {
//                                    Image(systemName: "arrow.left")
//                                        .foregroundColor(.black)
//                                        .padding()
//                                        .background(Color.white.opacity(0.4))
//                                        .clipShape(Circle())
//                                }
//                                .padding(.leading)
//
//                                Spacer()
//
//                                HStack(spacing: 8) {
//                                    let iconSize = (navBarHeight - safeAreaTop) / maxNavBarHeight * 40
//                                    if scrollOffset >= (maxNavBarHeight - minNavBarHeight) {
//                                        Image(ImageUtils.HomeViewImages.tedy)
//                                            .resizable()
//                                            .scaledToFit()
//                                            .frame(width: iconSize, height: iconSize)
//                                            .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
//                                            .animation(.easeInOut, value: scrollOffset)
//                                    }
//
//                                    Text(categoryName)
//                                        .font(.headline)
//                                        .fontWeight(.bold)
//                                        .foregroundColor(.black)
//                                        .scaleEffect((navBarHeight - safeAreaTop) / maxNavBarHeight * 1.7)
//                                        .animation(.easeInOut, value: navBarHeight)
//                                }
//
//                                Spacer()
//
//                                Button(action: {
//                                    // Cart action
//                                }) {
//                                    Image(ImageUtils.ProductViewImage.cart)
//                                        .resizable()
//                                        .scaledToFit()
//                                        .padding(12)
//                                        .frame(width: 40, height: 40)
//                                        .background(AppColors.primaryLight)
//                                        .clipShape(Circle())
//                                }
//                                .padding(.trailing)
//                            }
//                            .frame(height: navBarHeight)
//
//                            // Big Teddy Image below app bar and above category filter bar
//                            if scrollOffset < (maxNavBarHeight - minNavBarHeight) {
//                                Image(ImageUtils.HomeViewImages.tedy)
//                                    .resizable()
//                                    .scaledToFit()
//                                    .frame(width: 100, height: 100)
//                                    .padding()
//                                    .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
//                                    .transition(.opacity)
//                                    .animation(.easeInOut, value: scrollOffset).background(Color.clear)
//                            }
//
//                            // Category filter bar below teddy image
//                            ScrollView(.horizontal, showsIndicators: false) {
//                                HStack(spacing: 10) {
//                                    ForEach(categories, id: \.self) { category in
//                                        Button(action: {
//                                            selectedTab = category
//                                        }) {
//                                            Text(category)
//                                                .fontWeight(.medium)
//                                                .padding(.vertical, 8)
//                                                .padding(.horizontal, 16)
//                                                .background(selectedTab == category ? Color.white : AppColors.lightYelloColour)
//                                                .cornerRadius(25)
//                                                .foregroundColor(.black)
//                                        }
//                                    }
//                                }
//                                .padding(.horizontal)
//                                .background(Color.clear)
//                            }.background(Color.purple)
//                            .zIndex(2)
//                        }  .edgesIgnoringSafeArea(.top)
//                            .navigationBarHidden(true)
//                            .navigationBarBackButtonHidden(true)
//
//         
//                
//                }.background(Color.green)
//                
//                
//                ScrollView {
//                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
//                        ForEach(products, id: \.name) { product in
//                            CategoryDetailItem(product: product, addToCartAction: {
//                                print("\(product.name) added to cart")
//                            })
//                        }
//                    }
//            
//                    .background(
//                        GeometryReader { proxy -> Color in
//                            let offset = -proxy.frame(in: .named("scroll")).origin.y
//                            DispatchQueue.main.async {
//                                if abs(offset - lastScrollOffset) > 2 {
//                                    scrollOffset = offset
//                                    lastScrollOffset = offset
//                                }
//                            }
//                            return Color.clear
//                        }
//                    )
//                }.background(Color.red)
//                .coordinateSpace(name: "scroll")
//            }
//        
//        }
//    }
//}

//struct CategoryDetailView: View {
//    var categoryName: String
//    @State private var selectedTab = "All"
//    @Environment(\.dismiss) var dismiss
//
//    let categories = ["All", "Soft & Cuddly", "Action & Adventure", "Educational"]
//    let w = UIScreen.main.bounds.width
//    let h = UIScreen.main.bounds.height
//    var body: some View {
//        ScrollView {
//                VStack {
//                    HStack {
//                        BackButton(dismiss: _dismiss)
//                        Spacer()
//                        MyMontserratText(text: categoryName,fontSize:w*0.05, fontWeight: .bold)
//
//
//                        Spacer()
//                    
//                        Button(action: {
//                            // Action for cart button
//                        }) {
//                            Image(ImageUtils.ProductViewImage.cart)
//                                .resizable()
//                                .scaledToFit()                                .padding(12)
//
//                                .frame(width: w * 0.1, height: h * 0.05)
//                                .background(AppColors.primaryLight)
//                                .clipShape(Circle()).padding()
//                            //                        .padding(.top, 20)
//                        }
//                    }
//                  
//                    Image(ImageUtils.HomeViewImages.tedy)
//                        .resizable()
//                        .frame(width: w*0.11,height: h*0.065)
//                        .foregroundColor(.black)
//                    
//                    ScrollView(.horizontal, showsIndicators: false) {
//                        HStack {
//                            ForEach(categories, id: \.self) { category in
//                                Button(action: {
//                                    selectedTab = category
//                                }) {
//                                    
//                                    
//                                    MyMontserratText(text: category, fontSize: w*0.025,fontWeight: .medium)  .padding(.vertical, h*0.01)
//                                        .padding(.horizontal, w*0.035) .background(selectedTab == category ? Color.white : AppColors.lightYelloColour)
//                                        .cornerRadius(25)
//                                      
////                                    Text(category)
////                                        .font(TextStyle.Small10.font)
////                                        .padding(.vertical, 10)
////                                        .padding(.horizontal, 20)
////                                        .background(selectedTab == category ? Color.white : AppColors.lightYelloColour)
////                                        .cornerRadius(25)
////                                        .foregroundColor(.black)
//                                }
//                            }
//                        }
//                        .padding(20)
////                        .padding(.horizontal)
//                    }
//                    
//                    
//                }
//                .navigationBarBackButtonHidden(true)
//                   .navigationBarHidden(true)
//          .background(
//                    LinearGradient(
//                        gradient: Gradient(colors: [
//                            AppColors.categoryGold,
//                            
//                            AppColors.categoryGold.opacity(0.8),
//                            AppColors.categoryGold.opacity(0.6),
//                            AppColors.categoryGold.opacity(0.4),   //
//                               AppColors.categoryGold.opacity(0.3),
//                          AppColors.categoryGold.opacity(0.1),   //
//                          AppColors.categoryGold.opacity(0.07),   //
//
//                        ]),
//                        startPoint: .top,
//                        endPoint: .bottom
//                    )
//                )
////                .background(AppColors.categoryGold) // Background color to match the image
//                Spacer()
//                
//            
//   
//                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
//                    ForEach(products, id: \.name) { product in
//                        CategoryDetailItem(product: product, addToCartAction: {
//                            // Handle add to cart action
//                            print("\(product.name) added to cart")
//                        })
//                    }
//                }
//                .padding()
//            
//        
//        }   .navigationBarBackButtonHidden(true)
//            .navigationBarHidden(true)
////
//    }
//
////
//    } 


//                .background(
//                    ZStack {
//                        // Solid golden background (visible when scrolled down)
//                        AppColors.categoryGold
//                            .opacity(scrollOffset >= (maxNavBarHeight - minNavBarHeight) ? 1 : 0)
//
//                        // Gradient background (visible when near top)
//                        LinearGradient(
//                            gradient: Gradient(colors: [
//                                AppColors.categoryGold,
//                                AppColors.categoryGold.opacity(0.8),
//                                AppColors.categoryGold.opacity(0.6),
//                                AppColors.categoryGold.opacity(0.4),
//                                AppColors.categoryGold.opacity(0.3),
//                                AppColors.categoryGold.opacity(0.1),
//                                AppColors.categoryGold.opacity(0.04)
//                            ]),
//                            startPoint: .top,
//
//                            endPoint: .bottom
//                        )
//                        .opacity(scrollOffset < (maxNavBarHeight - minNavBarHeight) ? 1 : 0)
//                    }
//                    .animation(.easeInOut(duration: 0.25), value: scrollOffset)
//                    .edgesIgnoringSafeArea(.top)
//                )


                
