//
//  LogoutView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 17/06/25.
//

import SwiftUI


struct LogoutView: View {
    // Binding to control the visibility of the modal
    @Binding var isShowingDeleteConfirmation: Bool
    var w = UIScreen.main.bounds.size.width
    // Action to perform when "Delete account" is tapped
    var onDeleteAccount: () -> Void

    var body: some View {
        VStack {
            Spacer() // Pushes the content to the bottom

            VStack(spacing: 20) {
                MyMontserratText(text: "Log Out?", fontWeight: .bold)
                
                MyMontserratText(text: "Are you sure you want to log out from your account?",fontSize: 14, color: .gray, fontWeight: .medium, textAlign: .center)
               
                // Yes
                
                CustomButton(title: "Yes"  , titleColor: Color.red, backgroundColor: AppColors.buttonBgLightColor ,height: w * 0.18 , fontWeight: .bold) {
                    // Perform delete action
                    
                    withAnimation {
                        isShowingDeleteConfirmation = false // Dismiss the modal after action
                    }
                    return onDeleteAccount()
                }
                .padding(.horizontal)
                
                // No
                
                CustomButton(title: "No" , height: w * 0.18 , fontWeight: .bold) {
                    withAnimation {
                        isShowingDeleteConfirmation = false // Dismiss the modal
                    }

                } .padding(.horizontal)
                
            }
        }
          .presentationDetents([.fraction(0.4)]) // iOS 16+ sheet height control
          .background(Color.white)
          .cornerRadius(25)
          .padding()
    }
}
