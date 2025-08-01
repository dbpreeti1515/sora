//
//  NotificationEmptyStateView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 02/07/25.
//

import SwiftUI
import AVFoundation
import AudioToolbox
// MARK: - Main FavoriteEmptyStateView
struct NotificationEmptyStateView: View {
    // Assuming you have an AppRouter or similar for navigation
    @State private var shake = false
    @State private var timer: Timer?
    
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
                                .rotationEffect(.degrees(shake ? -15 : 15))
                                  .animation(Animation.easeInOut(duration: 0.2).repeatForever(autoreverses: true), value: shake)
                                  .onAppear {
                                      shake = true
                                      AudioServicesPlaySystemSound(1003)
                                  }
                                
                                .background(AppColors.buttonBgLightColor)
                            //.clipShape(Circle())
                        }
                        
                        VStack(spacing: 12) {
                            MyMontserratText(text: "notificationEmpty",fontSize: w *  0.043, color: .black, fontWeight: .medium, textAlign: .center)
                            
                            MyMontserratText(text: "msgNotificationEmpty",fontSize: w * 0.0376, color: AppColors.secondaryText, fontWeight: .regular, textAlign: .center)
                        }.padding(.horizontal, 20)
                        
                    }
                    
                    Spacer() // Pushes content to the center vertically
                    
                }
    }
    
    func startRepeatingSystemSound() {
          stopRepeatingSystemSound() // Ensure no duplicate timers
          timer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { _ in
              AudioServicesPlaySystemSound(1001)
          }
      }

      func stopRepeatingSystemSound() {
          timer?.invalidate()
          timer = nil
      }
}

// MARK: - Previews
struct NotificationEmptyStateView_Previews: PreviewProvider {
    static var previews: some View {
        // Provide a dummy AppRouter if you're using it, or remove .environmentObject
        NotificationEmptyStateView()
         
    }
}
