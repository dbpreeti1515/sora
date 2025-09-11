//
//  backButton.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 27/05/25.
//
import SwiftUI

struct BackButton: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var router: AppRouter

    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height

    var body: some View {
        Button(action: {
            router.navigateBack()
        }) {
            Image("imgbackArrow")
                .padding(screenWidth * 0.03)
                .background(Color(hex: "#B583530D").opacity(0.05))
                .frame(width: screenWidth * 0.1067, height: screenWidth * 0.1067)
                .clipShape(Circle())
        }
  
    }
}


#Preview {
    TermsConditionsView()
}

