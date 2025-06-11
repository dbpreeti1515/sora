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
        ZStack(alignment: .top) {
            Image("backgroundForInformationPage") // Use your actual background image name
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: w)
                .clipped()
                .ignoresSafeArea(edges: .top)
            
            VStack(alignment: .leading) {
                BackButton()

                ScrollView {
                    VStack(alignment: .leading, spacing: h * 0.015) {
                        
                        // Title using your custom MyMontserratText with color #8A4C3D
                        MyMontserratText(
                            text: "PRIVACY POLICIES",
                            fontSize: w * 0.06,
                            color: Color(red: 138/255, green: 76/255, blue: 61/255), fontWeight: .regular,
                            textAlign: .leading
                        )
                        .padding(.vertical, h * 0.01)
                        
                        // Introduction Section
                        sectionTitle("Introduction")
                        sectionText("""
Welcome to Sora Store, a premier e-commerce platform in Kuwait. We are committed to protecting your privacy and ensuring the security of your personal data. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application. Please read this policy carefully to understand our practices.
""")
                        
                        // Acceptance of Privacy Policy Section
                        sectionTitle("Acceptance of Privacy Policy")
                        sectionText("""
By using Sora Store, you consent to the collection and use of your information in accordance with this Privacy Policy. If you do not agree with the terms, please do not use the application.
""")
                        
                        // Eligibility Section with bullet points
                        sectionTitle("Eligibility")
                        VStack(alignment: .leading, spacing: h * 0.008) {
                            bulletPoint("The application is intended for individuals aged 12 years and above. Users under the age of 18 require parental or guardian consent to use the application.")
                            bulletPoint("By using the app, you confirm that you meet this age requirement and have the legal capacity to agree to these terms.")
                        }
                        .padding(.leading, w * 0.04)
                        
                        // Information We Collect section
                        sectionTitle("Information We Collect")
                        sectionText("We collect the following categories of information:")
                        
                    }
                    
                }
                .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true)
            }.padding(.horizontal, w * 0.05)
        }
    }
    
    // Section title with custom MyMontserratText bold font and black color
    private func sectionTitle(_ text: String) -> some View {
        MyMontserratText(
            text: text,
            fontSize: w * 0.045,
            color: .black, fontWeight: .bold,
            textAlign: .leading
        )
        .padding(.top, 8)
    }
    
    // Section body text with custom MyMontserratText regular font and black color
    private func sectionText(_ text: String) -> some View {
        MyMontserratText(
            text: text,
            fontSize: w * 0.04,
            color: .black, fontWeight: .regular,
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

