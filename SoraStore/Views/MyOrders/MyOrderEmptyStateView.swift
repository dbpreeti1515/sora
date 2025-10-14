
//
//  NotificationEmptyStateView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 02/07/25.
//

import SwiftUI

// MARK: - Main FavoriteEmptyStateView
struct MyOrderEmptyStateView: View {
    // Assuming you have an AppRouter or similar for navigation

    var w = UIScreen.main.bounds.size.width
    var body: some View {
        NavigationView {
            VStack {
                VStack {
                    HeaderView(title: "My Order")
                    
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
                            MyMontserratText(text: "You don't have any orders yet",fontSize: w *  0.043, color: .black, fontWeight: .medium, textAlign: .center)
                            
                            MyMontserratText(text: "Looking for some great deals? Start your shopping journey with us today",fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
                        }.padding(.horizontal, 20)
                        
                    }
                    
                    Spacer() // Pushes content to the center vertically
                    
                }
            }
        }
            .navigationBarHidden(true) // Hide the default NavigationView bar
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white.ignoresSafeArea()) // White background for the entire screen
       
    }
}

// MARK: - Previews
struct MyOrderEmptyStateView_Previews: PreviewProvider {
    static var previews: some View {
        // Provide a dummy AppRouter if you're using it, or remove .environmentObject
        MyOrderEmptyStateView()
         
    }
}
