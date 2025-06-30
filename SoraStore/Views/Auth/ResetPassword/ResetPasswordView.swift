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
      
            ZStack {
                ZStack {
                    Image("imgLoginBg")
                        .resizable()
                        .ignoresSafeArea()
                    VStack(spacing: 25) {
                        
                        HeaderView(title: "Set New Password")
                    

                        Text("Please enter and confirm your new password for your account.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)

                        // Email Display Field (read-only for confirmation)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Account Email")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            Text(email ?? "") // Displaying the email on screen
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.systemGray6)) // Light gray background
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal, 25)

                        // New Password Input Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("New Password")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            InputField(
                                icon: "imgEmail",
                                placeholder: TextUtils.AuthKey.kConfirmPassword,
                                fieldType: .password,
                                text: $newPassword,
                                isSecure: true,
                                validationMessage: $viewModel.validationMessage,
                                validationField: $viewModel.validationField
                            )
                            
                        
                        }
                        .padding(.horizontal, 25)

                        // Confirm Password Input Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Confirm Password")
                                .font(.caption)
                                .foregroundColor(.secondary)
                          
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
                        .padding(.horizontal, 25)

                        // Set New Password Button
                        Button(action: setNewPassword) { // Action updated
                            Text("Set New Password")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(AppColors.primary)
                        .cornerRadius(10)
                        .padding(.horizontal, 25)
                        // Disable button if passwords don't match, are empty, or loading
                      //  .disabled(newPassword.isEmpty || confirmPassword.isEmpty || newPassword != confirmPassword || viewModel.showAlert)

                        Spacer()
                    }
                }
            }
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
