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
    @StateObject var viewModel = PageViewModel()
    @State private var isWebLoading = true
    
    @State private var newLoader = true // Controls whether the entire overlay is present
    @State private var overlayOpacity: Double = 1.0 // Controls the opacity of the entire
    @State private var hasLoaded = false
    var endpoints:String?
    
    
    var body: some View {
        
        ZStack(alignment: .top){
            
            Image("imgbgdown") // Use your actual background image name
                .resizable()
                .ignoresSafeArea()
            
            VStack {
                if endpoints == APIConstants.Endpoints.aboutUs {
                    HeaderView(title: "About Us")
                } else if endpoints == APIConstants.Endpoints.termsAndConditions {
                    HeaderView(title: "Terms & Conditions")
                } else if endpoints == APIConstants.Endpoints.privacyPolicy {
                    HeaderView(title: "privacyPolicies")
                } else {
                    HeaderView(title: "About Us")
                }
                
                
                ZStack{
                    VStack(alignment: .center) {
                        if let content = viewModel.pageContent {
                            HTMLTextView(htmlContent: content.content ?? "", isLoading: $isWebLoading)
                        } else if !viewModel.errorMessage.isEmpty {
                            ErrorMessageView(message: viewModel.errorMessage)
                        }
                    }
                    .padding(.horizontal, w * 0.05)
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
            .enableSwipeBack()
            .refreshable {
                newLoader = true

                overlayOpacity = 1.0
                await viewModel.fetchPage(endpoint: endpoints ?? APIConstants.Endpoints.aboutUs)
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
            .task {
                newLoader = true

                overlayOpacity = 1.0 
                await viewModel.fetchPage(endpoint: endpoints ?? APIConstants.Endpoints.aboutUs)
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
              // Important: ignore safe area for VStack content

       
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
        
        MyMontserratText(text: title,fontSize: w*0.07, color: AppColors.primary, fontWeight: .regular)}

}


#Preview{
    TermsConditionsView()
}
