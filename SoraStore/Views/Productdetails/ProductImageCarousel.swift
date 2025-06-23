//
//  ProductImageCarousel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import SwiftUI

struct ProductImageCarousel: View {
    let images: [String]


    @State private var currentPage = 0

    var body: some View {
        GeometryReader { geometry in
            
            VStack{
                TabView(selection: $currentPage){
                    ForEach(images.indices, id: \.self) { index in
                        ZStack {
                            
                            // Background image only for the first item
//                            if(index == 0){
//                                Image(categoryBackgroundImage)
//                                    .resizable()
//                                    .scaledToFit()
//                                    .frame(width: geometry.size.width * 0.8)
//                            }
                            
                            // Product image
                            Image(images[index])
                                .resizable()
                                .scaledToFit()
                                .frame(width: geometry.size.width * 0.6, height: geometry.size.height * 0.4)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                        }
                        .frame(width: geometry.size.width * 0.8, height: geometry.size.height * 0.5)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: geometry.size.height * 0.4)
                
                
                HStack(spacing: 5) {
                    ForEach(0..<images.count, id: \.self) { index in
                        Capsule() // Use Capsule for a more elongated shape
                            .fill(index == currentPage ? Color.black : Color.gray)
                            .frame(width: index == currentPage ? 30 : 10, height: 5) // Adjust width for the selected circle
                    }
                    
                }
                .padding(.bottom, 10)
            }
        }
       // .frame(height: 300) // Or any fixed height you'd like
    }
}
