//
//  SizeVariantTypeView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 03/09/25.
//

import SwiftUI

#Preview {
    ProductDetailView(productId: 1104)
}


// MARK: - SizeVariant and SizeVariant Updates
struct SizeVariantTypeView: View {
    let sizedList: [SizeVariant]?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]]
    let onSelectSize: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let values = sizedList, !values.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(values) { dict in
                            SizeVariantValueView(
                                value: dict,
                                geometry: geometry,
                                selectedValues: $selectedValues,
                                onSelectSize: onSelectSize
                            )
                        }
                    }
                    .padding(.leading , 8)
                    .padding(.top ,20)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        
    }
}

struct SizeVariantValueView: View {
    let value: SizeVariant?
    let geometry: GeometryProxy
    @Binding var selectedValues: [[String: String]]
    @StateObject private var viewModel = ProductDetailViewModel()
    @State private var shake = false
    let onSelectSize: () -> Void
    
    private var isSelected: Bool {
        selectedValues.contains { dict in
            dict["value"] == value?.size ?? ""
        }
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack {
                MyMontserratText(
                    text: value?.size ?? "",
                    fontSize: 10,
                    color: isSelected ? .white : .black,
                    fontWeight: .bold
                )
                .frame(width: geometry.size.width * 0.2 ,height: geometry.size.height * 0.04)
                .background(value?.stock == "0"
                             ? Color.gray.opacity(0.2) // disabled look
                             : (isSelected ? AppColors.primary : AppColors.primaryLight))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .scaleEffect(isSelected ? 1.05 : 1.0) // Animate selection scale
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
               
                .onTapGesture {
                    guard let availableStock = Int(value?.stock ?? "0"), availableStock > 0 else { return }

                    let currentCartCount = viewModel.productDetail?.cartCounts ?? 0
                    if currentCartCount >= availableStock { return }

                    withAnimation(.spring()) {
                        // Remove previous "size" selections
                        selectedValues.removeAll { $0["name"] == "size" }
                        
                        // Add new size selection
                        selectedValues.append(["name": "size", "value": value?.size ?? ""])
                        onSelectSize()
                        shake.toggle()
                    }
                }
                .animation(.easeInOut(duration: 0.1).repeatCount(3, autoreverses: true), value: shake)
            }
           

            // Badge OUTSIDE (like Flipkart)
            if value?.stock == "0" {
                MyMontserratText( text: "outofStock", fontSize: geometry.size.width * 0.02, color: .white, fontWeight: .bold )
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(AppColors.redColor)
                    .clipShape(Capsule())
                    .offset(x: 6, y: -8) // Moves it outside top-right corner
                    .transition(.opacity.combined(with: .scale)) // Smooth fade-in
                    .animation(.easeInOut(duration: 0.3), value: value?.stock)
            }
        }
    }
}
