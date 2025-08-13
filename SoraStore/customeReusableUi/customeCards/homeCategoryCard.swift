//
//  homeCategoryCard.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 13/06/25.
//
import SwiftUI

struct HomeCategoryCardView: View {
    let category: CategoryModel
    let action: () -> Void // Action closure
    let w = UIScreen.main.bounds.width
    var body: some View {
        
        VStack(spacing: 10) {
            Button {
                action()
            } label:  {
                ZStack {
                    // Circle with fixed height of 70px
                    Circle()
                        .fill(Color(hex: category.color_code ?? "#00000"))
                        .frame(width: w * 0.16, height: w * 0.16) // Fixed size for the circle

                    ImageView(urlString: category.icon ?? "")
                        .scaledToFit()
                        .frame(width: w *  0.0855, height: w * 0.0855) // Fixed size for the icon
                }
            }

            // Text below the circle, with fixed height of 30px
            MyMontserratText(
                text: category.name ?? "",
                fontSize: w * 0.0267,
                color: AppColors.threeText,
                fontWeight: .medium,
                maxLines: 2,
                textAlign: .center
            ).frame(maxWidth: .infinity,alignment: .center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .frame(width: w * 0.16)
    }
    
}
