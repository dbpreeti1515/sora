//
//  customeButton.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//
import SwiftUI

import SwiftUI

struct CustomButton: View {
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height

    var title: String
    var font: Font = .custom("Montserrat-SemiBold", size: 16)
    var titleColor: Color = .white
    var backgroundColor: Color = AppColors.primary
    var cornerRadius: CGFloat?
    var height: CGFloat? = nil
    var horizontalPadding: CGFloat = 16
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(font)
                .foregroundColor(titleColor)
                .frame(maxWidth: .infinity)
                .frame(height: height ?? screenHeight * 0.065)
                .background(backgroundColor)
                .cornerRadius(cornerRadius ?? screenWidth * 0.035)  // dynamic corner radius
        }
       
    }
}


#Preview {
    OrderDetailView()
}
