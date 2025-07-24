//
//  DeleteAccountView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 17/06/25.
//

import SwiftUI

struct DeleteAccountView: View {
    // Binding to control the visibility of the modal
    @Binding var isShowingDeleteConfirmation: Bool
    var w = UIScreen.main.bounds.size.width
    // Action to perform when "Delete account" is tapped
    var onDeleteAccount: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            // Dimmed background
            AppColors.presentViewColor.opacity(0.8)
                         .ignoresSafeArea() // Extends across safe areas
                         .onTapGesture {
                             // Optionally dismiss when tapping outside the modal
                             withAnimation {
                                 isShowingDeleteConfirmation = false
                             }
                         }
          //  Spacer() // Pushes the content to the bottom

            VStack(spacing: 20) {
                MyMontserratText(text: "deleteAccount", fontWeight: .bold)
                
                MyMontserratText(text: "msgDelete",fontSize: 14, color: .gray, fontWeight: .medium, textAlign: .center)

               
                // Cancel Button
                
                CustomButton(title: "Cancel" , height: w * 0.18 , fontWeight: .bold) {
                    withAnimation {
                        isShowingDeleteConfirmation = false // Dismiss the modal
                    }

                }

                // Delete Account Button
                // Delete account
                
                CustomButton(title: "deleteAccounts"  , titleColor: Color.red, backgroundColor: AppColors.buttonBgLightColor ,height: w * 0.18 , fontWeight: .bold) {
                    // Perform delete action
                    onDeleteAccount()
                    withAnimation {
                        isShowingDeleteConfirmation = false // Dismiss the modal after action
                    }
                }
               
                
            }
            .padding(.bottom,44)
            .padding(.top,20)
            .padding(.horizontal)
            .background(Color.white)
            .cornerRadius(25)

      
        }
        .edgesIgnoringSafeArea(.bottom)
     
        
    }
}

