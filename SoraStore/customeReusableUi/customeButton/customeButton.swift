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
    @StateObject private var localizationManager = LocalizationManager.shared

    var title: String
    var font: Font = .custom("Montserrat-SemiBold", size: 16)
    var titleColor: Color = .white
    var backgroundColor: Color = AppColors.primary
    var cornerRadius: CGFloat?
    var height: CGFloat? = nil
    var horizontalPadding: CGFloat = 16
    var fontWeight: Font.Weight = .regular
    var action: () -> Void

    var body: some View {
        
        Button(action: action) {
            Text(localizationManager.currentLanguage == "en" ? title : Bundle.localizedString(forKey: title))
                .font(font)
                .fontWeight(fontWeight)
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
