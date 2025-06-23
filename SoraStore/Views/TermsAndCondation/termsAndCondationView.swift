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
    var endpoints:String?
    
    
    var body: some View {
        
        ZStack(alignment: .top){
            
            Image(ImageUtils.ProfileScreen.backgroundForInformationPage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: w)           // full screen width
                .clipped()
                .ignoresSafeArea(edges: .top)
            VStack (alignment: .leading){
                HeaderView(title: "") 
                
                VStack {
                           if viewModel.isLoading {
                               LoaderView()
                           } else if let content = viewModel.pageContent {
                               SectionHeader1(title: content.title.capitalized , fontSize: w * 0.05)
                                   .padding(.vertical, h * 0.01)
                               
                               ZStack(alignment: .center) {
                                  HTMLTextView(htmlContent: content.content, isLoading: $isWebLoading)

                                  if isWebLoading {
                                      LoaderView()
                                  }
                              }
                           } else if !viewModel.errorMessage.isEmpty {
                               Text(viewModel.errorMessage)
                                   .foregroundColor(.red)
                           }
                       }
                    .padding(.horizontal, w * 0.05)
                     
                   }
                
         
               
            }

            .task {
                await viewModel.fetchPage(endpoint: endpoints ?? APIConstants.Endpoints.aboutUs)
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
