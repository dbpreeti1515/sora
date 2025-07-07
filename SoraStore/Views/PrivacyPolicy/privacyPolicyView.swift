//
//  privacyPolicyView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 27/05/25.
//
import SwiftUI

struct PrivacyPoliciesView: View {
    @Environment(\.presentationMode) var presentationMode
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        ZStack {
            
            Image("imgbgdown") // Use your actual background image name
                .resizable()
                .ignoresSafeArea()
            VStack {
                HeaderView(title: "Privacy Policies")
                VStack(alignment: .leading) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: h * 0.015) {
                            
                            // Title using your custom MyMontserratText with color #8A4C3D
                            
                            
                            // Introduction Section
                            sectionTitle("Overview of Our Privacy Policy")
                            sectionText("Welcome to Sora Store, your premier e-commerce destination in Kuwait. We value your privacy and are committed to protecting your personal information. This Privacy Policy outlines how we collect, use, share, and protect your data when you interact with our mobile app. We encourage you to read this policy carefully to understand our practices.")
                            
                            // Acceptance of Privacy Policy Section
                            sectionTitle("Consent to Privacy Policy")
                            sectionText("By using Sora Store, you consent to the collection and use of your information as outlined in this Privacy Policy. If you do not agree with any part of these terms, we kindly ask you to refrain from using the application.")
                                                    
                            // Eligibility Section with bullet points
                            sectionTitle("User Eligibility Requirements")
                            sectionText("* This application is intended for users who are at least 12 years old. If you are under 18, you must obtain permission from a parent or guardian to use the application. By using the app, you confirm that you meet this age requirement and have the legal capacity to accept these terms.")
                            
                          
                            
                        }
                        
                    }
    
                }
                .padding(.horizontal, w * 0.05)
            }
        }
        .navigationBarBackButtonHidden(true)
            .navigationBarHidden(true)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.clear)// This removes top safe area inset

    }
    
    // Section title with custom MyMontserratText bold font and black color
    private func sectionTitle(_ text: String) -> some View {
        MyMontserratText(
            text: text,
            fontSize: w * 0.0427,
            color: .black, fontWeight: .bold,
            textAlign: .leading
        )
        .padding(.top, 8)
    }
    
    // Section body text with custom MyMontserratText regular font and black color
    private func sectionText(_ text: String) -> some View {
        MyMontserratText(
            text: text,
            fontSize: w * 0.03734,
            color: AppColors.secondaryText,
            fontWeight: .regular,
            textAlign: .leading
        )
    }
    
    // Bullet points with custom MyMontserratText and black color
    private func bulletPoint(_ text: String) -> some View {
        HStack(alignment: .top, spacing: w * 0.03) {
            Text("•")
                .font(.system(size: w * 0.04))
                .foregroundColor(.black)
            MyMontserratText(
                text: text,
                fontSize: w * 0.04,
                color: .black, fontWeight: .regular,
                textAlign: .leading
            )
        }
    }
}

#Preview {
    PrivacyPoliciesView()
}

