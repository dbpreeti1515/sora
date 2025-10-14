import SwiftUI
struct CategoryDetailView: View {
//    var categoryName: String
//    var colorName:Color = .yellow
     var categoryDetail: Categorys?
    
    
    @State private var selectedTab = "All"
    @Environment(\.dismiss) var dismiss

    let categories = ["All", "Soft & Cuddly", "Action & Adventure", "Educational"]
    let maxNavBarHeightFactor: CGFloat = 0.08  // Relative to screen height
    let minNavBarHeightFactor: CGFloat = 0.065

    // let products: [Product]

    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0
    //let action: () -> Void
    @Namespace private var teddyNamespace
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var router: AppRouter
    @State private var accentColor: Color = .yellow
    @State private var imageName: String = "newToys"
 
    
    var body: some View {
       
        
        NavigationView {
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
                        HStack {
                            
                            
                            Button(action: {
                                SessionManager.shared.tabBarViewColor = nil
                               // presentationMode.wrappedValue.dismiss()
                                router.navigateBack()
                          //   action()
                                
                               // router.navigateBack()
                            }) {
                                Image("imgbackArrowCategory")
                                    .padding(w * 0.03)
                                    .background(Color.white.opacity(0.5))
                                    .foregroundStyle(accentColor )
                                    .frame(width: w * 0.11, height: w * 0.11)
                                    .clipShape(Circle())
                            }


                            Spacer()

                            HStack(spacing: geo.size.width * 0.02) {
                                let iconSize = (navBarHeight - safeAreaTop) / maxNavBarHeight * (geo.size.width * 0.12)
                                if scrollOffset >= (maxNavBarHeight - minNavBarHeight) {
                                    Image(imageName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: geo.size.width * 0.064, height: geo.size.width * 0.064)
                                        .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                        .transition(.scale) // Smooth scaling transition
                                }
                                MyMontserratText(text: categoryDetail?.name ?? "",fontSize: geo.size.width * 0.043,fontWeight: .bold)
                            }

                            Spacer()

                            Button(action: {
                                router.navigate(to: .cartView(fromWare: "showBackButton"))
                                // Cart action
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
                        .padding(.top, safeAreaTop)
                        .padding(.horizontal,w*0.045)
    //                    .frame(height: navBarHeight)

                        Spacer(minLength: 10)
                        if scrollOffset < (maxNavBarHeight - minNavBarHeight) {
                            Image(imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: geo.size.width *  0.16, height: geo.size.width * 0.16)
                                .matchedGeometryEffect(id: "teddy", in: teddyNamespace)
                                //.transition(.opacity)
                                .zIndex(4)
                                .scaleEffect(scrollOffset < (maxNavBarHeight - minNavBarHeight) ? 1 : 0.5)// Smooth scaling transition
                        }
                        
                        Spacer(minLength: 10)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: geo.size.width * 0.03) {
                                ForEach(categories, id: \.self) { category in
                                    Button(action: { selectedTab = category }) {
                                        
                                        MyMontserratText(text: category, fontSize: geo.size.width * 0.028,
                                                         color: selectedTab == category ? Color.white : Color.black, fontWeight: selectedTab == category ? .bold : .medium)
                                        
                                            .padding(.vertical, geo.size.height * 0.015)
                                            .padding(.horizontal, geo.size.width * 0.04)
                                            .background(selectedTab == category ? accentColor : AppColors.lightYelloColour)
                                            .cornerRadius(geo.size.height * 0.020)
                                        

                                    }
                                }
                            }
                            .padding(.horizontal, geo.size.width * 0.01)
                            .padding(.bottom, geo.size.height * 0.01)
                            .background(Color.clear)
                        }
    //                    .frame(height: geo.size.height * 0.065)
                        .zIndex(2)
                       // .padding(.leading,w*0.045)
                    }
                    .frame(height: navBarHeight + (scrollOffset < (maxNavBarHeight - minNavBarHeight) ? expandedExtraHeight : 70))
                    
                    .background(.clear)

                    ScrollView {
                        VStack() {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                                ForEach(categoryProductList, id: \.price) { product in
                                   
                                    Button {
                                        router.navigate(to: .productDetailView)
                                    } label: {
                                        ProductCard1(
                                            product: product,
                                                                onHeartTap: {
                                                                    print(" added csdfsdfto cart")

                                                                },
                                                                onCartTap: {
                                                                    print(" added to cart")
                                                                }
                                        )
                                    }
                                }
                            }
                           
                        }
                        .padding(.horizontal, w*0.045)
                        .padding(.top,w*0.03)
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
                .background(
                     // MARK: Example 3: Horizontal Gradient with Color Stops
                     LinearGradient(
                         gradient: Gradient(stops: [
                            .init(color: categoryDetail?.accentColor ?? .backgroundLight.opacity(0.8), location: 0.0),
                             .init(color: .white, location: 0.5),
                             .init(color: .white, location: 1.0)
                         ]),
                         startPoint: .top, // Starts green on the left
                         endPoint: .bottom   // Ends blue on the right
                     )
                 )
                .navigationBarHidden(true)
                .edgesIgnoringSafeArea(.top)
                
       
            }
            .onAppear {
                if categoryDetail?.bgColor == Color(hex: "#FADA7A") {
                    accentColor =  AppColors.primary
                    imageName = "newToys"
                } else {
                    accentColor =  categoryDetail?.bgColor ?? .backgroundLight
                    imageName = categoryDetail?.icon  ?? "newToys"
                }
                SessionManager.shared.tabBarViewColor = categoryDetail?.accentColor.toHex()
                
            }
        }
        
        .navigationBarBackButtonHidden(true)
 
    }
}

struct CategoryDetailView_Previews: PreviewProvider {
    static var previews: some View {
        CategoryDetailView(categoryDetail: categories[0])
    }
}
