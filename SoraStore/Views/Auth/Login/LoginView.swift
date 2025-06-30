//
//  LoginView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//


import SwiftUI
import AuthenticationServices

struct LoginView: View {

    @EnvironmentObject var router: AppRouter
    let width = UIScreen.main.bounds.width
    @StateObject private var viewModel = LoginViewModel()
    @State private var showAlert = false // You can use this for a native SwiftUI alert if needed
    @State private var email: String = ""
    @State private var password: String = ""
    
    @StateObject var localizationManager = LocalizationManager.shared
    // SnackBarManager is external, so no @StateObject here, just call it directly.

    var body: some View {
        ZStack {
            Image("imgLoginBg")
                .resizable()
                .ignoresSafeArea() // Background image should ignore all safe areas

            // --- Key Fix: Wrap content in ScrollView ---
            ScrollView(.vertical, showsIndicators: false) { // Allows content to scroll
                VStack(alignment: .leading) {
                    HeaderView(title: "") // Assuming HeaderView is outside the main scrollable area or properly sized
                                          // If HeaderView should scroll with content, keep it inside this VStack.
                    
                    SignInTitleView()
                        .padding(.bottom, 20) // Add some space below the title

                    // Main content block for login fields and buttons
                    VStack {
                        InputField(
                            icon: "imgEmail",
                            placeholder: TextUtils.AuthKey.kemail,
                            fieldType: .email,
                            text: $email,
                            validationMessage: $viewModel.validationMessage,
                            validationField: $viewModel.validationField
                        )
                        .padding(.bottom, 10) // Small padding between fields

                        InputField(
                            icon: "", // Assuming empty string for icon means no icon for password
                            placeholder: TextUtils.AuthKey.kPassword,
                            fieldType: .password,
                            text: $password,
                            isSecure: true,
                            validationMessage: $viewModel.validationMessage,
                            validationField: $viewModel.validationField
                        )
                        .padding(.bottom, 10)

                        HStack {
                            Spacer()
                            Button {
                                router.navigate(to: .forgetPassword)
                            } label: {
                                MyMontserratText(text: "Forget Password?", fontSize: width * 0.04, color: .black, fontWeight: .regular)
                            }
                        }
                        .padding(.bottom, 8)

                        CustomButton(title: TextUtils.AuthKey.kLogin, height: width * 0.16, fontWeight: .bold) {
                            Task {
                                await viewModel.login(email: email, password: password) { status in
                                    if status {
                                        SnackBarManager.shared.show(
                                            title: "Login Successful",
                                            message: viewModel.errorMessage, // Or a generic success message
                                            type: .success
                                        )
                                        router.setRoot(.mainApp)
                                    } else {
                                        SnackBarManager.shared.show(
                                            title: "Login Failed",
                                            message: viewModel.errorMessage,
                                            type: .warning
                                        )
                                    }
                                }
                            }
                        }

                        // OR Section
                        HStack {
                            Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                            MyMontserratText(text: "OR", fontSize: width * 0.046, color: .black, fontWeight: .medium)
                            Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                        }
                        .padding(.vertical)

                        // Social Icons
                        HStack(spacing: width * 0.028) {
                            Image("imgGo")
                            Image("imgFb")
                            Button {
                                viewModel.initiateAppleSignIn()
                            } label: {
                                Image("imgApp")
                            }
                        }
                        .frame(height: width * 0.12)
                        .padding(.bottom, 10) // Add some space below social icons

                        // Register Option
                        HStack {
                            MyMontserratText(text: TextUtils.AuthKey.kDonthave, fontSize: width * 0.04, color: .black, fontWeight: .regular)
                            Button(action: {
                                router.navigate(to: .signup)
                            }) {
                                MyMontserratText(text: TextUtils.AuthKey.kRegisterNow, fontSize: width * 0.046, color: AppColors.primary, fontWeight: .bold)
                            }
                        }
                        .padding(.top, 16)
                    }
                    .padding(.horizontal, 20) // Apply horizontal padding to the content within the scroll view
                    .padding(.bottom, 20) // Ensure there's space at the bottom for content to scroll above the keyboard
                }
                // .frame(maxWidth: .infinity, minHeight: UIScreen.main.bounds.height) // Optional: Make scroll view content fill height
            }
            .ignoresSafeArea(.keyboard, edges: .bottom) // Make the scroll view extend under the keyboard
                                                         // The keyboard will then push up the *scrollable content*.
                                                         // This is crucial for SwiftUI to correctly adjust the safe area for scrolling.
        }
        .onAppear(perform: {
//            email = "Pramodb@gmail.com" // Pre-fill for testing
//            password = "Pramod@123"     // Pre-fill for testing
            localizationManager.changeLanguage(to: "en")
            // Set up the delegate's completion handler to update this view's state
            viewModel.appleSignInDelegate.didCompleteSignIn = { success, userDetails, error in
                           DispatchQueue.main.async {
                               if success, let details = userDetails {
//                                   self.isAuthenticated = true
//                                   self.userName = details.fullName
//                                   self.userEmail = details.email
//                                   self.userIdentifier = details.userIdentifier
//                                   self.authenticationError = nil
                               } else {
//                                   self.isAuthenticated = false
//                                   self.userName = nil
//                                   self.userEmail = nil
//                                   self.userIdentifier = nil
//                                   self.authenticationError = error?.localizedDescription ?? "Authentication failed."
                               }
                           }
                       }
                       print("View appeared. In a production app, checking for existing Sign In with Apple credentials here.")
        })
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        // safeAreaInset is generally for custom bars at the edges, less common for keyboard handling.
        // The .ignoresSafeArea(.keyboard, edges: .bottom) on the ScrollView is the primary fix.
    }
}



struct SignInTitleView: View {
    let width = UIScreen.main.bounds.width
    var body: some View {
        VStack(alignment: .leading,spacing: 0) {
            HStack {
                
                MyMontserratText(text:TextUtils.AuthKey.kSignin, fontSize: width * 0.099, color: AppColors.primary , fontWeight: .bold)
                
                MyMontserratText(text:TextUtils.AuthKey.ktoyour, fontSize: width * 0.099, color: .black , fontWeight: .regular)
                   
       
            }
            MyMontserratText(text:TextUtils.AuthKey.kAccount, fontSize: width * 0.099, color: .black , fontWeight: .regular)
            
            MyMontserratText(text:TextUtils.AuthKey.kLoginWith, fontSize: width * 0.045, color: .gray , fontWeight: .regular)
                     
        }
        .multilineTextAlignment(.leading)
        .padding(.leading,8)
        .padding(.bottom, 24)
    }
}

#Preview {
    LoginView()
}
