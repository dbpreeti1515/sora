import SwiftUI

struct CategoryDetailView: View {
    var category: CartCategory?
    @StateObject private var viewModel = CategoriesDetailViewModel()
    @State private var selectedTab: SubCategoryModel?
    @Environment(\.dismiss) var dismiss

    let maxNavBarHeightFactor: CGFloat = 0.08
    let minNavBarHeightFactor: CGFloat = 0.065

    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0
    @Namespace private var teddyNamespace

    @EnvironmentObject var router: AppRouter

    var body: some View {
        GeometryReader { geo in
            let safeAreaTop = geo.safeAreaInsets.top
            let maxNavBarHeight = geo.size.height * maxNavBarHeightFactor
            let minNavBarHeight = geo.size.height * minNavBarHeightFactor
            let expandedExtraHeight = geo.size.width * 0.25 + geo.size.width * 0.025 * 2 + geo.size.height * 0.065

            let rawHeight = maxNavBarHeight - scrollOffset
            let clampedHeight = min(max(rawHeight, minNavBarHeight), maxNavBarHeight)
            let navBarHeight = clampedHeight + safeAreaTop

            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    HStack {
                        BackButton()

                        Spacer()

                        HStack(spacing: geo.size.width * 0.02) {
                            let iconSize = (navBarHeight - safeAreaTop) / maxNavBarHeight * (geo.size.width * 0.12)

                            if scrollOffset >= (maxNavBarHeight - minNavBarHeight) {
                                AsyncImage(url: URL(string: category?.icon ?? "")) { phase in
                                    switch phase {
                                    case .empty:
                                        //ShimmerView().frame(width: iconSize, height: iconSize)
                                        Image(ImageUtils.HomeViewImages.tedy)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: iconSize, height: iconSize)
                                            .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                    case .success(let image):
                                        image
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: iconSize, height: iconSize)
                                            .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                            .cornerRadius(10)
                                            .shadow(radius: 5)
                                    case .failure:
                                        Image(ImageUtils.HomeViewImages.tedy)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: iconSize, height: iconSize)
                                            .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                    @unknown default:
                                        EmptyView()
                                    }
                                }
                            }

                            MyMontserratText(text: category?.name ?? "Demo", fontSize: w * 0.052, fontWeight: .bold)
                        }

                        Spacer()

                        Button(action: {
                            router.navigate(to: .cartView(fromWare: "showBackButton", index: 0))
                        }) {
                            Image(ImageUtils.ProductViewImage.cart)
                                .resizable()
                                .scaledToFit()
                                .padding(geo.size.width * 0.03)
                                .frame(width: geo.size.width * 0.12, height: geo.size.width * 0.12)
                                .foregroundStyle(Color.white)
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, safeAreaTop)
                    .padding(.horizontal, w * 0.045)

                    Spacer(minLength: 0)

                    if scrollOffset < (maxNavBarHeight - minNavBarHeight) {
                        AsyncImage(url: URL(string: category?.icon ?? "")) { phase in
                            switch phase {
                            case .empty:
                                ShimmerView().frame(width: geo.size.width * 0.18, height: geo.size.width * 0.18)
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geo.size.width * 0.18, height: geo.size.width * 0.18)
                                    .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                    .transition(.opacity)
                                    .scaleEffect(1)
                            case .failure:
                                Image(ImageUtils.HomeViewImages.tedy)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: geo.size.width * 0.18, height: geo.size.width * 0.18)
                                    .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                    .transition(.opacity)
                                    .scaleEffect(1)
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .padding(.bottom)
                    }

                    subcategoryTabBar(geo: geo)
                        .onAppear {
                            Task { await getSubCategoryApi() }
                        }
                }
                .frame(height: navBarHeight + (scrollOffset < (maxNavBarHeight - minNavBarHeight) ? expandedExtraHeight : 70))
                .background(Color(hex: category?.color_code ?? "#FF5733"))

                productListView(geo: geo)
            }
            .edgesIgnoringSafeArea(.top)
            .navigationBarHidden(true)
            .navigationBarBackButtonHidden(true)
            .toolbar(.visible, for: .tabBar)
        }
       
    }

    @ViewBuilder
    func subcategoryTabBar(geo: GeometryProxy) -> some View {
        VStack {
            if viewModel.isLoading {
                HStack(spacing: 16) {
                    ForEach(0..<6, id: \.self) { _ in
                        ShimmerView().frame(width: geo.size.width * 0.08, height: geo.size.width * 0.08)
                    }
                }
            } else if !viewModel.errorMessage.isEmpty {
                ErrorMessageView(message: viewModel.errorMessage)
            } else if let data = viewModel.subCategoryResponse?.data, !data.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: geo.size.width * 0.03) {
                        ForEach(data, id: \.name) { category in
                            Button(action:  {
                                selectedTab = category
                                Task {
                                    await getSubCategoryAccodingProductList(subCategoryId: selectedTab?.id ?? 0)
                                }
                            }) {
                                MyMontserratText(
                                    text: category.name ?? "",
                                    fontSize: w * 0.028,
                                    color: selectedTab?.name == category.name ? .black : .white,
                                    fontWeight: .medium
                                )
                                .padding(.vertical, geo.size.height * 0.01)
                                .padding(.horizontal, geo.size.width * 0.03)
                                .background(selectedTab?.name == category.name ? .white : AppColors.lightYelloColour)
                                .cornerRadius(geo.size.height * 0.020)
                            }
                        }
                    }
                    .padding(.horizontal, geo.size.width * 0.01)
                    .padding(.bottom, geo.size.height * 0.02)
                }
                .padding(.leading, w * 0.045)
            }
        }
    }

    @ViewBuilder
    func productListView(geo: GeometryProxy) -> some View {
        VStack {
            if viewModel.isLoadingProduct {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                    ForEach(0..<6, id: \.self) { _ in
                        ProductCardShimmer()
                    }
                }.padding(.horizontal, 12)
            } else if !viewModel.errorMessage.isEmpty {
                ErrorMessageView(message: viewModel.errorMessage)
            } else if let productList = viewModel.productResponse?.data, productList.isEmpty {
                ErrorMessageView(message: viewModel.productResponse?.message ?? "")
            } else if let productList = viewModel.productResponse?.data, !productList.isEmpty {
                ScrollView {
                    VStack {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                            ForEach(productList) { productDetail in
                                Button(action: {
                                    router.navigate(to: .productDetailView(productId: productDetail.id))
                                }) {
                                    ProductCard1(
                                        product: productDetail,
                                        onHeartTap: {
                                            print("Product added to wishlist")
                                        },
                                        onCartTap: {
                                            Task {
                                                await addtoCardApiCall(product_id: productDetail.id ?? 0)
                                            }
                                        }
                                    )
                                    .padding(.bottom, w * 0.012)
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
    static var previews: some View {
        CategoryDetailView(category: nil)
    }
}
