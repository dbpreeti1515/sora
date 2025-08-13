import SwiftUI

// Define your color palette in one place for easy reuse across your app
struct AppColors {
    // Primary color
    
    static let primary = Color(#colorLiteral(red: 0.541, green: 0.298, blue: 0.243, alpha: 1)) // #8A4C3D
    static let presentViewColor = Color(hex: "#1C0F0C").opacity(0.7) // #8A4C3D
    static let primaryLight = Color(.sRGB, red: 138/255, green: 76/255, blue: 61/255, opacity: 26/255) // #8A4C3D1A
    
    // Secondary color (example gold)
    static let secondary = Color(#colorLiteral(red: 0.902, green: 0.678, blue: 0.408, alpha: 1)) // #E5AD66
    
    static let screenBg = Color(hex: "FFFDF9")
    
    // Background color (light gray)
    static let background = Color(#colorLiteral(red: 0.973, green: 0.973, blue: 0.973, alpha: 1)) // #F7F7F7
    
    static let secondaryText = Color(hex: "#928C8A") // #928C8A
    static let threeText = Color(hex: "#1C0F0CB2").opacity(0.7) // #928C8A
    
    // rgba(181, 131, 83, 0.05)
   // #B583530D
   //  static let textFieldBgColor = Color(.sRGB, red: 181/255, green: 131/255, blue: 83/255, opacity: 0.05)
    static let textFieldBgColor = Color(hex: "#B58353").opacity(0.05)
    
    static let lightgreen = Color(.sRGB,
                      red: 7 / 255,
                      green: 189 / 255,
                      blue: 116 / 255,
                      opacity: 13 / 255) // Alpha = 13/255

    // New color #F75555
    static let customRed = Color(.sRGB, red: 247/255, green: 85/255, blue: 85/255, opacity: 1.0)
    static let customBrown = Color(red: 181/255, green: 131/255, blue: 83/255)
    
    
    static let buttonBgLightColor = Color(hex: "#FFF7F2")
    
    //#F6F1EF
    static let bgPriceColor = Color(hex: "#F6F1EF")
    
    static let lightblue = Color(.sRGB,
                     red: 0 / 255,
                     green: 111 / 255,
                     blue: 238 / 255,
                     opacity: 1)
    static let extralightBlue = Color(.sRGB,
                      red: 0 / 255,
                      green: 111 / 255,
                      blue: 238 / 255,
                      opacity: 26 / 255) // Alpha = 26/255
    
    //#07BD74
    static let buttonwhatsAppColor = Color(hex: "#07BD74")
    
    static let redColor = Color(hex: "#DB5A5A")
    static let customColorBlack = Color(red: 28/255, green: 15/255, blue: 12/255, opacity: 0.7)
   
    static let placeholderColor = Color(hex: "#1C0F0C").opacity(0.7)
    
    static let cartBgColor = Color(hex: "#F6F1EF")
    static let priceColor = Color(hex: "#1C0F0CB2")
    static let discountColor = Color(hex: "#1C0F0CB2").opacity(0.7)
    static let discountPreColor = Color.red.opacity(0.7)
    static let cartBorderColor =  Color(hex: "#8A4C3D1A").opacity(0.1)
    
   // static let bgColor = Color(hex: "")

    // New yellow color #FACC15
    static let brightYellow = Color(.sRGB, red: 250/255, green: 204/255, blue: 21/255, opacity: 1.0) // #FACC15

    // Text color (dark gray)
    static let text = Color(#colorLiteral(red: 0.192, green: 0.192, blue: 0.192, alpha: 1)) // #
    static let categoryGold = Color(.sRGB, red: 250/255, green: 218/255, blue: 122/255, opacity: 1.0) // #FFFAF1
    static let categoryPurple = Color(.sRGB, red: 183/255, green: 177/255, blue: 242/255, opacity: 1.0) // #F9F8FF
    static let categoryPink = Color(.sRGB, red: 253/255, green: 183/255, blue: 234/255, opacity: 1.0) // #FEF8F8
    static let categoryGreen = Color(.sRGB, red: 208/255, green: 232/255, blue: 197/255, opacity: 1.0) // #F6FFF2
    static let categoryLavender = Color(.sRGB, red: 229/255, green: 217/255, blue: 242/255, opacity: 1.0) // #FFF7F7
    static let categoryYellow = Color(.sRGB, red: 255/255, green: 175/255, blue: 23/255, opacity: 1.0) // #FFAF17
    static let successColour = Color(.sRGB, red: 7/255, green: 189/255, blue: 116/255, opacity: 1.0) // rgba(7, 189, 116, 1)
    static let lightYelloColour = Color(.sRGB, red: 138/255, green: 76/255, blue: 61/255, opacity: 0.1)
    static let lightgolden = Color(.sRGB,
                                        red: 181 / 255,
                                        green: 131 / 255,
                                        blue: 83 / 255,
                                        opacity: 1)
}


// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        
        let r, g, b, a: UInt64
        
        switch hex.count {
        case 6: // RGB (24-bit)
            (r, g, b, a) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF, 255)
        case 8: // ARGB (32-bit)
            (r, g, b, a) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (0, 0, 0, 255) // Default to black if invalid hex
        }
        
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

extension Color {
    static var random: Color {
        return Color(
            red: Double.random(in: 0.2...1),
            green: Double.random(in: 0.2...1),
            blue: Double.random(in: 0.2...1)
        )
    }
}
