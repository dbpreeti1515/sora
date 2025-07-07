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

    var body: some View {
        
    
            VStack() {
                HeaderView(title: "My Orders")
           
                ScrollView {
                    LazyVStack(spacing: h*0.015) {
                        ForEach(productsOrder, id: \.name) { product in
                            
                            Button {
                                router.navigate(to: .orderDetailView)
                            } label: {
                                MyOrderCard(product: product)
                                   
                            }
                        }
                    }
                    .padding(.horizontal, h * 0.02)
                    
                }
               
               // .scrollDisabled(true)
            }
            .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
    }

}

#Preview {
    MyOrderView()
}
