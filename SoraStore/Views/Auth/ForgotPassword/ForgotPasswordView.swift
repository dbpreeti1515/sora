//
//  ForgotPasswordView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 12/06/25.
//

import SwiftUI

struct ForgotPasswordView: View {
    @State private var email: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        ZStack {
            Image("imgLoginBg")
                .resizable()
                .ignoresSafeArea()

            VStack(spacing: 20) {
                
                HeaderView(title: "Forgot Password")
                Spacer()

                MyMontserratText(text: "Enter your registered email address to reset your password.", color: .gray, textAlign: .center).font(.body) .padding(.horizontal)
                
                InputField(icon: "imgEmail", placeholder: TextUtils.AuthKey.kemail, text: $email)
                
                CustomButton(title: "Submit", fontWeight: .bold) {
                    
                }

                Spacer()
            }
            .padding()
            .alert(isPresented: $showAlert) {
                Alert(title: Text("Alert"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
            }
        }
    }
}


#Preview {
    ForgotPasswordView()
}
