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
                    Image(product.backgroundImage)
                        .resizable()
                        .frame(width: w * 0.25, height: w * 0.25)
                    Image(product.image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.25, height: w * 0.3)
                }
                
                VStack(alignment: .leading, spacing: h * 0.007) {
                    Text("Soft Plush Bear Toy")
                        .font(.system(size: w * 0.05, weight: .bold))
                        .foregroundColor(.black)
                        .lineLimit(2)
                    
                    Text("Amount Paid : KD 5.500")
                        .font(.system(size: w * 0.04))
                        .foregroundColor(.gray)
                    
                    Text("Qty - 02")
                        .font(.system(size: w * 0.03, weight: .medium))
                        .foregroundColor(.black)
                        .padding(.horizontal, w * 0.04)
                        .padding(.vertical, h * 0.008)
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(w * 0.04)
                }
                
                Spacer()
            }
            
            HStack {
                StarRatingView(rating: $rating)
                
                Spacer()
                
                MyMontserratText(text: "Add Review",fontSize: w*0.035, color: AppColors.primary,

                                 fontWeight: .medium)
            
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(w * 0.05)
        .shadow(color: Color.black.opacity(0.1), radius: 9, x: 1, y: 5)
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
