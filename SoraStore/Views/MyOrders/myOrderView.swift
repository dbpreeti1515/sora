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
        
    
            VStack() {
                HeaderView(title: "My Orders")

                ScrollView {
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
                       
                        .padding(.bottom, h * 0.02)
                    }
                    
                  
                }
                .padding(.horizontal, w * 0.04)
            }
            .onAppear {
                    Task {
                        await viewModel.fetchMyOrder()
            }
          
            }
      

            
           .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
    
        
    }


}

#Preview {
    MyOrderView()
}
