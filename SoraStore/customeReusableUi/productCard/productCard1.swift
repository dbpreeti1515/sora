
//
//  productCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 04/06/25.
//
import SwiftUI
struct RoundedCorner: Shape {
    var radius: CGFloat = 12
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

struct ProductCard1: View {
    let product: ProductModel?
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    let onHeartTap: (() -> Void)?
    let onAddProductQuantity: (() -> Void)?
    let onRemovePrudctQuantity: (() -> Void)?
    @State private var animate: Bool = false
    @State private var showShareSheet = false
  
    var body: some View {
        VStack {
            // Product Image Section
            ZStack() {
                
                ImageView(urlString: product?.image ?? "") // If product is nil, use placeholder image
                    .scaledToFill()
                    .frame(width: w * 0.512, height: w * 0.48)
                    .cornerRadius(5)
                    .frame(alignment: .topLeading)
                    //.background(Color.red)
                
                VStack {
                    
                    HStack {
                        Button {
                            if SessionManager.shared.isGuest {
                                SnackBarManager.shared.show(
                                    title: "Log in",
                                    message: "msgLoginfeature",
                                    type: .warning
                                )
                            } else {
                                onHeartTap?()
                            }
                           
                        } label: {
                            Image(product?.isfavourite == true ? "imglike" : "heartt")
                                .resizable()
                               // .renderingMode(.template) // Use template mode if you want to tint
                               // .foregroundColor(AppColors.primary) // Works now with template
                                .scaledToFit()
                                .frame(width: w * 0.048, height: w * 0.048)
                                .padding(w * 0.0214)
                                .background(AppColors.textFieldBgColor)
                                .clipShape(Circle())
                        }
                   
                        
                        Spacer()
                        
                        Button {
                            showShareSheet.toggle()
                        } label: {
                            Image("sharee") // Conditional image
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.048, height: w * 0.048)
                                .padding(w * 0.0214)
                                .background(AppColors.textFieldBgColor)
                                .clipShape(Circle())
                        }
                        
                    }
                    .padding(.leading, w * 0.032)
                    .padding(.trailing, w * 0.032)
                    .padding(.top,  w * 0.032)
                    .sheet(isPresented: $showShareSheet) {
                        let title =  product?.name ?? ""
                        let shareURL = URL(string: AppEnvironment.baseURL + "/product/\(product?.id ?? 0)")!
                        let imageURL = URL(string: product?.image ?? "")!
                            ShareSheet(activityItems: [title, shareURL, imageURL])
                    }
                    
                    
                    Spacer()

//                    HStack {
//                        Spacer()
//                      //  AnimatedAddToCartView(product: product, onAddProduct: onAddProductQuantity, onRemoveProduct: onRemovePrudctQuantity)
//                    }
                }
             
            }
            .frame(width: w * 0.512,height: w * 0.48) // Controlled height
            .background(AppColors.cartBgColor)
            .clipShape(RoundedCorner(radius: 16, corners: [.topLeft, .topRight]))
            
            
            
            // Product Text Section
            VStack(alignment: .leading, spacing: 2) {
              
                    MyMontserratText(
                        text: product?.name?.capitalized ?? "",
                        fontSize: w * 0.0374,
                        fontWeight: .bold,
                        maxLines: 2
                    )
                    .padding(.top, 4)
                    .fixedSize(horizontal: false, vertical: true)
              
            
                
                 
                HStack(spacing: 2) {
                    
                    if let discounted_price = product?.discounted_price, !discounted_price.isEmpty {
                        MyMontserratText(
                            text: discounted_price,
                            fontSize:  w * 0.0375,
                            color: AppColors.primary,
                            fontWeight: .bold
                        )
                        MyMontserratText(
                            text: product?.price ?? "",
                            fontSize: w * 0.032,
                            color: AppColors.discountColor.opacity(0.7),
                            fontWeight: .medium,
                            decoration: .strikethrough
                        )
                    } else {
                        MyMontserratText(
                            text:  product?.price ?? "",
                            fontSize:  w * 0.0375,
                            color: AppColors.primary,
                            fontWeight: .bold
                        )
                    }
                    
                    
                    if let discount = product?.discount_percentage, !discount.isEmpty {
                        MyMontserratText(
                            text: discount,
                            fontSize: w * 0.032,
                            color: AppColors.redColor,
                            fontWeight: .bold
                        )
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
            .padding(.top, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
        }
        
        .frame(width: w * 0.512, height: w * 0.71) // Fixed card size
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.03), radius: w * 0.0267, x: 0, y: 1)
        .cornerRadius(w * 0.0427)
     //   .border(AppColors.primaryLight, width: <#T##CGFloat#>)
        .overlay {
            RoundedRectangle(cornerRadius: w * 0.0427)
                .stroke(AppColors.primaryLight, lineWidth: 1)
        }
    }
    
    private func triggerAnimation() {
        withAnimation {
            animate = true
        }
       
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation {
                animate = false
            }
        }
    }
}

struct QuantityButton: View {
    @State private var quantity: Int = 0
    @State private var animate: Bool = false

