//
//  AddToCartConfirmCard.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/09/25.
//

import SwiftUI
import SDWebImageSwiftUI

struct AddToCartConfirmCard: View {
    // Content
    let imageURL: String?
    let title: String
    let variantSummary: String? // e.g., "Color: Red • Size: M"
    @State var quantity: Int?
    let stockQuantity:Int?
    let isAddStockAlready:Bool?
    
    // Actions
    let onCancel: () -> Void
    let onAddToCart: (_ stockAddToCart:Int) -> Void
    @Environment(\.dismiss) private var dismiss
    // UI State (internal)
    @State private var appear = false
    
    var body: some View {
        
        ZStack(alignment: .bottom) {
            AppColors.presentViewColor.opacity(0.1)
                            .onTapGesture {
                                dismiss()
                            }
                         .ignoresSafeArea() // Extends across safe areas
            
            VStack(spacing: 16) {
                // Success header
                
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Circle().fill(AppColors.primary))
                    
                    MyMontserratText(text: "addtoCartMessage")
                 
                    
                    Spacer()
                }
                
                // Product row
                HStack(spacing: 12) {
                    productThumb
                    VStack(alignment: .leading, spacing: 4) {
                        MyMontserratText(text: title,fontSize: w * 0.04, fontWeight: .semibold, maxLines: 2)
                    
                        
                        if let summary = variantSummary, !summary.isEmpty {
                            MyMontserratText(text: summary,fontSize: w * 0.03, color: AppColors.threeText, fontWeight: .regular, maxLines: 1)
                         
                        }
                     
                        
                        HStack {
                            HStack(spacing: 4) {
                                Button(action: {
                                    if (quantity ?? 0) > 1 {
                                        quantity = (quantity ?? 0) - 1
                                    }
                                }) {
                                    Image("imgMin")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: w * 0.0734 , height: w * 0.0734)
                                        .padding(2)
                                }
                                .disabled(stockQuantity ?? 0 <= 1)
                                
                                MyMontserratText(
                                    text: "\(quantity ?? 0)",
                                    fontSize:  w * 0.032,
                                    color: .black,
                                    fontWeight: .semibold
                                )
                             
                                
                                Button(action: {
                                    if let currentQty = quantity {
                                        if stockQuantity ?? 0 <= currentQty {
                                            SnackBarManager.shared.show(
                                                title: "QuantityReached",
                                                message: LocalizationManager.shared.currentLanguage == "en" ? "Only \(stockQuantity ?? 0) items are available for this product." : "يتوفر فقط \(stockQuantity ?? 0) من هذا المنتج.", // Changed message to indicate stock limit
                                                type: .error // Assuming a .error type exists for visual indication of a problem
                                            )
                                        } else {
                                            quantity! += 1
                                        }
                                    }
                                }) {
                                    Image("imgAdd")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: w * 0.0634 , height: w * 0.0634)
                                        .padding(2)
                                }
                            }
                            .padding(.horizontal, 2)
                            .background(AppColors.bgPriceColor)
                            .cornerRadius(15)
                        
                            
                        }
                        if isAddStockAlready ?? false {
                            MyMontserratText(text: "alreadyinCartmsg",fontSize: w * 0.03, color: .green, fontWeight: .bold, maxLines: 5)
                        }
                    }
                    
                    
                    Spacer()
                }
                
                // CTAs
                HStack(spacing: 12) {
                    Button(action: onCancel) {
                        MyMontserratText(text: "Cancel", color: AppColors.primary,fontWeight: .bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                    }
                    Button {
                        onAddToCart(quantity ?? 0)
                    }label: {
                        MyMontserratText(text: "Add to Cart", color: .white,fontWeight: .bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(AppColors.primary))
                            .foregroundColor(.white)
                    }
                }
                
               
            }
            .padding(.horizontal ,16)
            .padding(.bottom ,32)
            .padding(.vertical ,16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.background)
                    .shadow(color: .black.opacity(0.12), radius: 18, x: 0, y: 10)
            )
           // .padding(.horizontal, 16)
            .offset(y: appear ? 0 : 40)
            .opacity(appear ? 1 : 0)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: appear)
            .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
            .onAppear { appear = true }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Added to Cart. \(title). Quantity \(quantity ?? 0).")
       
        }
       
        
    }
    
    @ViewBuilder
    private var productThumb: some View {
        if let src = imageURL, let url = URL(string: src) {
            WebImage(url: url)
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.black.opacity(0.05)))
                .shadow(radius: 1, y: 1)
                .accessibilityHidden(true)
        } else {
            Image(systemName: "shippingbox.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 60, height: 60)
                .foregroundColor(.secondary)
                .accessibilityHidden(true)
        }
    }
}


#Preview("Card Only – With Image (Light)") {
    AddToCartConfirmCard(
        imageURL: "https://picsum.photos/120",
        title: "Comfy Hoodie",
        variantSummary: "Color: Red • Size: M",
        quantity: 1, stockQuantity: 120, isAddStockAlready: true,
        onCancel: {},
        onAddToCart: {stockAddToCart in }
    )
    .padding()
    .background(Color(.systemBackground))
}


