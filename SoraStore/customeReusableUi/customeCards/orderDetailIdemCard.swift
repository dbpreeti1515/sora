//
//  orderDetailIdemCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//

import SwiftUI

struct OrderDetailItemCard: View {
    let product: Product
    let addToCartAction: () -> Void
    
    // Screen width and height for responsive sizing
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    
    // Add state for rating
    @State private var rating = 3
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) { // spacing responsive

            HStack(alignment: .center, spacing: w * 0.04) {
                // Product Image with background shape
                ZStack {
                    RoundedRectangle(cornerRadius: w * 0.031)
                        .fill(AppColors.primaryLight) // Your custom background color
                        .frame(width: w * 0.20, height: w * 0.20) // Adjust size as needed
                        
                    //
                    Image(product.image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.15, height: w * 0.15)
                    
                }
                
                VStack(alignment: .leading, spacing: h * 0.007) {
                    
                    
                    MyMontserratText(text: product.name,fontSize: w*0.04,fontWeight: .regular)
                    MyMontserratText(text: "items :10",fontSize: w*0.0335,color: .gray,fontWeight: .regular)
                    MyMontserratText(text: "KD 5.500",fontSize: w*0.0335,color: .gray,fontWeight: .regular)
//                    MyMontserratText(text: product.status!, fontSize: w * 0.0345, color: product.statusTextColour!)
//                        .padding(.horizontal, w * 0.04)
//                        .padding(.vertical, h * 0.008)
//                        .background(product.statusColour)
//                        .cornerRadius(w * 0.4)

                    
                    
                    
                    
                    
                }
                
                Spacer()
            }
            
//            HStack {
//                StarRatingView(rating: $rating)
//                
//                Spacer()
//                
//                MyMontserratText(text: "Add Review",fontSize: w*0.035, color: AppColors.primary,
//
//                                 fontWeight: .medium)
//            
//            }
        }
        .padding(15)
        .background(Color.white)
//        .cornerRadius(w * 0.0)
        .overlay( // Use overlay for adding a border with rounded corners
            RoundedRectangle(cornerRadius: w * 0.045)
                .stroke(Color.gray.opacity(0.4), lineWidth: 1) )
//        .shadow(color: Color.black.opacity(0.1), radius: 9, x: 1, y: 5)
    }
}

struct StarRatingView: View {
    @Binding var rating: Int
    let maxRating = 5
    
    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .resizable()
                    .frame(width: w*0.04, height: w*0.04)
                    .foregroundColor(Color.orange)
                    .onTapGesture {
                        rating = index
                    }
            }
        }
    }
}
#Preview
{
    OrderDetailView()
}
