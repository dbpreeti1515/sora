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
          // Allows content to scroll
                VStack {
                    HeaderView(title: "Sign in") // Assuming HeaderView is outside the main scrollable area or properly sized
                    ScrollView(.vertical, showsIndicators: false) {                       // If HeaderView should scroll with content, keep it inside this VStack.
                        Spacer(minLength: width * 0.13)
                      SignInTitleView()

                    VStack {
                        InputField(
                            icon: "imgEmail",
                            placeholder: TextUtils.AuthKey.kemail,
                            fieldType: .email,
                            text: $email,
                            validationMessage: $viewModel.validationMessage,
                            validationField: $viewModel.validationField
                        )
                        .padding(.bottom, 12) // Small padding between fields

                        InputField(
                            icon: "", // Assuming empty string for icon means no icon for password
                            placeholder: TextUtils.AuthKey.kPassword,
                            fieldType: .password,
                            text: $password,
                            isSecure: true,
                            validationMessage: $viewModel.validationMessage,
                            validationField: $viewModel.validationField
                        )
                        .padding(.bottom, 12)

                        HStack {
                            
                            Button {
                                router.navigate(to: .forgetPassword)
                            } label: {
                                MyMontserratText(text: "Forget Password?",fontSize: width * 0.032, color: AppColors.primary, fontWeight: .bold)
                            }
                            Spacer()
                        }
                        .padding(.bottom, 8)

                        CustomButton(title: TextUtils.AuthKey.kSignin, height: width * 0.16, fontWeight: .bold) {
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
                                .frame(width: width * 0.34)
                            MyMontserratText(text: "OR", fontSize: width * 0.032, color: AppColors.secondaryText, fontWeight: .regular)
                            Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                                .frame(width: width * 0.34)
                        }
                        .padding(.vertical)

                        // Social Icons
                        HStack(spacing: width * 0.028) {
                            Image("imgGo")
                                .resizable()
                                .frame(width: width * 0.19,height: width * 0.128)
                            
                            Image("imgFb")
                                .resizable()
                                .frame(width: width * 0.19,height: width * 0.128)
                            Button {
                               
                            } label: {
                                Image("imgApp")
                                    .resizable()
                                    .frame(width: width * 0.19,height: width * 0.128)
                            }
                        }
                        .frame(height: width * 0.128)
                      //  .padding(.bottom, 10) // Add some space below social icons

                        // Register Option
                        HStack {
                            MyMontserratText(text: TextUtils.AuthKey.kDonthave, fontSize: width * 0.038, color: .black, fontWeight: .regular)
                            Button(action: {
                                router.navigate(to: .signup)
                            }) {
                                MyMontserratText(text: TextUtils.AuthKey.kRegisterNow, fontSize: width * 0.038, color: AppColors.primary, fontWeight: .bold)
                            }
                        }
                        .padding(.top, 16)
                    }
                   
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 20)

            }
            .ignoresSafeArea(.keyboard, edges: .bottom) // Make the scroll view extend under the keyboard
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
        HStack(alignment: .top,spacing: 0) {
            MyMontserratText(text:"Login by your Email", fontSize: width * 0.043, color: AppColors.primary , fontWeight: .medium)
            Spacer()
        }
    }
}


#Preview {
    LoginView()
}
