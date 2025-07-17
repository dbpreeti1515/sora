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
                MyMontserratText(text: "Delete your account?", fontWeight: .bold)
                
                MyMontserratText(text: "Deleting your account will erase all your data, including orders and preferences.",fontSize: 14, color: .gray, fontWeight: .medium, textAlign: .center)

               
                // Cancel Button
                
                CustomButton(title: "Cancel" , height: w * 0.18 , fontWeight: .bold) {
                    withAnimation {
                        isShowingDeleteConfirmation = false // Dismiss the modal
                    }

                }

                // Delete Account Button
                // Delete account
                
                CustomButton(title: "Delete account"  , titleColor: Color.red, backgroundColor: AppColors.buttonBgLightColor ,height: w * 0.18 , fontWeight: .bold) {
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


// MARK: - Preview Provider
struct DeleteAccountView_Previews: PreviewProvider {
    static var previews: some View {
        // Example of how to use it in a parent view
        @State var showModal = true
        VStack {
            Text("Main Content Here")
            Spacer()
            Button("Show Delete Confirmation") {
                showModal.toggle()
            }
        }
        .sheet(isPresented: $showModal) {
            DeleteAccountView(isShowingDeleteConfirmation: $showModal) {
                print("Delete account action performed!")
                // You would put your actual account deletion logic here
            }
        }
        // If you want to see the modal directly in the preview, without the sheet behavior
        // Just uncomment the line below and comment out the VStack and .sheet above
        // DeleteAccountView(isShowingDeleteConfirmation: .constant(true)) {
        //     print("Delete account action performed!")
        // }
    }
}
