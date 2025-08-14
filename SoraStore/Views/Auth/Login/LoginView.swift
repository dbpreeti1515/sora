//
//  LoginView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//


import SwiftUI
import AuthenticationServices
import FirebaseMessaging

struct LoginView: View {
    
    @EnvironmentObject var router: AppRouter
    let width = UIScreen.main.bounds.width
    @StateObject private var viewModel = LoginViewModel()
    @StateObject var authViewModel = AuthViewModel()
    @State private var showAlert = false // You can use this for a native SwiftUI alert if needed
    @State private var email: String = ""
    @State private var password: String = ""
    // @State private var fcmToken: String = ""
    @State private var hasLoaded = false
    @State private var newLoader = false // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 0.8 // Controls the opacity of the entire
    @StateObject var localizationManager = LocalizationManager.shared
    // SnackBarManager is external, so no @StateObject here, just call it directly.
    
    var body: some View {
        ZStack {
            Image("imgLoginBg")
                .resizable()
                .ignoresSafeArea() // Background image should ignore all safe areas
            
            
            // --- Key Fix: Wrap content in ScrollView ---
            // Allows content to scroll
            
            ZStack{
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
                                keyboardType: .emailAddress,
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
                                    MyMontserratText(text: "LoginForgetPassword",fontSize: width * 0.032, color: AppColors.primary, fontWeight: .bold)
                                }
                                Spacer()
                            }
                            .padding(.bottom, 8)
                            
                            CustomButton(title: TextUtils.AuthKey.kSignin, height: width * 0.16, fontWeight: .bold) {
                                ValidationManager.shared.hideKeyboard()
                                Task {
//                                    overlayOpacity = 0.8
//                                    newLoader = true
                                    await viewModel.login(email: email, password: password) { status in
                                        if status {
                                            SnackBarManager.shared.show(
                                                title: "loginSuccessfulTitle",
                                                message: viewModel.errorMessage, // Or a generic success message
                                                type: .success
                                            )
                                            router.setRoot(.mainApp)
                                        } else {
                                            SnackBarManager.shared.show(
                                                title: "loginFailed",
                                                message: viewModel.errorMessage,
                                                type: .warning
                                            )
                                        }
                                    }
                                    
//                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
//                                        withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
//                                            overlayOpacity = 0.0 // Start the fade-out animation
//                                        }
//
//                                        // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
//                                        // This duration should match or be slightly longer than the 'withAnimation' duration.
//                                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
//                                            newLoader = false // Remove the loader entirely
//                                        }
//                                    }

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
                                Button {
                                    ValidationManager.shared.hideKeyboard()
                                    authViewModel.signInWithGoogle { firstName, lastName, email, socialId in
                                        Task {
//                                            overlayOpacity = 0.8
//                                            newLoader = true
                                            await viewModel.socialLogin(first_name: firstName ?? "", last_name: lastName ?? "", social_type: "google", social_id: socialId ?? "", user_email: email ?? "")
                                            
                                            if SessionManager.shared.isLoggedIn {
                                                router.setRoot(.mainApp)
                                            }
                                            
//                                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
//                                                withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
//                                                    overlayOpacity = 0.0 // Start the fade-out animation
//                                                }
//
//                                                // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
//                                                // This duration should match or be slightly longer than the 'withAnimation' duration.
//                                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
//                                                    newLoader = false // Remove the loader entirely
//                                                }
//                                            }

                                        }
                                    }
                                } label: {
                                    Image("imgGo")
                                        .resizable()
                                        .frame(width: width * 0.19,height: width * 0.128)
                                }
                                
                                
                                
                                //                            Image("imgFb")
                                //                                .resizable()
                                //                                .frame(width: width * 0.19,height: width * 0.128)
                                
                                Button {
                                    ValidationManager.shared.hideKeyboard()
                                    authViewModel.initiateAppleSignIn()
                                    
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
//                if newLoader {
//                    Color.white
////                        .ignoresSafeArea()
//                        .opacity(overlayOpacity) // Apply opacity to the entire overlay
//                        .overlay(
//                            VStack {
//                                LottieView1("loading_animation")
//                                    .frame(width: 180, height: 180) .transition(.opacity) // This transition applies when 'newLoader' changes
//                                   
//                            }
//                        )
//                        .transition(.opacity) // This transition applies when 'newLoader' changes
//                        .zIndex(1)
//                }

            }
        }
        .enableSwipeBack()
        .preferredColorScheme(.light)
        .onAppear(perform: {
           // email = "pty1@gmail.com"
           // password = "Pramod@123"
     
            Messaging.messaging().token { token, error in
                if let token = token {
                    SessionManager.shared.deviceToken = token
                    print("Manual FCM token request success: \(token)")
                } else if let error = error {
                    print("Manual FCM token request failed: \(error.localizedDescription)")
                    
                }
            }
            // Set up the delegate's completion handler to update this view's state
            authViewModel.appleSignInDelegate.didCompleteSignIn = { success, userDetails, error in
                DispatchQueue.main.async {
                    if success, let details = userDetails {
                        Task {
                            await viewModel.socialLogin(first_name: details.fullName ?? "", last_name: "", social_type: "apple", social_id: details.userIdentifier, user_email: details.email ?? "")
                            
                            if SessionManager.shared.isLoggedIn {
                                router.setRoot(.mainApp)
                            }
                        }
                        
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
    
    // Function to hide the keyboard
     
}



struct SignInTitleView: View {
    let width = UIScreen.main.bounds.width
    var body: some View {
        HStack(alignment: .top,spacing: 0) {
            MyMontserratText(text:"loginSubTitle", fontSize: width * 0.043, color: AppColors.primary , fontWeight: .medium)
            Spacer()
        }
    }
}


#Preview {
    LoginView()
}
