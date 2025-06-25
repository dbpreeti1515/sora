//
//  HomeCateListView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 23/06/25.
//
import SwiftUI

struct HomeCateListView: View {
    @StateObject private var viewModel = HomeCateViewModel()
    @State private var searchText: String = ""
    @EnvironmentObject var router: AppRouter
    var categoriesId:Int?
    var categoriesName:String?
    
    
    var body: some View {
        VStack {
            // Search Bar with Header
            HeaderView(title: categoriesName ?? "Categories")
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
                Spacer()
                ErrorMessageView(message: error)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack {
                        ForEach(viewModel.products ?? [], id: \.id) { product in
                            SearchCart(product: product).onTapGesture {
                                router.navigate(to: .productDetailView(productId: product.id))
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                Spacer()
            }
        }
        .onAppear {
            Task {
                await viewModel.fetchProductList(categoryId: (categoriesId ?? 0).description)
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
