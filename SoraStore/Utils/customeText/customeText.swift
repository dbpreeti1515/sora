//
//  customeText.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 26/05/25.
//

import SwiftUI

// TextDecoration enum for underline/strikethrough styles

struct MyMontserratText: View {
    @StateObject private var localizationManager = LocalizationManager.shared
    var text: String
    var fontSize: CGFloat = 16
    var color: Color = .black
    var fontWeight: Font.Weight = .regular
    var lineSpacing: CGFloat? = nil
    var maxLines: Int? = nil
    var textAlign: TextAlignment = .leading
    var decoration: TextDecoration = .none
    var isItalic: Bool = false  // New flag for italic font
    var heights: CGFloat? = nil
    var widths: CGFloat? = nil
    var body: some View {
        Text(localizationManager.currentLanguage == "en" ? text : Bundle.localizedString(forKey: text))
            .font(.custom(isItalic ? "Montserrat-Italic" : "Montserrat", size: fontSize))
            .fontWeight(fontWeight)
            .foregroundColor(color)
            .multilineTextAlignment(textAlign)
            .lineSpacing(lineSpacing ?? 0)
            .lineLimit(maxLines)
            .truncationMode(.tail)
            .modifier(TextDecorationModifier(decoration: decoration))
            .frame(width: widths, height: heights)
    }
    enum TextDecoration {
        case none
        case underline
        case strikethrough
        case both
    }

    // Modifier to apply text decorations
    struct TextDecorationModifier: ViewModifier {
        let decoration: TextDecoration

        func body(content: Content) -> some View {
            switch decoration {
            case .none:
                return AnyView(content)
            case .underline:
                return AnyView(content.underline())
            case .strikethrough:
                return AnyView(content.strikethrough())
            case .both:
                return AnyView(content.underline().strikethrough())
            }
        }
    }

    }


