//
//  aboutUsView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 28/05/25.
//

import SwiftUI

struct AboutUsView: View {
    @Environment(\.presentationMode) var presentationMode
    private let h = UIScreen.main.bounds.height
    private let w = UIScreen.main.bounds.width
    
    var body: some View {
        
        
        
        ZStack {
            Image("imgbgdown") // Use your actual background image name
                .resizable()
                .ignoresSafeArea()
            VStack {
                HeaderView(title: "About Us")
                VStack (alignment: .leading) {
                   
                    ScrollView {
                        VStack(alignment: .leading, spacing: h * 0.015) {
                            MyMontserratText(
                                                      text: "About Us – Sora",
                                                      fontSize: w * 0.0427,
                                                      fontWeight: .bold,
                                                      textAlign: .leading
                                                  )
                                                  
                                                  MyMontserratText(
                                                      text: """
                          Welcome to Sora, your go-to destination for premium toys, kids' products, and accessories! We are dedicated to bringing joy and excitement to children while ensuring convenience and reliability for parents.

                          """,
                                                      fontSize: w * 0.03734,
                                                      color: AppColors.secondaryText,
                                                      fontWeight: .regular,
                                                      textAlign: .leading
                                                  )
                                                  
                                                  MyMontserratText(
                                                      text: """
                          At Sora, we believe in providing high-quality, safe, and innovative products that cater to every child’s needs. Our carefully curated selection features the latest trends in toys, educational items, and everyday essentials for kids of all ages.
                          """,
                                                      fontSize: w * 0.03734,
                                                      color: AppColors.secondaryText,
                                                      fontWeight: .regular,
                                                      textAlign: .leading
                                                  )
                                                  
                                                  MyMontserratText(
                                                      text: "Why Choose Sora?",
                                                      fontSize: w * 0.0427,
                                                      fontWeight: .bold,
                                                      textAlign: .leading
                                                  )
                            
                            VStack(alignment: .leading, spacing: h * 0.008) {
                                                       bulletPoint("Wide Range of Products – From fun-filled toys to must-have kids' accessories, we have it all!")
                                                       bulletPoint("Safe & Trusted – All our products meet safety standards to ensure your child’s well-being.")
                                                       bulletPoint("Seamless Shopping – Enjoy a hassle-free shopping experience with easy ordering, secure payments, and fast delivery.")
                                                       bulletPoint("Customer-Centric Approach – We prioritize customer satisfaction, offering excellent support and smooth returns.")
                                                   }
                                                   .padding(.leading, w * 0.04)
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
    
    private func bulletPoint(_ text: String) -> some View {
        HStack(alignment: .top, spacing: w * 0.03) {
            Text("•")
                .font(.system(size: w * 0.04))
                .foregroundColor(.black)
            
            
            MyMontserratText(
                text: text,
                fontSize: w * 0.03734,
                color: AppColors.secondaryText,
                fontWeight: .regular,
                textAlign: .leading
            )
           
        }
    }

}





#Preview{
    AboutUsView()
}
