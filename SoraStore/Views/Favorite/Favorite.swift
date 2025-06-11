//
//  Favorite.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 21/05/25.
//

import SwiftUI

struct Favorite: View {
    let h = UIScreen.main.bounds.height
    let w = UIScreen.main.bounds.width
    @EnvironmentObject var router: AppRouter
    var body: some View {
        NavigationView {
            ScrollView{
                VStack{
                    HStack {
                        
                        
                        MyMontserratText(text: "Favorite",fontSize: w*0.1,fontWeight: .bold)

                        
                        Spacer()
                        
           
                    }
                    .padding(.horizontal, w * 0.04)
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(products, id: \.name) { product in
                                
                                
                                Button(action:{
                                    router.navigate(to: .productDetailView)
                                }){
                                    ProductCard(
                                        product: product,
                                        onHeartTap: { print("Added to favorites") },
                                        onCartTap: { print("Added to cart") }
                                    )}
                            }
                        }
                        .padding(.horizontal, w * 0.04)
                    }
                    
                }
            }
            .navigationBarBackButtonHidden(true) // Hide the back button
            .navigationBarHidden(true)
            .safeAreaInset(edge: .top, alignment: .center, spacing: 0) {
                        Color.clear
                            .frame(height: 0)
                            .background(Color.white)
                    }
            
        }
    }
}

#Preview {
    Favorite()
}
