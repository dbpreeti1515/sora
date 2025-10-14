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
    let product: Product? // Make sure to provide a product or nil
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
            // Product Text Section
            VStack(alignment: .leading, spacing: 2) {
                //  MyMontserratText{
                //   Text : (Product?.name ?? "")
                //  }
                Text(product?.name ?? "") // Default to empty string if product name is nil
                    .font(.custom( "Montserrat", size:  w * 0.0374))
                    .fontWeight(.bold)
                    .foregroundColor(Color.black)
                    .lineLimit(2) // Limit to 2 lines
                    .multilineTextAlignment(.leading) // Align text to the left
                    .padding(.top, 4) // Reduced padding
                    .fixedSize(horizontal: false, vertical: true)
                
                // Ensures text wraps without causing unnecessary space
                HStack(spacing: 2) {
                    if let discountedPrice = product?.discountedPrice, !discountedPrice.isEmpty {
                        MyMontserratText(
                            text:
                                "KD \(discountedPrice)",
                            fontSize: w * 0.0267,
                            color: AppColors.priceColor.opacity(0.7),
                            fontWeight: .bold
                        )
                    }
                    if let price = product?.price {
                        MyMontserratText(
                            text: " KD \(String(format: "%.3f", price)) ",
                            fontSize: w * 0.0267,
                            color: AppColors.discountColor.opacity(0.7),
                            fontWeight: .medium
                        )
                        .strikethrough()
                    }
                    if let discount = product?.discountPercentage, !discount.isEmpty {
                        MyMontserratText(
                            text: "\(discount)% ",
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


#Preview {
    HomeView(selectedTab: .constant(0))
}
