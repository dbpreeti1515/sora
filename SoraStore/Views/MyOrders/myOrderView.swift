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

    var body: some View {
        
        NavigationView{
            VStack(spacing: 0) {
                headerView
                    .padding(.horizontal, w * 0.04)
                    .padding(.top, h * 0.02)
                    .padding(.bottom, 10)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(products, id: \.name) { product in
                            NavigationLink(destination: OrderDetailView()){
                                MyOrderCard(product: product) {
                                    print("\(product.name) added to cart")
                              
                                }
                            }.buttonStyle(PlainButtonStyle())
                           
                        }
                    }
                    .padding(.horizontal, w * 0.04)
                    .padding(.bottom, h * 0.02)
                }
            }  .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true) // Optional: hides full nav bar if needed
        }.navigationBarHidden(true)  //
    }

    // MARK: - Header View
    private var headerView: some View {
        ZStack {
            Text("My Orders")
                .font(.custom("Montserrat-Bold", size: 24))
                .foregroundColor(.black)

            HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(systemName: "arrow.left")
                        .foregroundColor(.black)
                        .font(.title3)
                        .padding(w*0.03)
                        .background(Color.gray.opacity(0.15))
                        .clipShape(Circle())
                }
                Spacer()
            }
        }
    }
}

#Preview {
    MyOrderView()
}
