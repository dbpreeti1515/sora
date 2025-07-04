import SwiftUI

struct TextStyle {
    
    // Title Style
    struct Title {
        static let font = Font.custom("Montserrat-Bold", size: 40)
        static let color = AppColors.primary
        static let weight: Font.Weight = .bold
    }
    struct black30 {
        static let font = Font.custom("Montserrat-Regular", size: 30)
        static let color = AppColors.primary
        static let weight: Font.Weight = .regular
    }
    struct black25 {				            		
        static let font = Font.custom("Montserrat-Regular", size: 20)
        static let color = AppColors.primary
        static let weight: Font.Weight = .regular
    }
    
    // Body Style
    struct Body {
        static let font = Font.custom("Montserrat-Regular", size: 15)
        static let color = Color.black
        static let weight: Font.Weight = .regular
        static let lineHeight: CGFloat = 24
        static let letterSpacing: CGFloat = 0
    }
    
    // Caption Style
    struct Caption {
        static let font = Font.custom("Montserrat-Regular", size: 14)
        static let color = Color.blue
        static let weight: Font.Weight = .light
    }
    
    // Italic Style
    struct Italic {
        static let font = Font.custom("Montserrat-Italic", size: 20)
        static let color = Color.blue
        static let weight: Font.Weight = .regular
    }
    
    // Subtitle Style
    struct Subtitle {
        static let font = Font.custom("Montserrat-Regular", size: 24)
        static let color = Color.black
        static let weight: Font.Weight = .medium
    }
    struct Small12 {
        static let font = Font.custom("Montserrat-Regular", size: 12)
        static let color = Color.black
        static let weight: Font.Weight = .light
    }
    struct Small15 {
        static let font = Font.custom("Montserrat-Regular", size: 18)
        static let color = Color.black
        static let weight: Font.Weight = .bold
    }
    
    // Custom Text Style with specific sizes and colors
    struct Custom {
        static func customFont(fontName: String, size: CGFloat, color: Color) -> Font {
            return Font.custom(fontName, size: size)
        }
    }
    struct Small18 {
        static let font = Font.custom("Montserrat-Black", size: 18) // 800 weight = Black
        static let color = Color.black
        static let weight: Font.Weight = .black
        static let lineHeight: CGFloat = 24
        static let letterSpacing: CGFloat = 0
    }
    struct Small10 {
        static let font = Font.custom("Montserrat-Bold", size: 10) // 700 weight = Bold
        static let color = Color.black
        static let weight: Font.Weight = .bold
        static let lineHeight: CGFloat = 24
        static let letterSpacing: CGFloat = 0
    }
    struct SmallBold10 {
        static let font = Font.custom("Montserrat-Bold", size: 10) // 700 weight = Bold
        static let color = Color.black
        static let weight: Font.Weight = .bold
        static let lineHeight: CGFloat = 20 // Line height as per your requirement (in pixels)
        static let letterSpacing: CGFloat = 0 // Letter spacing as per your requirement
    }
    struct Medium20 {
        static let font = Font.custom("Montserrat-Medium", size: 20) // 500 weight = Medium
        static let color = Color.black
        static let weight: Font.Weight = .medium
        static let lineHeight: CGFloat = 20
        static let letterSpacing: CGFloat = 0
    }
    struct Bold16 {
        static let font = Font.custom("Montserrat-Bold", size: 16)
        static let color = Color.black
        static let weight: Font.Weight = .bold
        static let lineHeight: CGFloat = 20
        static let letterSpacing: CGFloat = 0
    }
    struct black36 {
        static let font = Font.custom("Montserrat-Bold", size: 36) // Montserrat font with Bold weight
        static let color = Color.black
        static let weight: Font.Weight = .bold
        static let lineHeight: CGFloat = 24 // Line height as per your requirement
        static let letterSpacing: CGFloat = 0 // Letter spacing as per your requirement
    }
    struct Medium16 {
        static let font = Font.custom("Montserrat", size: 16) // Montserrat font with 16px size
        static let color = Color.black // Black color for the text
        static let weight: Font.Weight = .semibold // 600 weight for the font
        static let lineHeight: CGFloat = 29 // Line height in pixels
        static let letterSpacing: CGFloat = 0 // No letter spacing
    }
    
    struct Medium24 {
        static let font = Font.custom("Montserrat", size: 24) // Montserrat font with 24px size
        static let color = AppColors.primary // Black color for the text
        static let weight: Font.Weight = .bold // 700 weight for the font
        static let lineHeight: CGFloat = 20 // Line height in pixels (Cap height)
        static let letterSpacing: CGFloat = 0 // No letter spacing
    }
    struct Medium24Bold {
        static let font = Font.custom("Montserrat", size: 24) // Montserrat font with 24px size
        static let color = AppColors.primary // Black color for the text
        static let weight: Font.Weight = .bold // 700 weight for the font
        static let lineHeight: CGFloat = 20 // Line height in pixels (Cap height)
        static let letterSpacing: CGFloat = 0 // No letter spacing
    }
    
    struct Medium14 {
        static let font = Font.custom("Montserrat", size: 14) // Montserrat font with 14px size
        static let color = AppColors.primary // Primary color for the text
        static let weight: Font.Weight = .regular // 400 weight for the font
        static let lineHeight: CGFloat = 18 // Line height in pixels
        static let letterSpacing: CGFloat = 0 // No letter spacing
    }
    
    
    struct MediumBobble {
        static let font = Font.custom("BubbleBobble", size: 24) // Montserrat font with 14px size
        static let color = Color.black // Primary color for the text
        static let weight: Font.Weight = .regular // 400 weight for the font
        static let lineHeight: CGFloat = 18 // Line height in pixels
        static let letterSpacing: CGFloat = 0 // No letter spacing
    }
    struct Medium22 {
        static let font = Font.custom("Montserrat", size: 22) // Montserrat font with 22px size
        static let color = AppColors.successColour // Primary color for the text
        static let weight: Font.Weight = .medium // Font weight 500
        static let lineHeight: CGFloat = 44 // Line height in pixels (44px)
        static let letterSpacing: CGFloat = 0 // No letter spacing
        static let textAlign: TextAlignment = .center // Center text alignment
    }
    struct small14 {
        static let font = Font.custom("Montserrat", size: 14) // Montserrat font with 22px size
        static let color = AppColors.successColour // Primary color for the text
        static let weight: Font.Weight = .medium // Font weight 500
        static let lineHeight: CGFloat = 22 // Line height in pixels (44px)
        static let letterSpacing: CGFloat = 0 // No letter spacing
        static let textAlign: TextAlignment = .center // Center text alignment
    }
    
    struct small12 {
        static let font = Font.custom("Montserrat", size: 12) // Montserrat font with 22px size
        static let color = AppColors.successColour // Primary color for the text
        static let weight: Font.Weight = .regular // Font weight 500
        static let lineHeight: CGFloat = 22 // Line height in pixels (44px)
        static let letterSpacing: CGFloat = 0 // No letter spacing
        static let textAlign: TextAlignment = .center // Center text alignment
    }
    
}
