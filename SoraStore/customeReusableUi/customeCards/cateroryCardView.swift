//
//  cateroryCardView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 12/06/25.
//
import SwiftUI
struct CategoryCardView: View {
    var category: CategoryModel?
    
    var body: some View {
        
        HStack {
            
            MyMontserratText(text: category?.name ?? "",fontSize: w *  0.054, color: .black, fontWeight: .bold, maxLines: 2).padding(.leading , w *  0.064)
            
            Spacer()
            // Icon with Circular Background
            ZStack {
                Image("imgIconBg")
                    .resizable()
                    .scaledToFit()
                    .padding(.bottom, 5)
                    .foregroundStyle(Color(hex: category?.image_background_color ?? "#00000"))
                   // .opacity(0.2)
                
                ZStack {
                    Circle()
                        .fill(Color.white) // Lighter shade for icon background
                        .frame(width: w * 0.17, height: w * 0.17) // Size of the circular background
                    
                    ImageView(urlString: category?.icon ?? "")
                        .aspectRatio(contentMode: .fit)
                        .frame(width: w * 0.0958, height: w * 0.0958) // Size of the icon
                        .foregroundColor(.white) // Icon color
                }
                .padding(.trailing, -w * 0.0535) // Padding from the right edge of the card
            }
        }
        .frame(height: w * 0.267) // Fixed height for the card
        .background(
            Color(hex: category?.color_code_dark ?? "#00000")
        )
        .cornerRadius(w * 0.0535) // Rounded corners for the card
        .padding(.horizontal) // Horizontal padding from the screen edges
    }
}


#Preview {
    CategoryView(selectedTab: .constant(0))
}
