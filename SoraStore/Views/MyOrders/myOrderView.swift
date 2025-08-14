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
    //var complationHandle:(()->Void)?

    
    var body: some View {
      //  NavigationView {
            
            VStack() {
                HeaderView(title: "My Orders")
                ZStack {
                    
                    ScrollView(showsIndicators: false) {
                        if SessionManager.shared.isGuest {
                            LoginRequiredView {
                                router.navigate(to: .changeAccount)
                            }
                        } else if SessionManager.shared.isLoggedIn {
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
                               } else if let myOrder = viewModel.myOrderModel?.data, myOrder.isEmpty  {
                                   MyOrderEmptyView {
                                       NavigationCallbackManager.shared.onMyOrderCompletion?()
                                       router.navigateBack()
                                   }
                                }
                                else if let status = viewModel.myOrderModel?.status, status == false  {
                                    MyOrderEmptyView {
                                        NavigationCallbackManager.shared.onMyOrderCompletion?()
                                        router.navigateBack()
                                    }
                                 }
                            }
                            .padding(.horizontal, w * 0.05)
                        }
                  
                    }
                    
                    if viewModel.isLoading {
                        Color.white
                            .ignoresSafeArea()
                            .opacity(overlayOpacity) // Apply opacity to the entire overlay
                            .overlay(
                                VStack {
                                    LottieView1("loading_animation")
                                        .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                       
                                }
                            )
                            .transition(.opacity) // This transition applies when 'newLoader' changes
                            .zIndex(1)
                    }
                    
                }
         
              
            }
            .noInternetOverlay(onRetry: {
                try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
                   if NetworkMonitor.shared.isConnected {
                       // maybe refresh your API or UI here
                       loginUserApiCall()
                   }
            })
            .enableSwipeBack()
            .refreshable {
                loginUserApiCall()
            }
            .onAppear {
                loginUserApiCall()
            }
        .navigationBarHidden(true) // Hide the default NavigationView bar
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea()) // White background for the entire screen
    
    }
    
    fileprivate func loginUserApiCall() {
        if SessionManager.shared.isLoggedIn {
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
    }

}

#Preview(body: {
    MyOrderEmptyStateView()
})

// MARK: - Main FavoriteEmptyStateView
struct MyOrderEmptyStateView: View {
    @State private var animateImage = false
    @State private var animateText = false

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
                            .scaleEffect(animateImage ? 1.0 : 0.5)
                            .opacity(animateImage ? 1 : 0)
                            .animation(.interpolatingSpring(stiffness: 200, damping: 15).delay(0.1), value: animateImage)
                }

                VStack(spacing: 12) {
                    MyMontserratText(
                        text: "orderEmpty",
                        fontSize: w * 0.043,
                        color: .black,
                        fontWeight: .medium,
                        textAlign: .center
                    )
                    .opacity(animateText ? 1 : 0)
                    .offset(y: animateText ? 0 : 10)
                    .animation(.easeOut(duration: 0.5).delay(0.3), value: animateText)

                    MyMontserratText(
                        text: "msgOrderEmpty",
                        fontSize: w * 0.0376,
                        color: AppColors.secondaryText,
                        fontWeight: .regular,
                        textAlign: .center
                    )
                    .opacity(animateText ? 1 : 0)
                    .offset(y: animateText ? 0 : 10)
                    .animation(.easeOut(duration: 0.5).delay(0.4), value: animateText)
                }
                .padding(.horizontal, 20)
            }

            Spacer()
        }
        .onAppear {
            animateImage = true
            animateText = true
        }
    }
}

struct MyOrderEmptyView: View {
    // --- States for Entry Animations ---
    @State private var bagScale: CGFloat = 0.5 // Starts small
    @State private var bagOpacity: Double = 0.0 // Starts invisible
    @State private var bagYOffset: CGFloat = -50 // Starts slightly above center
    @State private var bagRotation: Double = -20 // Starts tilted

    @State private var titleOpacity: Double = 0.0
    @State private var titleYOffset: CGFloat = 20 // Starts below its final position

    @State private var descriptionOpacity: Double = 0.0
    @State private var descriptionYOffset: CGFloat = 20

    @State private var buttonScale: CGFloat = 0.8 // Starts slightly smaller
    @State private var buttonOpacity: Double = 0.0

    // --- States for Continuous Idle Animations ---
    @State private var idleBagBounce: CGFloat = 0.0 // For vertical bob
    @State private var idleBagRotationY: Double = 0.0 // For subtle Y-axis rotation
    @State private var idleBagScaleEffect: CGFloat = 1.0 // For subtle breathing scale
    
