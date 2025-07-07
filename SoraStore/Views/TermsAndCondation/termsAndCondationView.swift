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
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: """
                            Welcome to the Sora Store, your trusted e-commerce platform in Kuwait. By using our mobile application, you agree to comply with these Terms and Conditions. These terms detail your rights and responsibilities while using the app, so please read them thoroughly before proceeding.
                            """,
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                                )
                            
                            // Acceptance of Terms
                            MyMontserratText(
                                text: "Acceptance of Terms",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: """
                            By accessing the Sora Store, you confirm that you have read, understood, and accepted these Terms and Conditions along with our Privacy Policy. If you disagree with any part of these terms, we kindly request that you stop using our application.
                            """,
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            // Eligibility
                            MyMontserratText(
                                text: "Eligibility to Use",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: """
                            Welcome to the Sora Store, your trusted e-commerce platform in Kuwait. By using our mobile application, you agree to comply with these Terms and Conditions. These terms detail your rights and responsibilities while using the app, so please read them thoroughly before proceeding.
                            """,
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            // Eligibility
                            MyMontserratText(
                                text: "Privacy Protection",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "We are dedicated to safeguarding your privacy. Your personal information will not be disclosed to third parties without your explicit consent.",
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "User Obligations",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "Users are responsible for keeping their account information confidential and must inform us immediately of any unauthorized use.",
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            
                            MyMontserratText(
                                text: "Applicable Law",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "These terms are governed by the laws of the State of Kuwait. Any disputes arising from these terms will be subject to the exclusive jurisdiction of Kuwaiti courts.",
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "Account Information",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "*  You must provide accurate and complete information during registration. You are responsible for maintaining the confidentiality of your account and password. We reserve the right to suspend or terminate accounts that violate our terms or engage in suspicious activity.",
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "Account Information",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "*  You must provide accurate and complete information during registration. You are responsible for maintaining the confidentiality of your account and password. We reserve the right to suspend or terminate accounts that violate our terms or engage in suspicious activity.",
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "Resolution of Disputes",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "*  Any disputes arising under this agreement will be resolved through binding arbitration. You agree to waive your right to a jury trial or to participate in a class action.",
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "Changes to Terms",
                                fontSize: w * 0.0427,
                                fontWeight: .bold,
                                textAlign: .leading
                            )
                            
                            MyMontserratText(
                                text: "*  We may update these terms at any time. You will be notified of significant changes, and your continued use of the services will signify acceptance of the updated terms.",
                                fontSize: w * 0.03734,
                                color: AppColors.secondaryText,
                                fontWeight: .regular,
                                textAlign: .leading
                            )
                         
                        }
                        .padding(.horizontal, w * 0.05)
                    }
                    
                }
               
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
