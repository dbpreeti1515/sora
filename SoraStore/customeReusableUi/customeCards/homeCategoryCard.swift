//
//  homeCategoryCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 13/06/25.
//
import SwiftUI

struct HomeCategoryCardView: View {
    let category: CartCategory
    let action: () -> Void // Action closure
    let w = UIScreen.main.bounds.width
    var body: some View {
     
        
        
        
        Button(action: {
            action() // Execute the action when tapped
            print(w * 0.152)
        }){
            VStack() {
                
                
                Circle()
                                    .fill(Color.white) // White background for the circle
                                    .frame(width: w * 0.17, height: w * 0.17) // Make the circle a perfect square (w * 0.25)
                                    .overlay(
                                        ImageView(urlString: category.icon ?? "")  // Display image inside the circle
                                            .scaledToFill()  // Scale the image to fill the circle while maintaining aspect ratio
                                            .frame(width: w * 0.17, height: w * 0.17)  // Set the image size to match the circle size
                                            .clipShape(Circle())  // Clip the image to fit within the circle
                                    )
                MyMontserratText(
                    text: category.name ?? "",
                    fontSize: w * 0.025,
                    textAlign: .center
                ).frame(maxWidth: .infinity,alignment: .center)
                    .foregroundColor(Color.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true).padding(.top,h*0.001)
                Spacer()
                  
            }}
        .frame(width: w * 0.17)
    }

}
