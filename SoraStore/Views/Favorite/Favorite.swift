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
            VStack {
                HeaderTitleView(title: "Favorite")
                ScrollView{
                    VStack{
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: w * 0.043) {
                                ForEach(favoriteList, id: \.image) { product in
                                    
                                    Button(action:{
                                        router.navigate(to: .productDetailView)
                                    }){
                                        ProductCard1(
                                            product: product,
                                            onHeartTap: { print("Added to favorites") },
                                            onCartTap: { print("Added to cart") }
                                        )}
                                }
                            }
                            .padding(.horizontal, w * 0.043)
                    }
                    .padding(.bottom , w * 0.05)
                    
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
