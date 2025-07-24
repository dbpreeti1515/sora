//
//  InputField.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 26/06/25.
//
import SwiftUI


// MARK: - InputField View
struct InputField: View {
    var icon: String
    var placeholder: String
    var fieldType: FieldType
    @Binding var text: String
    var isSecure: Bool = false
    var fontSize: CGFloat = 16
    var keyboardType: UIKeyboardType = .default
    @State private  var characterLimit: Int? = nil

    let width = UIScreen.main.bounds.width
    @Binding var validationMessage: String
    @Binding var validationField: FieldType

    @State private var isPasswordVisible = false
    
    var body: some View {
        VStack(alignment:.leading, spacing: 4) {
            HStack(spacing: 0) {
                Group {
                    if isSecure && !isPasswordVisible {
                        SecureField(text: $text) {
                            MyMontserratText(text: placeholder, fontSize: width * 0.0375, color: AppColors.placeholderColor, fontWeight: .medium)
                        }
                        .keyboardType(keyboardType)
                        .frame(height: width * 0.16)
                    } else {
                        TextField(text: Binding(
                            get: { text },
                            set: {
//                                if let limit = characterLimit, $0.count > limit {
//                               // isCharacterLimitExceeded = true
//                                    if fieldType == .fullName {
//                                        text = String($0.prefix(limit))
//                                        validationMessage = LocalizationManager.shared.currentLanguage == "en" ? "Please limit your input to \(characterLimit ?? 0) characters." : "الرجاء تحديد المدخلات إلى \(characterLimit ?? 0) حرفًا."
//                                    }
//                                   
//                            } else {
//                                validationMessage = ""
//                                text = $0
//                              //  isCharacterLimitExceeded = false
//                            }
                                text = characterLimit != nil ? String($0.prefix(characterLimit!)) : $0
                               
                            }
                        )) {
                            MyMontserratText(text: placeholder, fontSize: width * 0.0375, color: AppColors.placeholderColor, fontWeight: .medium)
                        }
                        .onChange(of: text) { oldValue,newValue in
                            if fieldType == .fullName {
                                let filtered = newValue.filter { $0.isLetter || $0.isWhitespace }
                                if filtered != newValue {
                                    text = filtered
                                }
                            }
                        }
                        .keyboardType(keyboardType)
                        .frame(height: width * 0.16)
                    }
                }
                .tint(AppColors.primary)
                .font(.custom("Montserrat", size: width * 0.04))
                .fontWeight(.medium)
                .padding(.leading ,20)

                if isSecure {
                    Button(action: {
                        isPasswordVisible.toggle()
                    }) {
                        Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(AppColors.primary)
                    }
                    .padding(.trailing, 12)
                } else {
                    Image(icon)
                        .foregroundColor(AppColors.primary)
                        .scaledToFit()
                        .frame(width: width * 0.054, height: width * 0.054)
                        .padding(.trailing, 12)
                }
            }
            .background(AppColors.textFieldBgColor)
            .cornerRadius(width * 0.053)
            .overlay(
                RoundedRectangle(cornerRadius: width * 0.053)
                    .stroke(validationField == fieldType ? Color.red : (text.isEmpty ? Color.clear : AppColors.secondary), lineWidth: validationField == fieldType ? 1 : (text.isEmpty ? 0 : 1))
            )
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
            .frame(height: width * 0.16)

            if validationField == fieldType  {
                MyMontserratText(text: validationMessage, fontSize: width * 0.03, color: .red, fontWeight: .medium)
                    .padding(.leading, 12)
            }
        }
        .onAppear(perform: {
//            if fieldType == .fullName  {
//                characterLimit = 25
//            }
        })
        .animation(.easeInOut(duration: 0.3), value: text)
    }
}

#Preview {
    LoginView()
}


enum FieldType {
    case email,
         password,
         confirmPassword,
         fullName,
         phoneNumber,
         govervorateCity,
         area,
         blocks,
         streets,
         housenumber,
         additionalDetails,
         none
}

// MARK: - Helper Extension for Custom Placeholder Text (If not already in your project)


// MARK: - CornerRadius Extension (If not already in your project)
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

