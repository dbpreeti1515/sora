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
                    } else {
                        MyOrdersEmptyStateView {
                            router.navigateToRootOfCurrentFlow()
                        }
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

#Preview(body: {
    MyOrdersEmptyStateView {
        
    }
})

struct MyOrdersEmptyStateView: View {
    // Action to perform when the "Start Shopping" button is tapped
    var onStartShopping: () -> Void

    var body: some View {
        VStack(spacing: 20) { // Provides vertical spacing between elements
            Spacer() // Pushes content towards the center

            // 1. Illustration/Icon
            Image(systemName: "box.truck.fill") // A relevant SF Symbol
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(.gray) // Or your app's primary color
                .padding(.bottom, 10)

            // 2. Primary Message (Headline)
            Text("No Orders Placed Yet!")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)

            // 3. Secondary Message (Body Text)
            Text("Looks like your order history is empty. Start exploring our wide range of products and find something you love!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal) // Add horizontal padding for readability on smaller screens

            // 4. Call to Action (CTA) Button
//            Button(action: onStartShopping) {
//                Text("Start Shopping")
//                    .font(.headline)
//                    .foregroundColor(.white)
//                    .padding(.vertical, 12)
//                    .padding(.horizontal, 40)
//                    .background(Color.blue) // Your app's accent color
//                    .cornerRadius(8)
//            }
//            .padding(.top, 20) // Space above the button

            Spacer() // Pushes content towards the center

            // Optional: If you want to put something at the very bottom
            // Text("Have questions? Contact Support.")
            //     .font(.footnote)
            //     .foregroundColor(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity) // Make it fill available space
        .background(Color.white) // Or your app's background color
        .navigationTitle("My Orders") // If this view is pushed onto a navigation stack
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    MyOrderView()
}