    var complationHandle:(()->Void)?
    

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            // MARK: - Animated Shopping Bag & Falling Items
            ZStack {
                // Background circle (part of entry animation)
                Circle()
                    .fill(AppColors.primary.opacity(0.1))
                    .frame(width: 120, height: 120)
                    .scaleEffect(bagScale)
                    .opacity(bagOpacity)
                    .offset(y: bagYOffset)
                    .animation(.spring(response: 0.7, dampingFraction: 0.5, blendDuration: 0).repeatForever(autoreverses: true), value: idleBagScaleEffect) // Make background subtly follow bag

                // Main Bag Icon
                Image("imgOrderEmpty")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(AppColors.primary)
                    // Apply initial animation states
                    .scaleEffect(bagScale)
                    .opacity(bagOpacity)
                    .offset(y: bagYOffset)
                    .rotationEffect(.degrees(bagRotation))
                    // Apply continuous idle animations
                    .offset(y: idleBagBounce) // Vertical bob
                    .rotation3DEffect(
                        .degrees(idleBagRotationY),
                        axis: (x: 0, y: 1, z: 0) // Rotate around Y-axis
                    )
                    .scaleEffect(idleBagScaleEffect) // Subtle breathing scale
                    .animation(.spring(response: 0.8, dampingFraction: 0.6, blendDuration: 0).repeatForever(autoreverses: true), value: idleBagRotationY)
                    .animation(.spring(response: 1.0, dampingFraction: 0.7, blendDuration: 0).repeatForever(autoreverses: true), value: idleBagBounce)

 
                // MARK: - Falling "Items" (symbolizing emptiness)
                // These will animate downwards and disappear shortly after the view appears.
                FallingItemView(initialX: -40, initialY: -10, targetX: -60, targetY: 100, duration: 0.8, delay: 0.5, size: 15, color: EmptyColors.accentGreen, systemName: "circle.fill")
                FallingItemView(initialX: 30, initialY: -20, targetX: 50, targetY: 90, duration: 0.7, delay: 0.7, size: 12, color: EmptyColors.accentRed, systemName: "square.fill")
                FallingItemView(initialX: -10, initialY: 0, targetX: -20, targetY: 110, duration: 0.9, delay: 0.9, size: 10, color: EmptyColors.primary.opacity(0.7), systemName: "triangle.fill")
            }
            .onAppear {
                // Initial Entry Animation for the bag icon
                // It pops in, drops slightly, and then settles.
                withAnimation(.interpolatingSpring(stiffness: 100, damping: 10, initialVelocity: 5).delay(0.2)) {
                    bagScale = 1.0
                    bagOpacity = 1.0
                    bagYOffset = 0
                    bagRotation = 0
                }

                // Start continuous idle animations after the initial entry
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.spring(response: 0.8, dampingFraction: 0.6, blendDuration: 0).repeatForever(autoreverses: true)) {
                        idleBagRotationY = 10 // Start subtle Y-axis rotation
                        idleBagScaleEffect = 1.05 // Start subtle breathing scale
                    }
                    withAnimation(.spring(response: 1.0, dampingFraction: 0.7, blendDuration: 0).repeatForever(autoreverses: true)) {
                        idleBagBounce = -5 // Start subtle vertical bob
                    }
                }
            }


            // MARK: - Title with Entry Animation
            MyMontserratText(
                text: "orderEmpty",
                fontSize: w * 0.043,
                color: .black,
                fontWeight: .medium,
                textAlign: .center
            )
                .opacity(titleOpacity)
                .offset(y: titleYOffset)
                .onAppear {
                    // Title slides up and fades in after bag
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8)) {
                        titleOpacity = 1.0
                        titleYOffset = 0
                    }
                }

            // MARK: - Description with Entry Animation
            MyMontserratText(
                text: "msgOrderEmpty",
                fontSize: w * 0.0376,
                color: AppColors.secondaryText,
                fontWeight: .regular,
                textAlign: .center
            )
                .padding(.horizontal)
                .padding(.top, 5)
                .opacity(descriptionOpacity)
                .offset(y: descriptionYOffset)
                .onAppear {
                    // Description slides up and fades in after title
                    withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(1.1)) {
                        descriptionOpacity = 1.0
                        descriptionYOffset = 0
                    }
                }

            // MARK: - Call to Action Button with Entry & Press Animation
            Button(action: {
                print("Go to shopping tapped!")
                // Add your navigation logic here (e.g., dismiss or navigate)
                complationHandle?()
                // Trigger Haptic Feedback on button tap (iOS only)
                #if os(iOS)
                let impactMed = UIImpactFeedbackGenerator(style: .medium)
                impactMed.impactOccurred()
                #endif
            }) {
                Text("Start Shopping")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.vertical, 14)
                    .padding(.horizontal, 40)
                    .background(AppColors.primary)
                    .cornerRadius(30)
                    .shadow(radius: 5, x: 0, y: 5)
            }
            .buttonStyle(ShrinkButtonStyle()) // Applies the custom press effect
            .scaleEffect(buttonScale) // Entry scale effect
            .opacity(buttonOpacity) // Entry opacity effect
            .padding(.top, 20)
            .onAppear {
                // Button scales in and fades in after description
                withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(1.4)) {
                    buttonScale = 1.0
                    buttonOpacity = 1.0
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea()) // Ensures background covers full screen
        //.navigationTitle("My Cart") // Assumes it's embedded in a NavigationView
        .navigationBarTitleDisplayMode(.inline)
    }
}


#Preview {
    MyOrderView()
}
