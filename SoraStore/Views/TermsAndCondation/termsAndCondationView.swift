//
//  termsAndCondationView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 27/05/25.
//

import SwiftUI

struct TermsConditionsView: View {
    @Environment(\.presentationMode) var presentationMode
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        
        
        
        ZStack {
            
            Image("imgbgdown") // Use your actual background image name
                .resizable()
                .ignoresSafeArea()
            
            VStack {
                HeaderView(title: "Terms And Condition")
               
                VStack (alignment: .leading){
                 
                    ScrollView {
                        VStack(alignment: .leading, spacing: h * 0.015) {
    //                        SectionHeader1(title: "TERMS & CONDITIONS", fontSize: w * 0.05)
    //                            .padding(.vertical, h * 0.01)
    //
                            // Introduction
                            MyMontserratText(
                                text: "Introduction",
                                fontSize: w * 0.04,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: """
                            Welcome to Sora Store, your trusted e-commerce platform in Kuwait. By accessing or using our mobile application, you agree to comply with and be bound by these Terms and Conditions. These terms govern your use of the app and establish your legal rights and obligations. Please read them thoroughly before using the application.
                            """,
                                fontSize: w * 0.04,
                                fontWeight: .regular,
                                textAlign: .leading
                                
                            )
                            
                            // Acceptance of Terms
                            MyMontserratText(
                                text: "Acceptance of Terms",
                                fontSize: w * 0.04,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: """
                            By using Sora Store, you confirm that you have read, understood, and agreed to these Terms and Conditions, along with our Privacy Policy. If you disagree with any part of these terms, please refrain from using our application.
                            """,
                                fontSize: w * 0.04,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            // Eligibility
                            MyMontserratText(
                                text: "Eligibility",
                                fontSize: w * 0.04,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            VStack(alignment: .leading, spacing: h * 0.008) {
                                bulletPoint("You must be at least 18 years of age to use this application. Users under 18 may only use the app with parental consent.")
                                bulletPoint("The application is designed for residents of Kuwait and is subject to the laws and regulations of Kuwait.")
                                bulletPoint("Users are responsible for ensuring that their use of the application complies with local laws and regulations.")
                            }
                            .padding(.leading, w * 0.04)
                        }
                       
                    }
                   
                }
                .padding(.horizontal, w * 0.05)
            }
         
         
            // Important: ignore safe area for VStack content

        }
        .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.clear)// This removes top safe area inset

    }
    
    private func bulletPoint(_ text: String) -> some View {
        HStack(alignment: .top, spacing: w * 0.03) {
            Text("•")
                .font(.system(size: w * 0.04))
                .foregroundColor(.black)
            
            
            MyMontserratText(
                text: text,
                fontSize: w * 0.04,
                fontWeight: .regular,
                textAlign: .leading
            )
           
        }
    }

}


struct SectionHeader1: View {
    var title: String
    var fontSize: CGFloat
    
    var body: some View {
        
        MyMontserratText(text: title,fontSize: w*0.07, color: AppColors.primary, fontWeight: .regular)
    }

}


#Preview{
    TermsConditionsView()
}
