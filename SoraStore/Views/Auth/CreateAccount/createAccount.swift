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
                            InputField(icon: "imgUserName", placeholder: TextUtils.AuthKey.kFullName, text: $viewModel.fullName)
                               
                            PhoneNumberView(countryCode: $countryCode, mobPhoneNumber:  $mobPhoneNumber)
                            
                            InputField(icon: "imgEmail", placeholder: TextUtils.AuthKey.kemail, text: $viewModel.email).keyboardType(.emailAddress)
                            
                            InputField(icon: "imgEmail", placeholder: TextUtils.AuthKey.kPassword, text:  $viewModel.password,isSecure: true)
                            InputField(icon: "imgEmail", placeholder: TextUtils.AuthKey.kConfirmPassword, text: $viewModel.confirmPassword,isSecure: true)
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
            
            if viewModel.isLoading {
                LoaderView(loadingText: "Loading...")
            }
        }
        
        .alert(TextUtils.kNotice, isPresented: $showAlert, actions: {
            Button("OK", role: .cancel) {
                viewModel.errorMessage = ""
                showAlert = false
            }
        }, message: {
            Text(viewModel.errorMessage)
        })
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


// MARK: - InputField View
struct InputField: View {
    var icon: String
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var fontSize: CGFloat = 16
    let width = UIScreen.main.bounds.width

    @State private var isPasswordVisible = false

    var body: some View {
        HStack {
            Group {
                if isSecure && !isPasswordVisible {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .font(.custom("Montserrat", size: width * 0.04))
            .fontWeight(.medium)
            .padding()

            if isSecure {
                Button(action: {
                    isPasswordVisible.toggle()
                }) {
                    Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                        .foregroundColor(AppColors.primary)
                }
                .padding(.trailing, 12)
            } else {
                Image(icon)
                    .foregroundColor(AppColors.primary)
                    .scaledToFit()
                    .frame(width: width * 0.054, height: width * 0.054)
                    .padding(.trailing, 12)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.secondary, lineWidth: text.isEmpty ? 0 : 1 )
        )
        .animation(.easeInOut(duration: 0.2), value: text)
        .background(AppColors.textFieldBgColor)
        .frame(height: width * 0.16)
        .cornerRadius(20)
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
    
    
  
