//
//  faqView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 27/05/25.
//
import SwiftUI

struct FAQView: View {
    @Environment(\.presentationMode) var presentationMode
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        ZStack(alignment: .top) {
            Image("backgroundForInformationPage")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: w)
                .clipped()
                .ignoresSafeArea(edges: .top)
            
            VStack(alignment: .leading) {
                BackButton()

                
                ScrollView {
                    VStack(alignment: .leading, spacing: h * 0.015) {
                        MyMontserratText(
                            text: "FAQ’S",
                            fontSize: w * 0.06,
                            color: AppColors.primary, fontWeight: .regular,
                            textAlign: .leading
                        )
                        .padding(.vertical, h * 0.01)
                        
                        questionAnswer(
                            question: "What is Sora?",
                            answer: "Sora is a trusted e-commerce platform that sells toys, kids' products, and accessories."
                        )
                        
                        questionAnswer(
                            question: "Where does Sora operate?",
                            answer: "Currently, Sora is designed for residents of Kuwait and follows the local laws and regulations."
                        )
                        
                        questionAnswer(
                            question: "Who can use the Sora app?",
                            answerBulletPoints: [
                                "You must be at least 18 years old to use the app independently.",
                                "Users under 18 can use the app with parental consent.",
                                "The app is intended for individuals aged 12 and above (as per the privacy policy)."
                            ]
                        )
                        
                        questionAnswer(
                            question: "How do I create an account?",
                            answer: "Simply download the Sora app, sign up with your details, and start shopping!"
                        )
                        
                        questionAnswer(
                            question: "How do I place an order?",
                            answer: "Browse products, add items to your cart, and proceed to checkout with a secure payment option."
                        )
                        
                        questionAnswer(
                            question: "What payment methods does Sora accept?",
                            answer: "Sora supports various payment methods, including credit/debit cards and other secure options."
                        )
                    }
                  
                }
                .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true)
            }  .padding(.horizontal, w * 0.05)
        }
    }
    
    private func questionAnswer(question: String, answer: String) -> some View {
        VStack(alignment: .leading, spacing: h * 0.006) {
            MyMontserratText(
                text: question,
                fontSize: w * 0.045,
                color: .black, fontWeight: .bold,
                textAlign: .leading
            )
            MyMontserratText(
                text: answer,
                fontSize: w * 0.04,
                color: .black, fontWeight: .regular,
                textAlign: .leading
            )
        }
        .padding(.vertical, h * 0.005)
    }
    
    private func questionAnswer(question: String, answerBulletPoints: [String]) -> some View {
        VStack(alignment: .leading, spacing: h * 0.006) {
            MyMontserratText(
                text: question,
                fontSize: w * 0.045,
                color: .black, fontWeight: .bold,
                textAlign: .leading
            )
            VStack(alignment: .leading, spacing: h * 0.008) {
                ForEach(answerBulletPoints, id: \.self) { point in
                    bulletPoint(point)
                }
            }
            .padding(.leading, w * 0.04)
        }
        .padding(.vertical, h * 0.005)
    }
    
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
    FAQView()
}

