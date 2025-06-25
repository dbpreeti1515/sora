//
//  LoginView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 09/06/25.
//


import SwiftUI
import AuthenticationServices

struct LoginView: View {


    @EnvironmentObject var router: AppRouter
    let width = UIScreen.main.bounds.width
    @StateObject private var viewModel = LoginViewModel()
    @State private var showAlert = false
    @State private var email: String = ""
    @State private var password: String = ""

    var body: some View {
        ZStack {
            Image("imgLoginBg")
                .resizable()
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                HeaderView(title: "")
                SignInTitleView()
                
                VStack {

                    InputField(icon: "imgEmail", placeholder: TextUtils.AuthKey.kemail, text: $email)
                    
                    InputField(icon: "", placeholder: TextUtils.AuthKey.kPassword, text: $password,isSecure: true).padding(.bottom ,10)
                    
                    HStack {
                        Spacer()
                        Button {
                            router.navigate(to: .forgetPassword)
                        } label: {
                            MyMontserratText(text: "Forget Password?", fontSize: width * 0.04, color: .black, fontWeight: .regular)
                        }

                    }.padding(.bottom , 8)

                    // Login Button or Loader
                    CustomButton(title: TextUtils.AuthKey.kLogin, height: width * 0.16, fontWeight: .bold) {
                            Task {
                                await viewModel.login(email: email, password: password) { status in
                                    if status {
                                        router.setRoot(.mainApp)
                                    }
                                }
                            }
                        }

                    // OR Section
                    HStack {
                        Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                        MyMontserratText(text: "OR", fontSize: width * 0.046, color: .black, fontWeight: .medium)
                        Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                    }
                    .padding(.vertical)

                    // Social Icons
                    HStack(spacing: width * 0.028) {
                        Image("imgGo")
                        Image("imgFb")
                        Button {
                            startSignInWithAppleFlow()
                        } label: {
                            Image("imgApp")
                        }
                    }
                    .frame(height: width * 0.12)


                    // Register Option
                    HStack {
                        MyMontserratText(text: TextUtils.AuthKey.kDonthave, fontSize: width * 0.04, color: .black, fontWeight: .regular)
                        Button(action: {
                            router.navigate(to: .signup)
                        }) {
                            MyMontserratText(text: TextUtils.AuthKey.kRegisterNow, fontSize: width * 0.046, color: AppColors.primary, fontWeight: .bold)
                        }
                    }
                    .padding(.top, 16)
                }
                Spacer()
            }.padding()
            
            if viewModel.isLoading {
                LoaderView()
            }
           
        }
         .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
         
//        .onAppear {
//            email = "pramodb@gmail.com"
//            password  = "Pramod@123"
//        }
        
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

    }
    private func startSignInWithAppleFlow() {
           let request = ASAuthorizationAppleIDProvider().createRequest()
           request.requestedScopes = [.fullName, .email]

           let controller = ASAuthorizationController(authorizationRequests: [request])
           controller.delegate = AppleSignInCoordinator.shared
           controller.presentationContextProvider = AppleSignInCoordinator.shared
           controller.performRequests()
       }
}

class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    static let shared = AppleSignInCoordinator()

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return UIApplication.shared.windows.first { $0.isKeyWindow } ?? UIWindow()
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userID = credential.user
            let email = credential.email
            let fullName = credential.fullName
            print("Apple ID: \(userID), Email: \(email ?? "N/A"), Name: \(fullName?.givenName ?? "")")
        }
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Sign in with Apple failed: \(error.localizedDescription)")
    }
}
struct SignInTitleView: View {
    let width = UIScreen.main.bounds.width
    var body: some View {
        VStack(alignment: .leading,spacing: 0) {
            HStack {
                
                MyMontserratText(text:TextUtils.AuthKey.kSignin, fontSize: width * 0.099, color: AppColors.primary , fontWeight: .bold)
                
                MyMontserratText(text:TextUtils.AuthKey.ktoyour, fontSize: width * 0.099, color: .black , fontWeight: .regular)
                   
       
            }
            MyMontserratText(text:TextUtils.AuthKey.kAccount, fontSize: width * 0.099, color: .black , fontWeight: .regular)
            
            MyMontserratText(text:TextUtils.AuthKey.kLoginWith, fontSize: width * 0.045, color: .gray , fontWeight: .regular)
                     
        }
        .multilineTextAlignment(.leading)
        .padding(.leading,8)
        .padding(.bottom, 24)
    }
}

#Preview {
    LoginView()
}
