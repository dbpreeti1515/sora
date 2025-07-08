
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
    let onCartTap: (() -> Void)?

    var body: some View {
        VStack {
            // Product Image Section
            ZStack {
                AppColors.cartBgColor
                // Using Ternary operator for optional binding
                Image(product?.image ?? "placeholder_image") // If product is nil, use placeholder image
                    .resizable()
                    .scaledToFit()
                    .padding(8)
                    .frame(width: w * 0.25, height: h * 0.15)
                    .cornerRadius(5)
            }
            .frame(height: h * 0.16) // Controlled height
            .clipShape(RoundedCorner(radius: 16, corners: [.topLeft, .topRight]))
            .clipShape(RoundedCorner(radius: 12, corners: [.topLeft, .topRight]))
            
           
            // Product Text Section
            VStack(alignment: .leading, spacing: 2) {
                MyMontserratText(
                    text: product?.name ?? "",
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
                            fontSize:  w * 0.0267,
                            color: AppColors.priceColor.opacity(0.7),
                            fontWeight: .bold
                        )
                    }
                    
                    
                    MyMontserratText(
                        text: product?.price ?? "",
                        fontSize: w * 0.0267,
                        color: AppColors.discountColor.opacity(0.7),
                        fontWeight: .medium,
                        decoration: .strikethrough
                    )

                 

                    if let discount = product?.discount_percentage, !discount.isEmpty {
                        MyMontserratText(
                            text: discount,
                            fontSize: w * 0.0267,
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
        .frame(width: w * 0.420, height: h * 0.25) // Fixed card size
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.03), radius: w * 0.0427, x: 0, y: 1)
        .cornerRadius(w * 0.0427)
        .overlay {
            RoundedRectangle(cornerRadius: w * 0.0427)
                .stroke(AppColors.primaryLight, lineWidth: 1)
        }
    }
}


//#Preview {
//    CategoryDetailView(category: nil)
//}
struct HomeView_Previews2: PreviewProvider {
    static var previews: some View {
        // Create a state for selectedTab in the preview
        HomeView(selectedTab: .constant(0))  // Default value of 0 for selectedTab
    }
}
