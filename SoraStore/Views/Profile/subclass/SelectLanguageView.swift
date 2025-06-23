//
//  SelectLanguageView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import SwiftUI


struct SelectLanguageView: View {
    let h = UIScreen.main.bounds.height
    @Environment(\.dismiss) private var dismiss
    @StateObject var localizationManager = LocalizationManager.shared
    @State private var selectedLanguage: Language = .english
    
    @StateObject private var viewModel = UserProfileVideModel()
    
    private let w = UIScreen.main.bounds.width
    
    enum Language: String, CaseIterable, Identifiable {
        case english = "English"
        case arabic = "عربي"
        
        var id: String { rawValue }
        
        var flagImageName: String {
            switch self {
            case .english:
                return ImageUtils.CountryFlag.English_flag  // Add this asset in your project
            case .arabic:
                return ImageUtils.CountryFlag.United_Arab_Emirates // Add this asset in your project
            }
        }
        
        var languageCode: String {
            switch self {
            case .english:
                return "en" // Add this asset in your project
            case .arabic:
                return "ar" // Add this asset in your project
            }
        }
        
    }
    
    init() {
        let current = LocalizationManager.shared
        _selectedLanguage = State(initialValue: current.currentLanguage == "ar" ? .arabic : .english)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Header with title and close button
            HStack {
                MyMontserratText(text: "Select Language",
                                 fontSize: w * 0.045,
                                 color: AppColors.primary,fontWeight: .bold )
                
                Spacer()
                
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.gray)
                        .font(.system(size: w * 0.06, weight: .semibold))
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            Divider()
            
            // Language options
            VStack(spacing: 15) {
                ForEach(Language.allCases) { language in
                    Button(action: {
                        selectedLanguage = language
                    }) {
                        HStack {
                            Image(language.flagImageName)
                                .resizable()
                                .frame(width: w*0.1, height: w*0.1)
                                .clipShape(RoundedRectangle(cornerRadius: w*0.05))
                            MyMontserratText(text:language.rawValue,fontWeight: .medium)

                            Spacer()
                            
                            if selectedLanguage == language {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color.green)
                                    .font(.system(size: w * 0.06))
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    if language != Language.allCases.last {
                        Divider()
                            .padding(.leading, 50)
                    }
                }
            }
            
            Spacer()
            
            // Continue button
            
            CustomButton(title: "Continue") {
                print("Selected language: \(selectedLanguage.rawValue)")
                if selectedLanguage == .english {
                    localizationManager.changeLanguage(to: "en")
                    Task {
                        await viewModel.updateLanguage(to: "en") { status, message in
                            print(message)
                        }
                    }
                } else {
                    localizationManager.changeLanguage(to: "ar")
                    Task {
                        await viewModel.updateLanguage(to: "ar") { status, message in
                            print(message)
                        }
                    }
                }
                dismiss()
            }
        }
      
        .presentationDetents([.fraction(0.45)]) // iOS 16+ sheet height control
        .background(Color.white)
        .cornerRadius(25)
        .padding()
        

    }
    
    func updateLanguage() {
      
    }
    
    
    
   
}
