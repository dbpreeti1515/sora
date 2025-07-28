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
    @State private var overlayOpacity: Double = 1.0
    
    var body: some View {
      //  NavigationView {
            
            VStack() {
                HeaderView(title: "My Orders")
                ZStack {
                    
                    ScrollView(showsIndicators: false) {
                        VStack {
                           if let myOrder = viewModel.myOrderModel?.data, !myOrder.isEmpty {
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
                    
                    if viewModel.isLoading {
                        Color.white
                            .ignoresSafeArea()
                            .opacity(overlayOpacity) // Apply opacity to the entire overlay
                            .overlay(
                                VStack {
                                    LottieView1("loading_animation")
                                        .frame(width: 180, height: 180) .transition(.opacity) // This transition applies when 'newLoader' changes
                                       
                                }
                            )
                            .transition(.opacity) // This transition applies when 'newLoader' changes
                            .zIndex(1)
                    }
                    
                }
         
              
            }
            .enableSwipeBack()
            .refreshable {
                viewModel.isLoading = true
                overlayOpacity = 1.0
                Task {
                    await viewModel.fetchMyOrder()
                }
                
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                    withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                        overlayOpacity = 0.0 // Start the fade-out animation
                    }

                    // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                    // This duration should match or be slightly longer than the 'withAnimation' duration.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                        viewModel.isLoading = false // Remove the loader entirely
                    }
                }
            }
            .onAppear {
                viewModel.isLoading = true
                overlayOpacity = 1.0
                Task {
                    await viewModel.fetchMyOrder()
                }
                
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                    withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                        overlayOpacity = 0.0 // Start the fade-out animation
                    }

                    // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                    // This duration should match or be slightly longer than the 'withAnimation' duration.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                        viewModel.isLoading = false // Remove the loader entirely
                    }
                }
                
            }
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
