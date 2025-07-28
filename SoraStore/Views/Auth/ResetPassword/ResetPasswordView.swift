//
//  ResetPasswordView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 17/06/25.
//

import SwiftUI

struct ResetPasswordView: View {
    // State variable to hold the user's email (simulated, in real app often passed from previous screen or deep link)
     var email: String? // Pre-filled for demonstration
    // State variables for new password and confirmation
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""

    
    @EnvironmentObject var router : AppRouter
    @StateObject private var viewModel = ForgotPasswordViewModel()

    var body: some View {
      
        VStack {
            HeaderView(title: "newPassword")
            
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                        Spacer(minLength: 2)
                        InputField(
                            icon: "imgEmail",
                            placeholder: TextUtils.AuthKey.kNewPassword,
                            fieldType: .password,
                            text: $newPassword,
                            isSecure: true,
                            validationMessage: $viewModel.validationMessage,
                            validationField: $viewModel.validationField
                        )
                        
                        InputField(
                            icon: "imgEmail",
                            placeholder: TextUtils.AuthKey.kConfirmPassword,
                            fieldType: .confirmPassword,
                            text: $confirmPassword,
                            isSecure: true,
                            validationMessage: $viewModel.validationMessage,
                            validationField: $viewModel.validationField
                        )
                    }
                    
                    // Set New Password Button
                    CustomButton(title: "changePassword", fontWeight: .bold) {
                        ValidationManager.shared.hideKeyboard()
                        setNewPassword()
                    }
                    
               
                    
                    Spacer()
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 20)
             }
        }
        .enableSwipeBack()
         .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true).safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                    Color.clear
                      .frame(height: 0)
                      .background(Color.white)
            }
        
    }

    // MARK: - Helper Functions

    // Function to simulate setting a new password
    func setNewPassword() { // Function name updated
        viewModel.email = email ?? ""
        Task {
            await viewModel.resetPassword(password: newPassword, newPassword: confirmPassword)
            
            if viewModel.responseForgetPassword?.status ?? false {
                router.navigateToRootOfCurrentFlow()
            }
        }
        
      
    }
}

// MARK: - Preview Provider
struct ResetPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ResetPasswordView()
    }
}
