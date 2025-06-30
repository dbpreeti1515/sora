//
//  ChangeAccount.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//

import SwiftUI

struct ChangeAccount: View {
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    @EnvironmentObject var router: AppRouter


    @StateObject var localizationManager = LocalizationManager.shared
    var body: some View {
        ZStack (alignment: .top) {
            // Background Image
            Image(ImageUtils.ProfileScreen.imgbgCreateAccount)
                .resizable()
                .clipped()
                .ignoresSafeArea(edges: .top)
            
            ScrollView {
                VStack {
                    Spacer()

                    // Top Illustration
                    Image(ImageUtils.ProfileScreen.imgChangeAccount) // Replace with your asset name
                        .resizable()
                    
                        .scaledToFit()
                        .frame(width: w, height: w)

                    Spacer()
                 
                    // Title
                    MyMontserratText(
                        text:  "Create an Account for a\nBetter Experience!",
                        fontSize: w * 0.059,
                        color: AppColors.primary,
                        fontWeight: .medium,
                        textAlign: .center
                    )
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 8)
                    
                      

                    // Subtitle
                    
                    MyMontserratText(
                        text:  "Sign up now to easily track your orders, save your favorites, and get exclusive deals. Don’t miss out—join us today.",
                        fontSize: w * 0.04,
                        color: .black,
                        fontWeight: .medium,
                        textAlign: .center
                    )
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                   
                    // Login Button
         
                        CustomButton(title: "Login", fontWeight: .medium) {
                            print("DDdfdfdfDDDDDDDDDDDDDD")
                            
                            router.navigate(to: .login)
                        }
                        .padding(.horizontal)
                    

                    
                    // Sign Up Button
                    
                    CustomButton(title: "Sign Up",  backgroundColor: AppColors.secondary, fontWeight: .bold) {
                        
                        router.navigate(to: .signup)
                        

                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                   
                    Spacer()
                    // Skip
                    Button("Skip") {
                        router.setRoot(.mainApp)
                        SessionManager.shared.createGuestSession()

                        
                    

                    }
                    .foregroundColor(.gray)
                    .padding(.top, 15)

                    Spacer()
                }.padding(.horizontal)
            }
            .toolbar(.hidden, for: .navigationBar)
          
        } .background(Color.white.ignoresSafeArea())
            .onAppear {
                localizationManager.changeLanguage(to: "en")
            }
      }
}

#Preview {
    ChangeAccount()
}

