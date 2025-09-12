//
//  createAccount.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 15/05/25.
//
import UIKit
import SwiftUI

struct CreateAccountView: View {

    let width = UIScreen.main.bounds.width
    @StateObject private var viewModel = CreateAccountViewModel()
    @StateObject private var loginViewModel = LoginViewModel()
    @StateObject private var authViewModel = AuthViewModel()
    
    @State private var showAlert = false
    @State private var countryCode: String = "+1" // Example country code (US)
    @State private var mobPhoneNumber: String = "" // Phone number bound to PhoneNumberView
    @StateObject private var viewModelLogin = LoginViewModel()
    @EnvironmentObject var router : AppRouter
    @State private var hasLoaded = false
    @State private var newLoader = false // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 0.8 // Controls the opacity of the entire
    var body: some View {
        VStack {
            HeaderView(title: TextUtils.AuthKey.kCreateAccount)
            ZStack{
                ScrollView {
                    VStack {
                        // Header
                        
                        VStack {
                            
                            // Input Fields
                            VStack(spacing: 12) {
                                
                                InputField(
                                    icon: "imgUserName",
                                    placeholder: TextUtils.AuthKey.kFullName,
                                    fieldType: .fullName,
                                    text: $viewModel.fullName,
                                    validationMessage: $viewModel.validationMessage,
                                    validationField: $viewModel.validationField
                                )
                                
                                
                                InputField(
                                    icon: "imgEmail",
                                    placeholder: TextUtils.AuthKey.kemail,
                                    fieldType: .email,
                                    text: $viewModel.email,
                                    keyboardType: .emailAddress,
                                    validationMessage: $viewModel.validationMessage,
                                    validationField: $viewModel.validationField
                                ).keyboardType(.emailAddress)
                                
                                InputField(
                                    icon: "imgEmail",
                                    placeholder: TextUtils.AuthKey.kPassword,
                                    fieldType: .password,
                                    text: $viewModel.password,
                                    isSecure: true,
                                    validationMessage: $viewModel.validationMessage,
                                    validationField: $viewModel.validationField
                                )
                                
                                
                                TermsAndConditionsViews()
                                    .padding(.bottom , 24)
                                
                            }
                            .padding(.top, 20)
                            
                            // Continue Button
                            CustomButton(
                                title: "Continue",
                                height: width * 0.16,
                                fontWeight: .bold
                            ) {
                                ValidationManager.shared.hideKeyboard()
                                //                            viewModel.countryCode = countryCode
                                //                            viewModel.phoneNumber = mobPhoneNumber
                                overlayOpacity = 0.8
                                newLoader = true
                                Task {
                                    await viewModel.createAccount { status in
                                        if status {
                                            router.setRoot(.mainApp)
                                        }
                                    }
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
                                    withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                                        overlayOpacity = 0.0 // Start the fade-out animation
                                    }

                                    // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
                                    // This duration should match or be slightly longer than the 'withAnimation' duration.
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                                        newLoader = false // Remove the loader entirely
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
                                Button {
                                    ValidationManager.shared.hideKeyboard()
                                    authViewModel.signInWithGoogle { firstName, lastName, email, socialId in
                                        Task {
//                                            overlayOpacity = 0.8
//                                            newLoader = true
                                            await loginViewModel.socialLogin(first_name: firstName ?? "", last_name: lastName ?? "", social_type: "google", social_id: socialId ?? "", user_email: email ?? "")
                                            
                                            if SessionManager.shared.isLoggedIn {
                                                router.setRoot(.mainApp)
                                            }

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
                            
                            
                            Spacer()
                        }
                        .padding()
                    }
                }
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
        .preferredColorScheme(.light)
        .onAppear(perform: {
            // Set up the delegate's completion handler to update this view's state
            if SessionManager.shared.isGuest {
            } else {
                Task {
                    await viewModelLogin.guestLogin()
                }
            }
            authViewModel.appleSignInDelegate.didCompleteSignIn = { success, userDetails, error in
                DispatchQueue.main.async {
                    if success, let details = userDetails {
                        Task {
                            await loginViewModel.socialLogin(first_name: details.fullName ?? "", last_name: "", social_type: "apple", social_id: details.userIdentifier, user_email: details.email ?? "")
                            
                            if SessionManager.shared.isLoggedIn {
                                router.setRoot(.mainApp)
                            }
                        }
                        
                    }
                }
            }
            print("View appeared. In a production app, checking for existing Sign In with Apple credentials here.")
        })
        .enableSwipeBack()
//        .onAppear {
//            viewModel.fullName = "Pramod tomar"
//            viewModel.phoneNumber = "882 790 4764"
//            viewModel.email = "pty1@gmail.com"
//            viewModel.password = "Pramod123@"
//            viewModel.confirmPassword = "Pramod123@"
//            viewModel.agreed = true
//            
//        }
        .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true).safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.clear
                  .frame(height: 0)
                  .background(Color.white)
        }
        
    }
}



struct TermsAndConditionsViews: View {
    @EnvironmentObject var router: AppRouter
    
    var body: some View {
     
        VStack(alignment: .leading, spacing: 0) {
            // First part of the text
            if LocalizationManager.shared.currentLanguage == "en" {
                HStack(spacing: 0)  {
                    Text("By clicking continue, you accept the ")
                        .font(TextStyle.small12.font)
                        .foregroundColor(AppColors.secondaryText)
                    
                    // Second part with "Terms & Conditions" as a tappable link
                    Text("Terms & Conditions")
                        .font(TextStyle.small12.font)
                        .underline()
                        .foregroundColor(AppColors.secondaryText)
                        .fontWeight(.bold)
                        .onTapGesture {
                            router.navigate(to: .termsAndcondationView(endPoints: APIConstants.Endpoints.termsAndConditions))
                        }
                    
                    // Third part of the text
                 
                }

                HStack(spacing: 0) {
                    Text(" and ")
                        .font(TextStyle.small12.font)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text("Privacy Policy.")
                        .underline()
                        .foregroundColor(AppColors.secondaryText)
                        .fontWeight(.bold)
                        .onTapGesture {
                            router.navigate(to:  .termsAndcondationView(endPoints: APIConstants.Endpoints.privacyPolicy))
                        }
                }
            } else {
                HStack(spacing: 0)  {
                    Text("CreateclickTandP")
                        .font(TextStyle.small12.font)
                        .foregroundColor(AppColors.secondaryText)
                    
                    // Second part with "Terms & Conditions" as a tappable link
                    Text("Terms  Conditions")
                        .font(TextStyle.small12.font)
                        .underline()
                        .foregroundColor(AppColors.secondaryText)
                        .fontWeight(.bold)
                        .onTapGesture {
                            router.navigate(to: .termsAndcondationView(endPoints: APIConstants.Endpoints.termsAndConditions))
                        }
                    
                    Text(" and ")
                        .font(TextStyle.small12.font)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text("Privacy Policy.")
                        .underline()
                        .foregroundColor(AppColors.secondaryText)
                        .fontWeight(.bold)
                        .onTapGesture {
                            router.navigate(to:  .termsAndcondationView(endPoints: APIConstants.Endpoints.privacyPolicy))
                        }
                 
                    Spacer()
                }
            }
    
            // Fourth part with "Privacy Policy" as a tappable link
       
        }
        
        .font(TextStyle.small12.font)
        .foregroundColor(AppColors.secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        //.padding(.horizontal, 10)
    }
}



#Preview("NewSCreen") {
    CreateAccountView()
}


//#Preview ("OldScreen") {
//    createAccount()
//}
    
    
  
