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
    
    var body: some View {
        NavigationView {
            ScrollView{
                VStack{
                    HStack {
                        Text("Favorite")
                            .font(TextStyle.black36.font)
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Button(action: {
                            // Notification bell action
                        }) {
                            Image(systemName: "bell")
                                .resizable()
                                .scaledToFit()
                                .frame(width: w * 0.07, height: h * 0.04)
                                .foregroundColor(.black)
                                .padding(13)
                                .background(AppColors.primaryLight)
                                .clipShape(Circle())
                        }
                    }
    //                .padding(.top, h * 0.02)
                    .padding(.horizontal, w * 0.04)
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(products, id: \.name) { product in
                                FavoriteItem(product: product, addToCartAction: {
                                    // Handle add to cart action
                                    print("\(product.name) added to cart")
                                })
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
