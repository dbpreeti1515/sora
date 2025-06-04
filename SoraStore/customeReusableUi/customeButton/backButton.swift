//
//  backButton.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 27/05/25.
//
import SwiftUI

struct BackButton: View {
    @Environment(\.dismiss) var dismiss

    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height

    var body: some View {
        Button(action: {
            dismiss()
        }) {
            Image(ImageUtils.ProductViewImage.leftArrow)
                .resizable()
                .scaledToFit()
                .frame(width: screenWidth * 0.08, height: screenHeight * 0.04)
                .padding(5)
                .background(AppColors.primaryLight)
                .clipShape(Circle())
        }
        .padding()
    }
}


#Preview {
    TermsConditionsView()}

