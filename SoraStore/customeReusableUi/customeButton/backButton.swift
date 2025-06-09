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
            Image("imgbackArrow")
                .padding(screenWidth * 0.03)
                .background(AppColors.primary.opacity(0.15))
                .frame(width: screenWidth * 0.11, height: screenWidth * 0.11)
                .clipShape(Circle())
        }
  
    }
}


#Preview {
    TermsConditionsView()}

