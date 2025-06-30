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
        ZStack {
            ScrollView {
                VStack {
                    // Header
                    HeaderView(title: TextUtils.AuthKey.kCreateAccount)

                    VStack(alignment: .leading, spacing: 16) {

                        // Input Fields
                        VStack(spacing: 16) {
                       
                            
                            InputField(
                                icon: "imgUserName",
                                placeholder: TextUtils.AuthKey.kFullName,
                                fieldType: .fullName,
                                text: $viewModel.fullName,
                                validationMessage: $viewModel.validationMessage,
                                validationField: $viewModel.validationField
                            )
                               
                            PhoneNumberView(countryCode: $countryCode,
                                            fieldType: .phoneNumber,
                                            mobPhoneNumber:  $mobPhoneNumber,
                                            validationMessage:  $viewModel.validationMessage,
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
                                placeholder: TextUtils.AuthKey.kConfirmPassword,
                                fieldType: .password,
                                text: $viewModel.password,
                                isSecure: true,
                                validationMessage: $viewModel.validationMessage,
                                validationField: $viewModel.validationField
                            )
                            
                            InputField(
                                icon: "imgEmail",
                                placeholder: TextUtils.AuthKey.kConfirmPassword,
                                fieldType: .confirmPassword,
                                text: $viewModel.confirmPassword,
                                isSecure: true,
                                validationMessage: $viewModel.validationMessage,
                                validationField: $viewModel.validationField
                            )
                            
                            
                            TermsCheckboxView(agreed: $viewModel.agreed)
                           
                        }
                        .padding(.top, 10)

                        // Continue Button
                        CustomButton(
                            title: "Continue",
                            height: width * 0.16,
                            fontWeight: .bold
                        ) {
                            viewModel.countryCode = countryCode
                            viewModel.phoneNumber = mobPhoneNumber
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






struct PhoneNumberField: View {
    @State private var selectedCountry: String = "🇩🇪" // Germany flag emoji
    @State private var phoneNumber: String = ""

    var body: some View {
        HStack(spacing: 8) {
            // Country Flag with Dropdown Indicator
            Menu {
                Button("🇮🇳 India", action: { selectedCountry = "🇮🇳" })
                Button("🇺🇸 USA", action: { selectedCountry = "🇺🇸" })
                Button("🇩🇪 Germany", action: { selectedCountry = "🇩🇪" })
            } label: {
                HStack(spacing: 4) {
                    Text(selectedCountry)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 8)
            }

            Divider()
                .frame(height: 24)
                .background(Color.gray.opacity(0.5))

            // Phone Number TextField
            TextField("(308) 555-0121", text: $phoneNumber)
                .keyboardType(.phonePad)
                .padding(.vertical, 12)
        }
        .padding(.horizontal)
        .background(Color(.systemGray6))
        .cornerRadius(14)
        .padding(.horizontal)
    }
}



#Preview("NewSCreen") {
    CreateAccountView()
}


//#Preview ("OldScreen") {
//    createAccount()
//}
    
    
  
