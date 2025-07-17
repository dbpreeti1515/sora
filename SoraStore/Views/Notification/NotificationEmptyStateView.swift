//
//  NotificationEmptyStateView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 02/07/25.
//

import SwiftUI

// MARK: - Main FavoriteEmptyStateView
struct NotificationEmptyStateView: View {
    // Assuming you have an AppRouter or similar for navigation

    var w = UIScreen.main.bounds.size.width
    var body: some View {
                VStack {
                    VStack(spacing: 16) {
                        
                        ZStack {
                            Circle()
                                .fill(AppColors.buttonBgLightColor)
                                .frame(width: w * 0.171, height: w * 0.171)
                            Image("imgNotification")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.094, height: w * 0.094)
                                .background(AppColors.buttonBgLightColor)
                            //.clipShape(Circle())
                        }
                        
                        VStack(spacing: 12) {
                            MyMontserratText(text: "You haven't received any alerts yet",fontSize: w *  0.043, color: .black, fontWeight: .medium, textAlign: .center)
                            
                            MyMontserratText(text: "Stay updated on the best offers!",fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
                        }.padding(.horizontal, 20)
                        
                    }
                    
                    Spacer() // Pushes content to the center vertically
                    
                }
    }
}

// MARK: - Previews
struct NotificationEmptyStateView_Previews: PreviewProvider {
    static var previews: some View {
        // Provide a dummy AppRouter if you're using it, or remove .environmentObject
        NotificationEmptyStateView()
         
    }
}
