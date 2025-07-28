//
//  myOrderView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 23/05/25.
//


import SwiftUI

struct MyOrderView: View {
    @Environment(\.presentationMode) var presentationMode

    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @EnvironmentObject var router: AppRouter
    @StateObject private var viewModel = MyOrderViewModel()
    
    var body: some View {
      //  NavigationView {
            
            VStack() {
                HeaderView(title: "My Orders")
                
                ScrollView(showsIndicators: false) {
                    VStack {
                        if viewModel.isLoading {
                            ForEach(0..<6) {_ in
                                MyOrderCardShimmer()
                            }
                            
                        } else if let myOrder = viewModel.myOrderModel?.data, !myOrder.isEmpty {
                            LazyVStack(spacing: h*0.015) {
                                ForEach(myOrder, id: \.orderNumber) { product in
                                    Button(action: {
                                        router.navigate(to: .orderDetailView(orderId: "\(product.orderId ?? 0)"))
                                        
                                    }){
                                        MyOrderCard(detail: product)
                                    }
                                    
                                }
                            }
                            
                            //.padding(.bottom, h * 0.02)
                        } else {
                            MyOrderEmptyStateView()
                        }
                    }
                    .padding(.horizontal, w * 0.05)
                }
              
            }
            .onAppear {
                Task {
                    await viewModel.fetchMyOrder()
                }
                
            }
            
        //}
      
        .navigationBarHidden(true) // Hide the default NavigationView bar
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea()) // White background for the entire screen
    
    }


}

#Preview(body: {
    MyOrderEmptyStateView()
})

// MARK: - Main FavoriteEmptyStateView
struct MyOrderEmptyStateView: View {
    // Assuming you have an AppRouter or similar for navigation
    
    var w = UIScreen.main.bounds.size.width
    var body: some View {
        
        VStack {
            
            VStack(spacing: 16) {
                
                ZStack {
                    Circle()
                        .fill(AppColors.buttonBgLightColor)
                        .frame(width: w * 0.171, height: w * 0.171)
                    Image("imgOrderEmpty")
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.094, height: w * 0.094)
                        .background(AppColors.buttonBgLightColor)
                    //.clipShape(Circle())
                }
                
                VStack(spacing: 12) {
                    MyMontserratText(text: "orderEmpty",fontSize: w *  0.043, color: .black, fontWeight: .medium, textAlign: .center)
                    
                    MyMontserratText(text: "msgOrderEmpty",fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
                }.padding(.horizontal, 20)
                
            }
            
            Spacer() // Pushes content to the center vertically
            
        }
        
    }
}

#Preview {
    MyOrderView()
}
