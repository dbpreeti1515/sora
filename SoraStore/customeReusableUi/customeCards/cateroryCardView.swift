//
//  cateroryCardView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 12/06/25.
//
import SwiftUI
struct CategoryCardView: View {
    var category: CategoryModel?
    let screenHeight = UIScreen.main.bounds.height
    let screenWidth = UIScreen.main.bounds.width
    
    var body: some View {
        
        HStack {
            
            MyMontserratText(text: category?.name ?? "",fontSize: screenWidth *  0.054, color: .black, fontWeight: .bold, maxLines: 2).padding(.leading , screenWidth *  0.064)
            
            Spacer()
            // Icon with Circular Background
            ZStack {
                Image("imgIconBg")
                    .resizable()
                    .scaledToFit()
                    .padding(.bottom, 5)
                   // .scaleEffect(x: LocalizationManager.shared.currentLanguage == "ar" ? -1 : 1, y: 1)
                    .opacity(0.05)
                
                ZStack {
                    Circle()
                        .fill(Color.white) // Lighter shade for icon background
                        .frame(width: screenWidth * 0.17, height: screenWidth * 0.17) // Size of the circular background
                    
                    ImageView(urlString: category?.icon ?? "")
                        .aspectRatio(contentMode: .fit)
                        .frame(width: screenWidth * 0.0958, height: screenWidth * 0.0958) // Size of the icon
                        .foregroundColor(.white) // Icon color
                }
                .padding(.trailing, -screenWidth * 0.0535) // Padding from the right edge of the card
            }
        }
        .frame(height: screenWidth * 0.267) // Fixed height for the card
        .background(
            Color(hex: category?.color_code_dark ?? "#00000")
        )
        .cornerRadius(screenWidth * 0.0535) // Rounded corners for the card
        .padding(.horizontal) // Horizontal padding from the screen edges
    }
}


#Preview {
    CategoryView()
}
