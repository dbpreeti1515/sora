
import SwiftUI
struct CartView: View {
    @State private var couponCode: String = ""
    
    @StateObject private var viewModel = CartVViewModel()
    
    var fromWare: String

    @Environment(\.presentationMode) var presentationMode


    @State private var navigateToNext = false

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @Binding var selectedTab: Int
    @EnvironmentObject var router:AppRouter
    @State var isAddProductStatus: Bool = false
    @State var errorMessage: String = ""
    
    fileprivate func CardEmptyView() -> EmptyCartView {
        return EmptyCartView {
            if fromWare == "showBackButton" {
                router.navigateBack()
                router.navigateBack()
                
                selectedTab = 0
               // router.setRoot(.mainApp)
            } else {
                selectedTab = 0
            }
            
        }
    }
    
    var body: some View {
        VStack () {
            HStack {
                if fromWare == "showBackButton" {
                    BackButton()
                    Spacer()

                }
                
                MyMontserratText(text: "Cart", fontSize: w * 0.1, color: .black, fontWeight: .bold) // responsive font

                Spacer()

                Button(action: {
                    // Action for the button
                }) {
                    Image(systemName: "bell")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.07, height: h * 0.04)
                        .foregroundColor(.black)
                        .padding(13)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                }
            }
            .padding(.top, 10)
            Spacer()
            if viewModel.isLoading {
                ForEach(0..<4, id: \.self) { index in
                    CartItemView { _, _ in }
                }
            } else if !viewModel.errorMessage.isEmpty {
                CardEmptyView()
                Spacer()
            } else if let cardResponse = viewModel.cartResponseModel?.data, let cardList = cardResponse.products, cardList.isEmpty {
                CardEmptyView()
                Spacer()
            } else if let cardResponse = viewModel.cartResponseModel?.data, let cardList = cardResponse.products, !cardList.isEmpty {
                ScrollView {
                    VStack {
                             // Cart Items List
                        VStack {
                            ForEach(cardList, id: \.id) { product in
                                CartItemView(
                                    product: product,
                                    onQuantityChange: { productId, newQuantity in
                                        if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
                                            viewModel.cartResponseModel?.data?.products?[index].quantity = String(newQuantity)
                                            print("Product \(productId): New quantity \(newQuantity)")
                                            let quantity = viewModel.cartResponseModel?.data?.products?[index].quantity
                                           
                                            print("Product \(productId): New quantity \(newQuantity)")
                                            Task {
                                                await updateQuantity(quantity: quantity?.description ?? "0", productId: productId.description,index: index)
                                            }
                                        }
                                    }
                                 
                                )
                                .swipeActions {
                                          Button(role: .destructive) {
                                              if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == product.id }) {
                                                  viewModel.cartResponseModel?.data?.products?.remove(at: index)
                                              }
                                          } label: {
                                              Label("Delete", systemImage: "trash")
                                          }
                                }
                            }
                            .onDelete(perform: { indexSet in
                                viewModel.cartResponseModel?.data?.products?.remove(atOffsets: indexSet)
                            })
                            .listRowSeparator(.hidden)
                        }
                             
                        VStack (alignment:.leading) {
                          
                                MyMontserratText(text: "Coupon Code", fontSize: w * 0.06, color: TextStyle.Medium24.color, fontWeight: .bold , textAlign: .leading)
                                    .kerning(TextStyle.Medium24.letterSpacing)
                                    .foregroundColor(TextStyle.Medium24.color)
                                    .listRowSeparator(.hidden)
                                    
                                
                            HStack {
                                // Coupon Code Text Field
                                TextField("Code (Optional)", text: $couponCode)
                                    .padding(15)
                                    .cornerRadius(10)
                                    .font(.system(size: 16, weight: .regular))
                                    .foregroundColor(.black)
                                    .frame(height: 60)

                                // Apply Button
                                Button(action: {
                                    // Apply coupon code action here
                                    print("Applying coupon code: \(couponCode)")
                                }) {
                                    MyMontserratText(text: "Apply", fontSize: w * 0.04, color: .white, fontWeight: .bold, heights: 60, widths: w * 0.25)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 1)
                                        .background(AppColors.primary)
                                        .cornerRadius(25)
                                }
                            }
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(25)
                            
                            if let cardInfo = viewModel.cartResponseModel?.data?.calculations, !cardInfo.totalItems.isEmpty {
                                VStack(spacing: 15) {
                                    HStack {
                                        CartPriceView(text: "Price (\(cardInfo.totalItems) Items)")
                                        Spacer()
                                        CartPriceView(text: cardInfo.totalAmount)
                                    }

                                    HStack {
                                        CartPriceView(text: "Discount (10%)")
                                        Spacer()
                                        CartPriceView(text: cardInfo.discount)
                                    }

                                    HStack {
                                        CartPriceView(text: "Delivery Charges")
                                        Spacer()
                                        CartPriceView(text: cardInfo.deliveryCharges)
                                    }

    //                                HStack {
    //                                    CardPriceView(text: "Other Charges")
    //                                    Spacer()
    //                                    CardPriceView(text: cardInfo.deliveryCharges)
    //                                }

                                    Divider()

                                    HStack {
                                        MyMontserratText(text: "Total Amount", color: .black, fontWeight: .bold)
                                        Spacer()
                                        MyMontserratText(text: cardInfo.subTotal, color: .black, fontWeight: .bold)
                                    }
                                    Divider()

                                    HStack {
                                        MyMontserratText(text: cardInfo.discountMessage ?? "", fontSize: w * 0.04, color: AppColors.successColour, fontWeight: .medium, isItalic: true)
                                            .lineSpacing(TextStyle.Medium14.lineHeight)
                                            .kerning(TextStyle.Medium14.letterSpacing)
                                        Spacer()
                                    }
                                }
                                .listRowSeparator(.hidden)
                            }

                         

                            CustomButton(title: "Continue", height: w * 0.16) {
                                // Add navigation action if needed
                            }
                            .listRowSeparator(.hidden)
                        }
                    }
                    Spacer()
                    
                }
                .scrollIndicators(.hidden)
              
                
            }
            
          
           
         }.padding(.horizontal, h * 0.02)
            .onAppear {
                Task {
                    await viewModel.getCartList()
                }
            }
            .navigationBarBackButtonHidden()
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.white
                    .frame(height: 0)
                    .background(Color.white)
                    .padding(.horizontal, h * 0.02)
            }
            .toast(
               message: errorMessage,
               image: nil,
               backgroundColor: .black,
               isShowing: $isAddProductStatus
            )
            
 
    }
    
    func updateQuantity(quantity: String, productId: String, index:Int) async {
         isAddProductStatus = false
        errorMessage = ""
        let cardID = viewModel.cartResponseModel?.data?.cartId ?? 0
        
        await self.viewModel.updateQuantity(cardId: cardID.description ,quantity: quantity, productId: productId) { response, error in
             isAddProductStatus = true
            if response?.status ?? false {
                errorMessage = response?.message ?? ""
            } else {
                errorMessage = error ?? ""
            }
        }
    }

    // Delete product action
    private func deleteProduct(at index: Int) {
        withAnimation {
            //products.remove(at: index) // Remove the specific product using its index
        }
    }
}

