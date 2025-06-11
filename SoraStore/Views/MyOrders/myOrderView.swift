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
                ZStack {
                    
                    MyMontserratText(text: "My Orders", fontSize: w*0.065, fontWeight: .bold)


                    HStack {
                        BackButton()
                        
                        Spacer()
                    }
                }

                ScrollView {
                    LazyVStack(spacing: h*0.015) {
                        ForEach(products, id: \.name) { product in
                            
                            
                            
                            Button(action: {
                                router.navigate(to: .orderDetailView)

                                
                                
                            }){                            MyOrderCard(product: product)
}
                        }
                    }
                   
                    .padding(.bottom, h * 0.02)
                }
            } .padding(.horizontal, w * 0.04).navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
    
        
    }


}

#Preview {
    MyOrderView()
}
