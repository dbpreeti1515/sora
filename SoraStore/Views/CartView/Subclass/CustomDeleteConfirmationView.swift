//
//  CustomDeleteConfirmationView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 27/06/25.
//

import SwiftUI

struct CustomDeleteConfirmationView: View {
    @Binding var isShowing: Bool
    var productName: String
    var onDeleteConfirmed: () -> Void

    var body: some View {
        ZStack {
            // Background dimming
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    isShowing = false // Dismiss when tapping outside
                }

            VStack(spacing: 20) {
                Image(systemName: "trash.fill") // Icon
                    .font(.largeTitle)
                    .foregroundColor(.red)

                Text("Remove \"\(productName)\"?") // Dynamic product name
                    .font(.headline)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Are you sure you want to permanently remove this product from your cart? This action cannot be undone.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)

                VStack(spacing: 10) {
                    Button(action: {
                        onDeleteConfirmed()
                        isShowing = false
                    }) {
                        Text("Yes, Remove It")
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.red)
                            .cornerRadius(10)
                    }

                    Button(action: {
                        isShowing = false
                    }) {
                        Text("Cancel")
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.gray, lineWidth: 1)
                            )
                    }
                }
            }
            .padding(25)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(radius: 20)
            .padding(.horizontal, 40) // Constrain width
        }
        .transition(.opacity.combined(with: .scale)) // Smooth transition
        .zIndex(1) // Ensure it's above other content in a ZStack
    }
}

//// How to use it in CartView:
//struct CartView: View {
//    // ... (your existing states) ...
//    @State private var showCustomDeleteConfirmation = false
//    @State private var productToDelete: ProductModel? // To pass specific product details
//
//    var body: some View {
//        ZStack {
//            // ... Your main CartView content (ScrollView, header, etc.) ...
//
//            if showCustomDeleteConfirmation {
//                CustomDeleteConfirmationView(
//                    isShowing: $showCustomDeleteConfirmation,
//                    productName: productToDelete?.name ?? "this product"
//                ) {
//                    // This closure is called when 'Yes, Remove It' is tapped
//                    if let id = productToDelete?.id, let index = selectedIndex {
//                        if SessionManager.shared.isGuest {
//                            Task {
//                                let isDeleted = CoreDataManager.shared.deleteCardProduct(productId: id.description)
//                                if isDeleted {
//                                    print("Product deleted successfully (Guest).")
//                                    viewModel.cartResponseModel?.data?.products?.remove(at: index)
//                                    await viewModel.getGuestCartList()
//                                } else {
//                                    print("Failed to delete the product (Guest).")
//                                }
//                            }
//                        } else if SessionManager.shared.isLoggedIn {
//                            Task {
//                                await deleteProduct(id: id, index: index)
//                            }
//                        }
//                    }
//                }
//            }
//        }
//        // ... (onAppear, navigationBarBackButtonHidden, etc.) ...
//        
//        // In your CartItemView onDelete/swipeActions:
//        // .onDelete: { productId in
//        //    if let index = viewModel.cartResponseModel?.data?.products?.firstIndex(where: { $0.id == productId }) {
//        //        productToDelete = viewModel.cartResponseModel?.data?.products?[index]
//        //        selectedIndex = index
//        //        showCustomDeleteConfirmation = true
//        //    }
//        // }
//    }
//}
