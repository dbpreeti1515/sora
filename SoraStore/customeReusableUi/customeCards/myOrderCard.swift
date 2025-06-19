//
//  myOrderCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 23/05/25.
//
import SwiftUI

struct MyOrderCard: View {
    let product: Product
//    let addToCartAction: () -> Void
    
    // Screen width and height for responsive sizing
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    
    var body: some View {
        VStack(alignment: .leading) { // spacing responsive
            // Top Row: ID and Date
            HStack {
                
                
                MyMontserratText(text: "SORA-9876543210",fontSize: w*0.035,color: Color.black.opacity(0.8)) // responsive font
                    .foregroundColor(Color.black.opacity(0.7))
                    .padding(.horizontal, w * 0.03)
                    .padding(.vertical, h * 0.007)
                    .background(Color.gray.opacity(0.15))
                    .clipShape(Capsule())
                
                

                MyMontserratText(text: "SMarch 28, 2025",fontSize: w*0.035,color: Color.black.opacity(0.8)) // responsive font
                    .foregroundColor(Color.black.opacity(0.7))
                    .padding(.horizontal, w * 0.03)
                    .padding(.vertical, h * 0.007)
                    .background(Color.gray.opacity(0.15))
                    .clipShape(Capsule())
                
                
              
            }
            Spacer()
            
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
                    
                    
                    MyMontserratText(text: "Soft Plush Bear Toy",fontSize: w*0.046,fontWeight: .bold)
                    MyMontserratText(text: "Amount Paid : KD 5.500",fontSize: w*0.0365,color: .gray,fontWeight: .regular)
                    MyMontserratText(text: "Pending",fontSize: w*0.0365,color: .white,fontWeight: .bold)
                        .padding(.horizontal, w * 0.04)
                        .padding(.vertical, h * 0.008)
                        .background(Color.red)
                        .cornerRadius(w * 0.04)
                 
                    
                    

                
                }
                
                Spacer()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(w * 0.075)
        .shadow(color: Color.black.opacity(0.1), radius: 9, x: 1, y: 5)
    }
}

#Preview {
    MyOrderView()
}
