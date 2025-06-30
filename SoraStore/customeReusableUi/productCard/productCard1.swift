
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
                ImageView(urlString: product?.image ?? "")
                    .scaledToFit()
                    .padding(12)
            }
            .frame(height: h * 0.16) // ✅ Controlled height
            .clipShape(RoundedCorner(radius: 12, corners: [.topLeft, .topRight]))
           
            // Product Text Section
            VStack(alignment: .leading, spacing: 2) {
                MyMontserratText(
                    text: product?.name ?? "",
                    fontSize: w * 0.035,
                    fontWeight: .semibold,
                    maxLines: 2
                )
                .padding(.top, 8)

                HStack(spacing: 2) {
                    
                    if let discounted_price = product?.discounted_price, !discounted_price.isEmpty {
                        MyMontserratText(
                            text: discounted_price,
                            fontSize: w * 0.03,
                            color: AppColors.priceColor,
                            fontWeight: .bold
                        )
                    }
                    
                    
                    MyMontserratText(
                        text: product?.price ?? "",
                        fontSize: w * 0.025,
                        color: AppColors.discountColor,
                        fontWeight: .regular,
                        decoration: .strikethrough
                    )

                 

                    if let discount = product?.discount_percentage, !discount.isEmpty {
                        MyMontserratText(
                            text: discount,
                            fontSize: w * 0.03,
                            color: AppColors.discountPreColor,
                            fontWeight: .semibold
                        )
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
        }
        .frame(width: w * 0.427, height: h * 0.28) // ✅ Fixed card size
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 1)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.cartBorderColor, lineWidth: 1)
               
        }
    }
}

struct ProductCard12: View {
    let product: ProductModel?
    let onHeartTap: (() -> Void)?
    let onCartTap: (() -> Void)?
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    var body: some View {

        LazyVStack(alignment: .leading){
            ZStack(alignment: .topLeading) {
                // Inner ZStack centered within the outer ZStack
               // ZStack(alignment: .center) {
//                    ImageView(urlString: product?.background_image ?? "")
//                        .frame(width: w*0.32, height: h*0.125)
                    // Product Image (centered within the background)
                    ImageView(urlString: product?.image ?? "")
                        .scaledToFit()
                        .frame(width: w*0.25, height: h*0.15)
//                }
//                .frame(maxWidth: .infinity, maxHeight: .infinity) // Ensure the ZStack

                Button(action: {
                    // Execute the onHeartTap callback if it's provided
                    print("Heart tapped")
                    onHeartTap?()
                }) {
                    Image(systemName: "heart.fill") // Heart icon
                        .foregroundColor(.gray)
                        .padding(w*0.018)
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                }
            }

            
            
            VStack(){
                HStack {
                    MyMontserratText(text:  product?.name ?? "",fontWeight: .medium)
                    Spacer()
                }
                
                    HStack(alignment: .top) {
                           MyMontserratText(
                            text: product?.price ?? "", // Format the price as a string
                               fontSize: w * 0.025,
                               color: AppColors.primary,
                               fontWeight: .medium
                           )
                 

                    
                    Spacer()
                    Button(action: {
                        
                        print(w)
                        print(h)
                        
                        onCartTap?()
                    }) {
                        Image(systemName: "plus") // The plus icon
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.white) // Icon color
                            .padding(w*0.013)
                            .frame(width: w*0.07, height: h*0.031) // Icon size

                        // Padding around the icon
                            .background(AppColors.primary) // Background color
                            .cornerRadius(8) // Apply corner radius to make it rounded
                    }
                }
                
            
            }
            
            
            // Product Name
      
        }
            .padding(.vertical, h * 0.012) // Vertical padding adjusted based on screen height
            .padding(.horizontal, w * 0.025)
            .frame(width: w * 0.43	, height: h * 0.3256) // ✅ Fixed width and height
              .background(Color.white) // Ensure a white background behind the card
              .cornerRadius(17) // Apply corner radius to the outermost container
              .shadow(color: Color.black.opacity(0.05), radius: 9, x: 1, y: 5)
              .overlay(
                  RoundedRectangle(cornerRadius: 17) // Apply rounded corners to the border
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1.8)
                  // Apply border to the container
              )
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
