//
//  SearchScreen.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//

import SwiftUI

struct SearchScreen: View {
    @StateObject private var viewModel = SearchViewModel()
    @State private var searchText: String = ""
    @EnvironmentObject var router: AppRouter
    var body: some View {
        VStack(spacing: 8) {
            // Search Bar with Header
            HeaderView(title: "Search")
            
            TextField("Search...", text: $searchText)
                .onChange(of: searchText) { oldValue, newValue in
                    Task {
                        await viewModel.searchProducts(query: newValue)
                    }
                }
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(AppColors.primary, lineWidth: 1.5)
                        .background(AppColors.textFieldBgColor.cornerRadius(12))
                )
                .foregroundColor(.black)
                .padding(.horizontal)
                .submitLabel(.search) // Adds keyboard search button
                .textInputAutocapitalization(.none) // Prevents auto-capitalization
            Spacer()
            // Loading, Error, or Product List
            if viewModel.isLoading {
                ScrollView {
                    LazyVStack {
                        ForEach(0..<8, id: \.self) { _ in
                            ShimmerPlaceholderView()
                                .frame(height: 100)
                                .padding(.vertical, 8)
                        }
                    }
                }
                .padding(.horizontal, 12)
                Spacer()
            } else if let error = viewModel.errorMessage {
                ErrorMessageView(message: error)
                Spacer()
            } else {
                Spacer()
                ScrollView {
                    LazyVStack {
                        ForEach(viewModel.products ?? [], id: \.id) { product in
                            SearchCart(product: product).onTapGesture {
                                router.navigate(to: .productDetailView(productId: product.id, attributesSeletedChoosen: nil))
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                Spacer()
            }
        }
        .navigationBarBackButtonHidden()
        .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
            Color.white
                .frame(height: 0)
                .background(Color.white)
                .padding(.horizontal, 8)
        }
    }
}

#Preview {
    SearchScreen()
}


struct SearchCart: View {
    var product: SearchModel? // Assuming SearchModel is the intended model
    
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        if let product = product {
            HStack(alignment: .center, spacing: 15) {
                // Product Image Section
                ImageView(urlString: product.image ?? "")
                    .frame(width: 80, height: 70)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                // Product Details Section
                VStack(alignment: .leading, spacing: 5) {
                    MyMontserratText(text: product.name ?? "",
                                 fontSize: 16,
                                 color: .primary,
                                 fontWeight: .medium)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack(spacing: 6) {
                        MyMontserratText(text: product.price ?? "",
                                         color: AppColors.primary,
                                     fontWeight: .medium)
                           
                        
                        if let discounted = product.discounted_price , !discounted.isEmpty {
                           
                            MyMontserratText(text: product.price ?? "",
                                     
                                             color: Color.gray,
                                         fontWeight: .medium)
                                        .strikethrough()
                        }
                        
                        if let discount = product.discount_percentage {
                            MyMontserratText(text: "\(discount)",
                                         color: Color.gray,
                                         fontWeight: .medium)
                                
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        } else {
            ShimmerPlaceholderView()
        }
    }
}
