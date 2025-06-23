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
    @StateObject private var viewModel = FAQViewModel()
    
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
                        if viewModel.isLoading {
                            LoaderView()
                        } else if !viewModel.errorMessage.isEmpty {
                            ErrorMessageView(message: viewModel.errorMessage)
                        } else {
                            ForEach(viewModel.faqs) { faq in
                                questionAnswer(
                                    question: faq.question,
                                    answer: faq.answer
                                )
                            }
                        }
                        
                    }
                  
                }
                .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true)
            }  .padding(.horizontal, w * 0.05)
        }
        .task {
                 await viewModel.fetchFAQs()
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