struct CartItemView: View {
    var product: CartProductModel? // Product is now optional
    let onQuantityChange: ((_ productId: Int, _ newQuantity: Int) -> Void)?
   // let onDelete: ((_ productId: Int, _ newQuantity: Int) -> Void)?
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        // Safely unwrap product at the top level
        // This dramatically simplifies subsequent expressions
        if let product = product {
            HStack(alignment: .center, spacing: 15) {
                // MARK: - Product Image Section
                ZStack {
                    AsyncImage(url: URL(string: product.images)) { phase in
                        switch phase {
                        case .empty:
                            // Apply shimmer effect when the image is loading
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.3)) // Placeholder background for shimmer
                                .frame(width: 80, height: 70)
                                .shimmer() // Apply the shimmer effect
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                        case .failure:
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.gray)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(width: 80, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                // MARK: - Product Details Section
                VStack(alignment: .leading, spacing: 5) {
                    MyMontserratText(text: product.name,
                                     fontSize: 16,
                                     color: .primary, fontWeight: .medium)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .overlay(
                            Group {
                                // Now, we check product.name.isEmpty directly
                                if product.name.isEmpty {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 16)
                                        .shimmer()
                                }
                            }
                        )

                    HStack(spacing: 6) {
                        MyMontserratText(text: product.discountedPrice,
                                         color: Color.gray,
                                         fontWeight: .medium)
                            .strikethrough()
                            .overlay(
                                Group {
                                    // Direct check
                                    if product.discountedPrice.isEmpty {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.gray.opacity(0.2))
                                            .frame(width: 60, height: 14)
                                            .shimmer()
                                    }
                                }
                            )

                        MyMontserratText(text: product.price,
                                         color: AppColors.primary,
                                         fontWeight: .medium)
                            .overlay(
                                Group {
                                    // Direct check
                                    if product.price.isEmpty {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(AppColors.primary.opacity(0.2))
                                            .frame(width: 50, height: 14)
                                            .shimmer()
                                    }
                                }
                            )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Quantity Controls
                    HStack(spacing: 0) {
                        Button(action: {
                            if let currentQuantity = Int(product.quantity), currentQuantity > 1 {
                                onQuantityChange?(product.id, currentQuantity - 1)
                            }
                        }) {
                            MyMontserratText(text: "-", color: Color.white, fontWeight: .medium)
                                .frame(width: 26, height: 26)
                                .background(AppColors.categoryYellow)
                                .clipShape(Circle())
                                .font(.system(size: 20, weight: .bold))
                                .padding(.top ,2)
                                .padding(.bottom ,2)
                        }
                        // Use the unwrapped product directly
                        .disabled((Int(product.quantity) ?? 0) <= 1)

                        MyMontserratText(text: product.quantity,
                                         color: Color.white,
                                         fontWeight: .medium)
                            .font(.body)
                            .frame(minWidth: 30, alignment: .center)
                            .background(AppColors.primary)
                            .cornerRadius(5)
                        

                        Button(action: {
                            if let currentQuantity = Int(product.quantity) {
                                onQuantityChange?(product.id, currentQuantity + 1)
                            }
                        }) {
                            MyMontserratText(text: "+", color: Color.white, fontWeight: .medium)
                                .frame(width: 26, height: 26)
                                .background(AppColors.categoryYellow)
                                .clipShape(Circle())
                                .font(.system(size: 20, weight: .bold))
                                .padding(.top ,2)
                                .padding(.bottom ,2)
                        }
                    }
                    .padding(.horizontal, 5)
                    .background(AppColors.primary)
                    .cornerRadius(25)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
                   .background(Color.white)
                   .cornerRadius(12)
                   .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                   .overlay(
                       RoundedRectangle(cornerRadius: 12)
                           .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                   )
        } else {
            // Placeholder for when product is nil, showing a full shimmer
            ShimmerPlaceholderView()
        }
    }
}

// MARK: - ShimmerPlaceholderView (New Helper View)
struct ShimmerPlaceholderView: View {
    var body: some View {
        HStack(alignment: .center, spacing: 15) {
            // Image Placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 80, height: 70)
                .shimmer()

            // Details Section Placeholder
            VStack(alignment: .leading, spacing: 5) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 150, height: 16) // Placeholder for name
                    .shimmer()

                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 60, height: 14) // Placeholder for discounted price
                        .shimmer()
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColors.primary.opacity(0.2))
                        .frame(width: 50, height: 14) // Placeholder for price
                        .shimmer()
                }

                RoundedRectangle(cornerRadius: 25) // Placeholder for quantity controls
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 100, height: 30)
                    .shimmer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Delete Button Placeholder
            Circle()
                .fill(Color.red.opacity(0.2))
                .frame(width: 30, height: 30)
                .shimmer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}

struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        CartView(fromWare: "ddf", selectedTab: .constant(0))
    }
}

