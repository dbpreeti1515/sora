//
//  ProductCardShimmer.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import Foundation
import SwiftUI


// A simplified Product Card view (replace with your actual ProductCard1)
struct ProductCardShimmer: View {
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Image(ImageUtils.HomeViewImages.toy) // Use a placeholder for shimmer
                .resizable()
                .scaledToFill()
                .frame(width: 80, height: 80)
                .cornerRadius(10)
                .shimmer() // Shimmer the image
                .cornerRadius(10)


            VStack(alignment: .leading, spacing: 5) {
                Text("Product Name Placeholder")
                    .font(.headline)
                    .lineLimit(2)
                    .shimmer() // Shimmer the image // Shimmer the text
                    .background(Color.gray.opacity(0.3))
                    .cornerRadius(5)

                HStack {
                    Text( "KD 0.000")
                        .font(.subheadline)
                        .strikethrough()
                        .foregroundColor(.gray)
                        .shimmer()  // Shimmer the text
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(5)


                    Text("KD 20.000")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .shimmer() // Shimmer the text
                        .background(Color.gray.opacity(0.3))
                        .cornerRadius(5)

                }

                HStack {
                    Spacer()
                    // Quantity buttons - simplified for shimmer demo
                    Group {
                        Image(systemName: "minus.circle.fill")
                        Text("\( 1)")
                        Image(systemName: "plus.circle.fill")
                    }
                    .font(.title3)
                    .foregroundColor(Color.gray.opacity(0.3)) // Hide icons during shimmer
                    .background(Color.gray.opacity(0.3))
                    .cornerRadius(5)
                }
            }
        }
        .padding(10)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .gray.opacity(0.2), radius: 5, x: 0, y: 2)
        .padding(.horizontal)
    }
}
