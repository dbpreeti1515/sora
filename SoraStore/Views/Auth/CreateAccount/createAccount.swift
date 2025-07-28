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
                            Task {
                                await viewModel.createAccount { status in
                                    if status {
                                        router.setRoot(.mainApp)
                                    }
                                }
                            }
                        }
                        
                       

                        Spacer()
                    }
                    .padding()
                }
            }

        }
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
    
    
  
