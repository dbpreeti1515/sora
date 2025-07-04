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
    

            VStack(spacing: 20) {
                
                HeaderView(title: "Forgot Password")
                
                GeometryReader { geometry in
                    ScrollView {
                        VStack (spacing: 24) {
                            VStack(alignment: .leading, spacing: 12) {
                                InputField(
                                    icon: "imgEmail",
                                    placeholder: TextUtils.AuthKey.kemail,
                                    fieldType: .email,
                                    text: $viewModel.email,
                                    validationMessage: $viewModel.validationMessage,
                                    validationField: $viewModel.validationField
                                )
                           
                                MyMontserratText(text: "We will send an OTP to your email to reset your password.",
                                                 fontSize:geometry.size.width * 0.032,
                                                 color: AppColors.secondaryText)
                            }
                            
                            CustomButton(title: "Send OTP", fontWeight: .bold) {
                                Task {
                                    router.navigate(to: .otpVerification(email:  viewModel.email))
                                }
                            }
                        } .padding(.horizontal , 20)
                    }
                }
          

          
                
                Spacer()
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
