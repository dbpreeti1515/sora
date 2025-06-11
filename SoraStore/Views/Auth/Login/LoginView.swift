//
//  LoginView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//


import SwiftUI

struct LoginView: View {
    @State private var phoneNumber: String = ""
    @State private var countryCode: String = "+49" // Example: Germany
    let width = UIScreen.main.bounds.width
    @EnvironmentObject var router: AppRouter

    var body: some View {
        ZStack {
            Image("imgLoginBg")
                .resizable()
                .clipped()
                .ignoresSafeArea(edges: [.bottom , .top])
            
            VStack() {
                // Back Button
                 HeaderView(title: "")
                
                SignInTitleView()

                // Phone Input
                PhoneNumberView(countryCode: countryCode, mobPhoneNumber: phoneNumber)
                    .padding(.vertical, 20)

                // Login Button
                CustomButton(title: "Login" ,height: width * 0.16, fontWeight: .bold) {
                }
              

                // OR Section
                HStack {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(.gray.opacity(0.3))
                    Text("OR")
                        .foregroundColor(.gray)
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(.gray.opacity(0.3))
                }
                .padding(.vertical)

                // Social Buttons
                HStack(spacing: width * 0.028) {
                    Image("imgGo")
                    Image("imgFb")
                    Image("imgApp")
                }
                .frame(height: width * 0.12)

                // Register
                HStack {
                    Text("Don't have account?")
                    Button(action: {
                        router.navigate(to: .signup)

                    }) {
                        Text("Register Now")
                            .foregroundColor(.brown)
                            .bold()
                    }
                }
                .padding(.top, 16)

                Spacer()
            
            }
            .padding()
        } .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
   
    }
}

struct SignInTitleView: View {
    var body: some View {
        VStack(alignment: .leading,spacing: 2) {
            HStack {
                Text("Sign in")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.brown)
                Text("to your")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.brown)
                
            }

            Text("Account")
                .font(.title3)
                .foregroundColor(.black)

            Text("Login with the following methods")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }
}

#Preview {
    LoginView()
}