    var body: some View {
        HStack(spacing: 20) {
            Button(action: {
                if quantity > 0 {
                    quantity -= 1
                    triggerAnimation()
                }
            }) {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.red)
            }

            Text("\(quantity)")
                .font(.system(size: 36, weight: .bold))
                .scaleEffect(animate ? 1.3 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.4), value: animate)

            Button(action: {
                quantity += 1
                triggerAnimation()
            }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.green)
            }
        }
    }

    private func triggerAnimation() {
        animate = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            animate = false
        }
    }
}


struct ProductGridCard: View {
    let product: ProductModel?
    var color: Color = AppColors.primary
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    let onHeartTap: (() -> Void)?
    let onAddProductQuantity: (() -> Void)?
    let onRemovePrudctQuantity: (() -> Void)?
    @State private var showShareSheet = false
    var body: some View {
        VStack {
            // Product Image Section
            ZStack() {
                
                ImageView(urlString: product?.image ?? "") // If product is nil, use placeholder image
                     .scaledToFill()
                    .frame(width: w * 0.427, height: w * 0.39)
                    .cornerRadius(5)
                    .frame(alignment: .topLeading)
                
                VStack {
                    
                    HStack {
                        Button {
                            if SessionManager.shared.isGuest {
                                SnackBarManager.shared.show(
                                    title: "Log in",
                                    message: "msgLoginfeature",
                                    type: .warning
                                )
                            } else {
                                onHeartTap?()
                            }
                        } label: {
                            Image(product?.isfavourite == true ? "imglike" : "heartt")
                                .resizable()
                               // .renderingMode(.template) // Use template mode if you want to tint
                              //  .foregroundColor(AppColors.primary) // Works now with template
                                .scaledToFit()
                                .frame(width: w * 0.048, height: w * 0.048)
                                .padding(w * 0.0214)
                                .background(AppColors.textFieldBgColor)
                                .clipShape(Circle())
                        }
                       
                        
                        Spacer()
                        Button {
                            showShareSheet.toggle()
                        } label: {
                            Image("sharee") // Conditional image
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.048, height: w * 0.048)
                                .padding(w * 0.0214)
                                .background(AppColors.textFieldBgColor)
                                .clipShape(Circle())
                        }
                        
                    }
                    .padding(.leading, w * 0.032)
                    .padding(.trailing, w * 0.032)
                    .padding(.top,  w * 0.032)
                    .sheet(isPresented: $showShareSheet) {
                        let title =  product?.name ?? ""
                        let shareURL = URL(string: AppEnvironment.baseURL + "/product/\(product?.id ?? 0)")!
                        let imageURL = URL(string: product?.image ?? "")!
                        ShareSheet(activityItems: [title, shareURL, imageURL])
                    }
                    
                    Spacer()
//                    VStack {
//                        Spacer()
//                        AnimatedAddToCartView(product: product,color: color, onAddProduct: onAddProductQuantity, onRemoveProduct: onRemovePrudctQuantity)
//                    }
                    
                }
             
            }
            .frame(width: w * 0.427,height: w * 0.39) // Controlled height
            .background(AppColors.cartBgColor)
            .clipShape(RoundedCorner(radius: 16, corners: [.topLeft, .topRight]))
            
            
            
            // Product Text Section
            VStack(alignment: .leading, spacing: 2) {
            
                    MyMontserratText(
                        text: product?.name?.capitalized ?? "",
                        fontSize: w * 0.0374,
                        fontWeight: .bold,
                        maxLines: 2
                    )
                    .padding(.top, 4)
                    .fixedSize(horizontal: false, vertical: true)
                 
                
                
                VStack(alignment: .leading) {
                    HStack(spacing: 2) {
                        
                        VStack {
                            if let discounted_price = product?.discounted_price, !discounted_price.isEmpty {
                                MyMontserratText(
                                    text: discounted_price,
                                    fontSize:  w * 0.0375,
                                    color: AppColors.primary,
                                    fontWeight: .bold
                                )
                                MyMontserratText(
                                    text: product?.price ?? "",
                                    fontSize: w * 0.032,
                                    color: AppColors.discountColor.opacity(0.7),
                                    fontWeight: .medium,
                                    decoration: .strikethrough
                                )
                            } else {
                                MyMontserratText(
                                    text:  product?.price ?? "",
                                    fontSize:  w * 0.0375,
                                    color: AppColors.primary,
                                    fontWeight: .bold
                                )
                            }
                        }
                        
                        if let discount = product?.discount_percentage, !discount.isEmpty {
                            MyMontserratText(
                                text: discount,
                                fontSize: w * 0.032,
                                color: AppColors.redColor,
                                fontWeight: .bold
                            )
                        }
                    }
                }
          
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
            .padding(.top, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
        }
        .frame(width: w * 0.427, height: w * 0.63) // Fixed card size
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.03), radius: w * 0.0427, x: 0, y: 1)
        .cornerRadius(w * 0.0427)
        .overlay {
            RoundedRectangle(cornerRadius: w * 0.0427)
                .stroke(AppColors.primaryLight, lineWidth: 1)
        }
    }
}

