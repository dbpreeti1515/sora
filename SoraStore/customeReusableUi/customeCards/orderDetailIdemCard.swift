//
//  orderDetailIdemCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//

import SwiftUI

struct OrderDetailItemCard: View {
    let itemsDetails: ProductModel?
    let productDetails: () -> Void
    
    // Screen width and height for responsive sizing
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    
    // Add state for rating
    @State private var rating = 3
    @State private var qty = "qty"
    
    var body: some View {
        Button {
            productDetails()
        } label: {
            VStack(alignment: .leading, spacing: 20) { // spacing responsive

                HStack(alignment: .center, spacing: w * 0.04) {
                    // Product Image with background shape
     
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: w * 0.031)
                            .fill(AppColors.primaryLight) // Your custom background color
                            .frame(width: w * 0.20, height: w * 0.20) // Adjust size as needed
                        //
                        ImageView(urlString: itemsDetails?.image ?? "")
                            .scaledToFit()
                            .clipped()
                            .cornerRadius(12)
                            .frame(width: w * 0.15, height: w * 0.15)
                    }
                   
                   
                    VStack(alignment: .leading, spacing: h * 0.007) {
                        MyMontserratText(text: itemsDetails?.name ?? "",fontSize: w*0.04,fontWeight: .medium, maxLines: 2)
                        MyMontserratText(text: "\(qty) \(itemsDetails?.quantity ?? 0)",fontSize: w*0.0335,color: .gray,fontWeight: .regular)
                        MyMontserratText(text: "\(itemsDetails?.price ?? "")",fontSize: w*0.0335,color: .gray,fontWeight: .regular)
                        
                        if let attributes_choosen = itemsDetails?.variants, !attributes_choosen.isEmpty {
                            HStack(alignment: .top) {
                                ForEach(Array(attributes_choosen.enumerated()), id: \.1.id) { index, attributes in
                                    if let name = attributes.name, !name.isEmpty {
                                        if let value = attributes.value, !value.isEmpty {
                                            MyMontserratText(
                                                text: "\(value)\(index < attributes_choosen.count - 1 ? " |" : "")",
                                                fontSize: w * 0.032,
                                                color: AppColors.secondaryText,
                                                fontWeight: .medium
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .onAppear {
                        qty = Bundle.localizedString(forKey: "qty")
                    }
                    
                    Spacer()
                }
                
        
            }
            .padding(15)
            .background(Color.white)
            //.cornerRadius(w * 0.045)
            .overlay( // Use overlay for adding a border with rounded corners
                RoundedRectangle(cornerRadius: w * 0.045)
                    .stroke(Color.gray.opacity(0.4), lineWidth: 1) )
        }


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
