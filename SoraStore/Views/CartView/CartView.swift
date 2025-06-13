
import SwiftUI
struct CartView: View {
    @State private var couponCode: String = ""
    
    @StateObject private var viewModel = CardVViewModel()
    
    var fromWare: String

    @Environment(\.presentationMode) var presentationMode
    @State private var products: [Product] = [
        Product(name: "Soft Plush Bear Toy", image: ImageUtils.HomeViewImages.toy, backgroundImage: ImageUtils.HomeViewImages.newarrival1, price: 1.50, quantity: 4),
        Product(name: "Stainless Steel Water Bottle", image: ImageUtils.HomeViewImages.bottle, backgroundImage: ImageUtils.HomeViewImages.newarrival2, price: 2.50, quantity: 5),
        Product(name: "Cloth Shopping Bag", image: ImageUtils.HomeViewImages.sunglass, backgroundImage: ImageUtils.HomeViewImages.newarrival3, price: 3.00, quantity: 2)
    ]

    @State private var navigateToNext = false

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width

    var body: some View {
            ScrollView {
                VStack {
                    HStack {
                        if fromWare == "showBackButton" {
                            BackButton()
                            Spacer()

                        }
                        MyMontserratText(text: "Card", fontSize: w * 0.08, color: .black, fontWeight: .medium) // responsive font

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
                    .padding(.top, 20)
                    
                    
                     if viewModel.isLoading {
                         ForEach(0..<4, id: \.self) { index in
                             ProductCardShimmer()
                         }
                         //CartProductModel
                     } else if let cardResponse = viewModel.cartResponseModel?.data, let cardList = cardResponse.products, !cardList.isEmpty {
                         // Cart Items List
                         ForEach(cardList, id: \.id) { product in
                             CartItemView(
                                 product: product,
                                 onQuantityChange: { productId, newQuantity in
                                     if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
                                         viewModel.cartResponseModel?.data?.products?[index].quantity = String(newQuantity)
                                         print("Product \(productId): New quantity \(newQuantity)")
                                     }
                                 },
                                 onDelete: { productId, newQuantity in
                                     if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
                                         viewModel.cartResponseModel?.data?.products?[index].quantity = String(newQuantity)
                                         print("Product \(productId): New quantity \(newQuantity)")
                                     }
                                 }
                             )
                         }
                         .onDelete(perform: { indexSet in
                             //cardList.remove(atOffsets: indexSet)
                         })
                         .listRowSeparator(.hidden)
                     }


           

                    MyMontserratText(text: "Coupon Code", fontSize: w * 0.06, color: TextStyle.Medium24.color, fontWeight: .bold)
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

                    VStack(spacing: 15) {
                        HStack {
                            CardPriceView(text: "Price (3 Items)")
                            Spacer()
                            CardPriceView(text: "KD 16.500")
                        }

                        HStack {
                            CardPriceView(text: "Discount (10%)")
                            Spacer()
                            CardPriceView(text: "KD 3.500")
                        }

                        HStack {
                            CardPriceView(text: "Delivery Charges")
                            Spacer()
                            CardPriceView(text: "KD 0.500")
                        }

                        HStack {
                            CardPriceView(text: "Other Charges")
                            Spacer()
                            CardPriceView(text: "KD 0.500")
                        }

                        Divider()

                        HStack {
                            MyMontserratText(text: "Total Amount", color: .black, fontWeight: .bold)
                            Spacer()
                            MyMontserratText(text: "KD 12.000", color: .black, fontWeight: .bold)
                        }
                        Divider()

                        HStack {
                            MyMontserratText(text: "Congratulations! You’ve saved KD 4.500!", fontSize: w * 0.04, color: AppColors.successColour, fontWeight: .medium, isItalic: true)
                                .lineSpacing(TextStyle.Medium14.lineHeight)
                                .kerning(TextStyle.Medium14.letterSpacing)
                            Spacer()
                        }
                    }
                    .listRowSeparator(.hidden)

                    CustomButton(title: "Continue", height: w * 0.16) {
                        // Add navigation action if needed
                    }
                    .listRowSeparator(.hidden)
                } .padding(.horizontal, h * 0.02)
              
                
            } .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.white
                    .frame(height: 0)
                    .background(Color.white)
                    .padding(.horizontal, h * 0.02)
            }
            .onAppear {
                Task {
                    await viewModel.getCartList()
                }
            }
 
    }

    // Delete product action
    private func deleteProduct(at index: Int) {
        withAnimation {
            products.remove(at: index) // Remove the specific product using its index
        }
    }
}

struct CartItemView: View {
    var product: CartProductModel // Product is now non-optional, as we are not handling loading states within this view directly
    // This view will assume it always receives a valid product

    // Callbacks to pass product ID and new quantity to the parent
    let onQuantityChange: ((_ productId: Int, _ newQuantity: Int) -> Void)?
    let onDelete: ((_ productId: Int, _ newQuantity: Int) -> Void)?

    var body: some View {
        HStack(alignment: .center, spacing: 15) {
            // MARK: - Product Image Section
            ZStack {
                // AsyncImage for product image (no shimmer logic here)
                AsyncImage(url: URL(string: product.images)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView() // Show loading indicator while image loads
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        Image(systemName: "photo") // Show error icon if image fails to load
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 80, height: 70) // Slightly smaller than potential background
                .clipShape(RoundedRectangle(cornerRadius: 8)) // Apply corner radius directly
            }

            // MARK: - Product Details Section
            VStack(alignment: .leading, spacing: 5) {
                // Product Name
                MyMontserratText(text: product.name,
                                 fontSize: 16,
                                 color: .primary, fontWeight: .medium)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // Price and Discounted Price
                HStack(spacing: 6) {
                    MyMontserratText(text: product.discountedPrice,
                                     color: Color.gray,
                                     fontWeight: .medium)
                        .strikethrough()

                    MyMontserratText(text: product.price,
                                     color: AppColors.primary,
                                     fontWeight: .medium)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // Quantity Controls
                HStack(spacing: 0) {
                    Button(action: {
                        if let currentQuantity = Int(product.quantity),
                           currentQuantity > 1 {
                            onQuantityChange?(product.id, currentQuantity - 1)
                        }
                    }) {
                        MyMontserratText(text: "-", color: Color.white, fontWeight: .medium)
                            .frame(width: 28, height: 28)
                            .background(AppColors.categoryYellow)
                            .clipShape(Circle())
                            .font(.system(size: 20, weight: .bold))
                    }
                    .disabled((Int(product.quantity) ?? 0) <= 1) // Disable if quantity is 1 or less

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
                            .frame(width: 28, height: 28)
                            .background(AppColors.categoryYellow)
                            .clipShape(Circle())
                            .font(.system(size: 20, weight: .bold))
                    }
                }
                .padding(.horizontal, 5)
                .background(AppColors.primary)
                .cornerRadius(25)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // MARK: - Delete Button
            Button(action: {
                if let currentQuantity = Int(product.quantity) {
                    onDelete?(product.id, currentQuantity - 1)
                }
               
            }) {
                Image(systemName: "trash.fill")
                    .foregroundColor(.red)
                    .font(.title2)
                    .padding(5)
            }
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
        CartView(fromWare: "ddf")
    }
}

