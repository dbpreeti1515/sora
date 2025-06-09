//
//  RoundedTextField.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//
import SwiftUI

struct RoundedTextField: View {
    var placeholder: String
    @Binding var text: String
    let width = UIScreen.main.bounds.width
    @State private var value:CGFloat = 0
    var body: some View {
        HStack {
            TextField(placeholder, text: $text)
                .font(.custom("Montserrat", size: width * 0.04))
                .padding()
        }
        .frame(height: width * 0.16)
        .background(AppColors.secondary.opacity(0.09))
        
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.secondary, lineWidth: text.isEmpty ? 0 : 1 )
        )
        .animation(.easeInOut(duration: 0.2), value: text)
      
    }
}

struct RoundedTextField_Previews: PreviewProvider {
    @State static var sampleText = ""

    static var previews: some View {
        Group {
            RoundedTextField(placeholder: "Enter text", text: $sampleText)
        }
        .previewLayout(.sizeThatFits)
    }
}
