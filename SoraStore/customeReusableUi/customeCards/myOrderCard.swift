//
//  myOrderCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 23/05/25.
//
import SwiftUI

struct MyOrderCard: View {
  let product: Product
  //  let addToCartAction: () -> Void
  // Screen width and height for responsive sizing
  let w = UIScreen.main.bounds.width
  let h = UIScreen.main.bounds.height
  var body: some View {
    VStack(alignment: .leading) { // spacing    }
      Spacer()
      HStack(alignment: .center, spacing: w * 0.04) {
        // Product Image with background shape
        ZStack {
          RoundedRectangle(cornerRadius: w * 0.030)
            .fill(AppColors.primaryLight) // Your custom background color
            .frame(width: w * 0.20, height: w * 0.19) // Adjust size as needed
          //
          Image(ImageUtils.HomeViewImages.toy)
            .resizable()
            .scaledToFit()
            .frame(width: w * 0.15, height: w * 0.15)
        }
          
        VStack(alignment: .leading, spacing: h * 0.007) {
            MyMontserratText(text: "Order #87788",fontSize: w*0.038,fontWeight: .medium)
            MyMontserratText(text: "Items :10",fontSize: w*0.0267,color: .gray,fontWeight: .regular)
            MyMontserratText(text: "KD 5.500",fontSize: w*0.0267,color: .gray,fontWeight: .regular)
            MyMontserratText(text: product.status!, fontSize: w * 0.032, color: product.statusTextColour!, fontWeight: .regular)
            .padding(.horizontal, w * 0.04)
            .padding(.vertical, h * 0.008)
            .background(product.statusColour)
            .cornerRadius(w * 0.4)
        }
        Spacer()
      }
      .padding(.vertical,10)
    }
    .padding(.horizontal,10)
    .background(Color.white)
    .cornerRadius(w * 0.04)
    .overlay( // Use overlay for adding a border with rounded corners
      RoundedRectangle(cornerRadius: w * 0.045)
        .stroke(AppColors.cartBorderColor, lineWidth: 1) )
      
     .shadow(color: Color.black.opacity(0.05), radius: w * 0.04, x: 4, y: 12)
  }
}

#Preview {
    MyOrderView()
}
