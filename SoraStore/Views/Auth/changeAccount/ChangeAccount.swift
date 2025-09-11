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
    @EnvironmentObject var localizationManager: LocalizationManager
    var body: some View {
        ZStack {
            // Background Image
            Image(ImageUtils.ProfileScreen.imgbgCreateAccount)
                .resizable()
                .clipped()
                .ignoresSafeArea(edges: .top)
        
                VStack {
                    Spacer()

                    // Top Illustration
                    Image(ImageUtils.ProfileScreen.imgChangeAccount) // Replace with your asset name
                        .resizable()
                        .scaledToFit()
                        .frame(width: w * 0.7, height:  w * 0.7)
                       // .background(.red)

                    // Title
                    MyMontserratText(
                        text:  "changeAccountTitle",
                        fontSize: w * 0.064,
                        color: AppColors.primary,
                        fontWeight: .bold,
                        textAlign: .center
                    )
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 8)
                    
                      

                    // Subtitle
                    
                    MyMontserratText(
                        text:  "changeAccountSubTitle",
                        fontSize: w * 0.04,
                        color: AppColors.secondaryText,
                        fontWeight: .regular,
                        textAlign: .center
                    )
                    .multilineTextAlignment(.center)
                    //.padding(.horizontal)
                    .padding(.bottom, 24)
                   
                    // Login Button
         
                    CustomButton(title: "Sign in", fontWeight: .bold) {
                            print("DDdfdfdfDDDDDDDDDDDDDD")
                            
                            router.navigate(to: .login)
                        }
                      //  .padding(.horizontal)
                    
                    
                    // Sign Up Button
                    
                    CustomButton(title: "signup",titleColor: AppColors.primary,  backgroundColor: AppColors.buttonBgLightColor, fontWeight: .bold) {
                        
                        router.navigate(to: .signup)
                        
                    }
                   // .padding(.horizontal)
                    .padding(.top, 10)
                   
                 //   Spacer()
                    // Skip
                    Button {
//                        SnackBarManager.shared.show(
//                          title: "Under Development", // A more friendly title
//                          message: "This product is currently under development. Stay tuned for updates!", // More user-friendly message
//                          type: .info
//                        )
                        
                        SessionManager.shared.createGuestSession()
                        if (CoreDataManager.shared.getAllCartItemsAsJSON() != nil) {
                            CoreDataManager.shared.clearCart()
                        }
                        
                      
                        router.setRoot(.mainApp)
                    } label: {
                        MyMontserratText(
                            text:  "continue_guest",
                            fontSize: w * 0.043,
                            color: AppColors.primary,
                            fontWeight: .bold,
                            textAlign: .center
                        )
                    }  .padding(.top, 15)

                    //Spacer()
                }
               // .background(Color.pink)
                .padding(.horizontal, 20)
                .safeAreaPadding(.bottom)
           
        }
        .environmentObject(localizationManager)
        .onAppear(perform: {
           // SessionManager.shared.isfirstTimeInstall = true
            
            if localizationManager.currentLanguage != "" {
                if localizationManager.currentLanguage == "ar" {
                    localizationManager.changeLanguage(to: "ar")
                } else {
                    localizationManager.changeLanguage(to: "en")
                }
            } else {
                if Locale.current.language.languageCode?.identifier == "ar" {
                    localizationManager.changeLanguage(to: "ar")
                } else {
                    localizationManager.changeLanguage(to: "en")
                }
            }
        })
        //.padding(.horizontal, 20)
        .background(Color.white.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
      }
}

#Preview {
    ChangeAccount()
}

