//
//  customeButton.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//
import SwiftUI


struct CustomButton: View {

    @StateObject private var localizationManager = LocalizationManager.shared

    var title: String
    var font: CGFloat = 16
    var titleColor: Color = .white
    var backgroundColor: Color = AppColors.primary
    var cornerRadius: CGFloat?
    var height: CGFloat? = nil
    var horizontalPadding: CGFloat = 16
    var fontWeight: Font.Weight = .regular
    var imageName:String = ""
    var loaderActive: Bool? = nil
    var action: () -> Void

    var body: some View {
        
        
        Button(action: {
            if loaderActive != true { // Prevent multiple taps while loading
                action()
            }
        }) {
            HStack(alignment: .center, spacing: 8) {
                if !imageName.isEmpty &&  loaderActive != true {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                                .frame(width: w * 0.064, height: w * 0.064)
                }
                if loaderActive == true {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: titleColor))
                                        .scaleEffect(1.2)
                                } else {
                                    MyMontserratText(
                                        text: title,
                                        fontSize: font,
                                        color: titleColor,
                                        fontWeight: fontWeight
                                    )
                    }
                
                    // dynamic corner radius
            }
                .frame(maxWidth: .infinity)
                .frame(height: height ?? h * 0.08)
                .background(backgroundColor)
                .cornerRadius(cornerRadius ?? w  * 0.054)
                .disabled(loaderActive == true)
            
        }
        
    }
}

struct CustomNavigationLink<Destination: View>: View { // Make CustomButton generic for the destination View
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height
    @StateObject private var localizationManager = LocalizationManager.shared

    var title: String
    var font: Font = .custom("Montserrat-SemiBold", size: 16)
    var titleColor: Color = .white
    var backgroundColor: Color = AppColors.primary // Using a placeholder if AppColors isn't defined
    var cornerRadius: CGFloat?
    var height: CGFloat? = nil
    var horizontalPadding: CGFloat = 16 // This property is not currently used in the layout
    var fontWeight: Font.Weight = .regular
    var imageName: String = ""
    var destination: () -> Destination // Now takes a closure that returns the destination View

    var body: some View {
        // Using NavigationLink for navigation to a new view
        NavigationLink(destination: destination) { // Pass the destination closure here
            HStack(alignment: .center, spacing: 8) {
                if !imageName.isEmpty {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        // Using screenWidth for image sizing, as 'w' was undefined
                        .frame(width: screenWidth * 0.064, height: screenWidth * 0.064)
                }

                Text(Bundle.localizedString(forKey: title))
                    .font(font)
                    .fontWeight(fontWeight)
                    .foregroundColor(titleColor)
            }
            .frame(maxWidth: .infinity) // Make the button fill available width
            .frame(height: height ?? screenHeight * 0.08) // Set height, or use default
            .background(backgroundColor) // Apply background color
            .cornerRadius(cornerRadius ?? screenWidth * 0.054) // Apply corner radius
        }
    }
}


#Preview {
    CartView(fromWare: "Red", selectedTab: .constant(1))
}