struct ProductCardGridPreview: PreviewProvider {
    
    static let json = [
        "id": 821,
                         "name": "toys pro",
                         "price": "KD 25.000",
                         "discounted_price": "",
                         "discount_percentage": "",
                         "image": "https://sorastore-media.s3.me-south-1.amazonaws.com/product/product_images/821_1754913143711-1754913143711.jpeg",
                         "background_image": "",
                         "isfavourite": false,
                         "cartCount": 0,
                         "stock_quantity": 2
        
    ] as [String: Any]
    
    static var previews: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
            ProductGridCard(product: ProductModel.init(JSON: json)) {
                
            } onAddProductQuantity: {
                
            } onRemovePrudctQuantity: {
                
            }

            ProductGridCard(product: ProductModel.init(JSON: json)) {
                
            } onAddProductQuantity: {
                
            } onRemovePrudctQuantity: {
                
            }
         
        }
        .padding(.horizontal, w * 0.04)
       
  
    }
}


//#Preview {
//    CategoryDetailView(category: nil)
//}
struct ProductCard1Preview: PreviewProvider {
    
    static let json = [
        "id": 821,
                         "name": "toys pro",
                         "price": "KD 25.000",
                         "discounted_price": "",
                         "discount_percentage": "",
                         "image": "https://sorastore-media.s3.me-south-1.amazonaws.com/product/product_images/821_1754913143711-1754913143711.jpeg",
                         "background_image": "",
                         "isfavourite": false,
                         "cartCount": 0,
                         "stock_quantity": 2
    ] as [String: Any]
    
    static var previews: some View {
        
        ProductCard1(product: ProductModel.init(JSON: json), onHeartTap: {
            
        }, onAddProductQuantity: {
            
        }, onRemovePrudctQuantity: {
            
        })
        
    }
}

