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
    @State private var hasLoaded = false
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    var body: some View {
        ZStack {
            Image("imgbgdown") // Use your actual background image name
                .resizable()
                .ignoresSafeArea()
            
            VStack(alignment: .leading) {
                HeaderView(title: "FAQ’s")
                
                ZStack{
                    ScrollView {
                        VStack(alignment: .leading, spacing: h * 0.015) {
                            
                            if !viewModel.errorMessage.isEmpty {
                                ErrorMessageView(message: viewModel.errorMessage)
                            } else {
                                ForEach(viewModel.faqs) { faq in
                                    questionAnswer(
                                        question: faq.question ?? "",
                                        answer: faq.answer ?? ""
                                    )
                                }
                            }
                            
                        }
                        .padding(.horizontal, w * 0.05)
                        
                    }
                    
                    if newLoader {
                        Color.white
    //                        .ignoresSafeArea()
                            .opacity(overlayOpacity) // Apply opacity to the entire overlay
                            .overlay(
                                VStack {
                                    LottieView1("loading_animation")
                                        .frame(width: 220, height: 220) .transition(.opacity) // This transition applies when 'newLoader' changes
                                       
                                }
                            )
                            .transition(.opacity) // This transition applies when 'newLoader' changes
                            .zIndex(1)
                    }
                }
              
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .noInternetOverlay(onRetry: {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // wait 1s
               if NetworkMonitor.shared.isConnected {
                   // maybe refresh your API or UI here
                   await apiCall()
            }
        })
     
        .task {
            await apiCall()
        }
    }
    
    func apiCall() async {
        overlayOpacity = 1.0
        newLoader = true
             await viewModel.fetchFAQs()
        
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
            withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                overlayOpacity = 0.0 // Start the fade-out animation
            }

            // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
            // This duration should match or be slightly longer than the 'withAnimation' duration.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                newLoader = false // Remove the loader entirely
            }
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

