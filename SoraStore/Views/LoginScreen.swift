//
//  LoginScreen.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 20/05/25.
//

import SwiftUI

struct LoginScreen: View {
    let w = UIScreen.main.bounds.width
    let h = UIScreen.main.bounds.height
    @Environment(\.presentationMode) var presentationMode // To control the navigation stack
    var body: some View {
        
        ScrollView {
            
            
            VStack{
                
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Image(ImageUtils.ProductViewImage.leftArrow)
                        .resizable() // Make image scalable
                        .scaledToFit() // Maintain aspect ratio
                        .frame(width: w/0.07, height: h/0.04) // Smaller image size
                        .padding(5) // Padding around the image
                        .background(AppColors.primaryLight)
                        .clipShape(Circle())
                }
            }
            
            
        }
    }
}

#Preview {
    LoginScreen()
}