struct AnimatedAddToCartView: View {
    var product: ProductModel?
    var color: Color = AppColors.primary
    @Namespace private var animationNamespace
    @State private var isExpanded = false
    @State private var tapped = false
    let onAddProduct: (() -> Void)?
    let onRemoveProduct: (() -> Void)?
    @EnvironmentObject var router: AppRouter
    var body: some View {
        Spacer()
        
        HStack {
            Spacer()
            
            ZStack {
                if isExpanded {
                    HStack(spacing: w * 0.0214) {
                        Image("imgRemoveProduct")
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.048, height: w * 0.048)
                            .foregroundStyle(Color.white)
                            .opacity(isExpanded ? 1 : 0)
                            .scaleEffect(isExpanded ? 1 : 0.8)
                            .animation(.easeOut(duration: 0.25).delay(0.05), value: isExpanded)
                            .onTapGesture {
                                onRemoveProduct?()
                                if let product = product, product.quantity ?? 0 > 0 {
                                    if product.quantity == 0 {
                                        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                                            isExpanded = false
                                        }
                                    }
                                }
                            }
                        
                        MyMontserratText(text: "\(product?.quantity ?? 0)", color: .white)
                            .frame(height: w * 0.048)
                            .opacity(isExpanded ? 1 : 0)
                            .scaleEffect(isExpanded ? 1 : 0.8)
                            .animation(.easeOut(duration: 0.25).delay(0.1), value: isExpanded)
                        
                        Image("addProduct")
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.048, height: w * 0.048)
                            .opacity(isExpanded ? 1 : 0)
                            .scaleEffect(isExpanded ? 1 : 0.8)
                            .animation(.easeOut(duration: 0.25).delay(0.15), value: isExpanded)
                            .onTapGesture {
                                let quantity = product?.quantity ?? 0
                                let stock_quantity = product?.stock_quantity ?? 0
                                
                                if stock_quantity <= quantity {
                                    SnackBarManager.shared.show(
                                        title: "QuantityReached",
                                        message: "outofStockMessage", // Changed message to indicate stock limit
                                        type: .warning // Assuming a .error type exists for visual indication of a problem
                                    )
                                } else {
                                    onAddProduct?()
                                }
                                
                            }
                    }
                    .padding(w * 0.0214)
                    .frame(maxWidth: isExpanded ? w * 0.25 : w * 0.12, maxHeight: w * 0.1)
                    .background(
                        RoundedRectangle(cornerRadius: w * 0.0214)
                            .fill(color)
                            .shadow(color: .black.opacity(0.2), radius: tapped ? 4 : 2, x: 0, y: 2)
                            .animation(.easeInOut(duration: 0.2), value: tapped)
                    )
                    .scaleEffect(tapped ? 0.97 : 1.0)
                    .matchedGeometryEffect(id: "cartButton", in: animationNamespace)
                    .onTapGesture {
                        buttonBounce()
                    }
                } else {
                    if product?.quantity != 0 {
                        MyMontserratText(text: "\(product?.quantity ?? 0)", color: .white)
                            .frame(width: w * 0.058, height: w * 0.048)
                            .padding(w * 0.0214)
                            .frame(height:w * 0.1)
                            .background(
                                RoundedRectangle(cornerRadius: w * 0.0214)
                                    .fill(color)
                                    .shadow(color: .black.opacity(0.15), radius: 2, x: 0, y: 2)
                            )
                            .scaleEffect(tapped ? 0.95 : 1.0)
                            .matchedGeometryEffect(id: "cartButton", in: animationNamespace)
                            .onTapGesture {
                                buttonBounce()
                              //  product?.quantity += 1
                            }
                    } else {
                        Image("addProduct")
                            .resizable()
                            .scaledToFit()
                            .frame(width: w * 0.048, height: w * 0.048)
                            .padding(w * 0.0214)
                            .frame(height: w * 0.1)
                            .background(
                                RoundedRectangle(cornerRadius: w * 0.0214)
                                    .fill(color)
                                    .shadow(color: .black.opacity(0.15), radius: 2, x: 0, y: 2)
                            )
                            .scaleEffect(tapped ? 0.95 : 1.0)
                            .matchedGeometryEffect(id: "cartButton", in: animationNamespace)
                            .onTapGesture {
                                router.navigate(to: .productDetailView(productId:product?.id, attributesSeletedChoosen: nil))
//                                let quantity = product?.quantity ?? 0
//                                let stock_quantity = product?.stock_quantity ?? 0
//                                
//                                if stock_quantity <= quantity {
//                                    SnackBarManager.shared.show(
//                                        title: "QuantityReached",
//                                        message:"outofStockMessage", // Changed message to indicate stock limit
//                                        type: .warning // Assuming a .error type exists for visual indication of a problem
//                                    )
//                                } else {
//                                    buttonBounce()
//                                    onAddProduct?()
//                                }
                        }
                    }
             
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.7), value: isExpanded)
        }
        .padding(.bottom, w * 0.0214)
        .padding(.trailing, w * 0.032)
    }
    
    // MARK: - Animation Triggers
    
    private func buttonBounce() {
        tapped = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            tapped = false
            triggerAnimation()
        }
    }

    private func triggerAnimation() {
        withAnimation {
            isExpanded = true
        }
       
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0, execute: {
            withAnimation {
                isExpanded = false
            }
        })
       
    }
}
