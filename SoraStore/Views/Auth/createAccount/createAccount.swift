//
//  createAccount.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 15/05/25.
//
import UIKit
import SwiftUI

struct CreateAccountView: View {
//    @State private var fullName: String = ""
//    @State private var email: String = ""
//    @State private var phoneNumber: String = ""
//    @State private var password: String = ""
//    @State private var confirmPassword: String = ""
//    @State private var countryCode: String = "+49" // Default to Germany
    let width = UIScreen.main.bounds.width
    @StateObject private var viewModel = CreateAccountViewModel()
    @State private var showAlert = false
    @State private var countryCode: String = "+1" // Example country code (US)
    @State private var mobPhoneNumber: String = "" // Phone number bound to PhoneNumberView
    @EnvironmentObject var router : AppRouter
    
    var body: some View {
        VStack {
            HeaderView(title: TextUtils.AuthKey.kCreateAccount)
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
                            viewModel.countryCode = countryCode
                            viewModel.phoneNumber = mobPhoneNumber
                            Task {
                                router.setRoot(.mainApp)
                            }
                        }
                        
                       

                        Spacer()
                    }
                    .padding()
                }
            }

        }

          
        
//        .alert(TextUtils.kNotice, isPresented: $showAlert, actions: {
//            Button("OK", role: .cancel) {
//                viewModel.errorMessage = ""
//                showAlert = false
//            }
//        }, message: {
//            Text(viewModel.errorMessage)
//        })
        .onChange(of: viewModel.errorMessage) {
            if !viewModel.errorMessage.isEmpty {
                showAlert = true
            }
        }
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
        HStack(alignment: .top, spacing: 0) {
            // First part of the text
            Text("By clicking continue, you accept the ")
                .font(TextStyle.small12.font)
                .foregroundColor(AppColors.secondaryText)
            
            // Second part with "Terms & Conditions" as a tappable link
            Text("Terms  Conditions")
                .font(TextStyle.small12.font)
                .underline()
                .foregroundColor(AppColors.secondaryText)
                .onTapGesture {
                    router.navigate(to: .termsAndcondationView)
                }
            
            // Third part of the text
            Text(" and ")
                .font(TextStyle.small12.font)
                .foregroundColor(AppColors.secondaryText)
            
            // Fourth part with "Privacy Policy" as a tappable link
            Text("Privacy Policy")
                .underline()
                .foregroundColor(AppColors.secondaryText)
                .onTapGesture {
                    router.navigate(to: .privacyPolicyView)
                }
        }
        
        .font(TextStyle.small12.font)
        .foregroundColor(AppColors.secondaryText)
        .fixedSize(horizontal: false, vertical: true)
        //.padding(.horizontal, 10)
    }
}

// MARK: - TermsAndConditionsViews
struct TermsAndConditionsViewsMakr: View {
    @EnvironmentObject var router: AppRouter

    var body: some View {
        // Use an HStack to arrange the text components.
        // .fixedSize(horizontal: false, vertical: true) on the HStack
        // will allow its content to wrap across multiple lines if needed.
        HStack(alignment: .top, spacing: 0) { // Use spacing: 0 as spaces are handled by Text
            Text("By clicking continue, you accept the ")
                .font(TextStyle.small12.font)
     
                .foregroundColor(AppColors.secondaryText)

            Button {
                router.navigate(to: .termsAndcondationView)
            } label: {
                Text("Terms & Conditions")
                    .font(TextStyle.small12.font)
                    .underline()
                    .foregroundColor(AppColors.secondaryText)
                     // Use linkColor for clickable text
            }
            .buttonStyle(.plain) // Important: Prevents default button styling (e.g., background, padding)

            Text(" and ")
                .font(TextStyle.small12.font)
                .foregroundColor(AppColors.secondaryText)

            Button {
                router.navigate(to: .privacyPolicyView)
            } label: {
                Text("Privacy Policy")
                    .font(TextStyle.small12.font)
                    .underline()
                    .foregroundColor(AppColors.secondaryText) // Use linkColor for clickable text
            }
            .buttonStyle(.plain) // Important: Prevents default button styling
        }
        .fixedSize(horizontal: false, vertical: true) // Allow the HStack content to wrap vertically
        .multilineTextAlignment(.leading) // Ensure wrapped lines align to the left
        .padding(.horizontal, 10) // Apply horizontal padding to the entire block
    }
}



#Preview("NewScreen") {
    CreateAccountView()
}


//#Preview ("OldScreen") {
//    createAccount()
//}
    
    
  
