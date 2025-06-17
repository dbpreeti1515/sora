//
//  ForgotPasswordView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject var router : AppRouter
    @StateObject private var viewModel = ForgotPasswordViewModel()

    var body: some View {
        ZStack {
            Image("imgLoginBg")
                .resizable()
                .ignoresSafeArea()

            VStack(spacing: 20) {
                
                HeaderView(title: "Forgot Password")
                Spacer()

                MyMontserratText(text: "Enter your registered email address to reset your password.", color: .gray, textAlign: .center).font(.body) .padding(.horizontal)
                
                InputField(icon: "imgEmail", placeholder: TextUtils.AuthKey.kemail, text: $viewModel.email)
                
                CustomButton(title: "Submit", fontWeight: .bold) {
                    Task {
                        await viewModel.forgetPassword()
                        
                        if viewModel.responseForgetPassword?.status ?? false {
                            router.navigate(to: .otpVerification(email:  viewModel.email))
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
            .alert(isPresented: $viewModel.showAlert) {
                Alert(title: Text(TextUtils.kNotice), message: Text(viewModel.errorMessage), dismissButton: .default(Text("OK")))
            }
            if viewModel.isLoading {
                LoaderView()
            }
        }
        .onAppear {
            viewModel.email = "dbpramodtomar@gmail.com"
        }
        .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true).safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                Color.clear
                  .frame(height: 0)
                  .background(Color.white)
        }
    }
}


#Preview {
    ForgotPasswordView()
}
