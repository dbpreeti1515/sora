//
//  SelectLanguageView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import SwiftUI


struct SelectLanguageView: View {
    @Binding var showModal: Bool
    let h = UIScreen.main.bounds.height
    @Environment(\.dismiss) private var dismiss
    @StateObject var localizationManager = LocalizationManager.shared
    @State private var selectedLanguage: Language = .english
    
    @StateObject private var viewModel = UserProfileVideModel()
    
   // private let w = UIScreen.main.bounds.width
    // Access screen dimensions for proportional sizing
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height
    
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
    
    init(showModal: Binding<Bool>) {
        let initialLang = LocalizationManager.shared.currentLanguage == "ar" ? Language.arabic : Language.english
        _selectedLanguage = State(initialValue: initialLang)
        self._showModal = showModal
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
                        .font(.system(size: screenWidth * 0.06, weight: .semibold))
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
                            Image(language.flagImageName) // Flag image
                                .resizable()
                                .scaledToFit()
                                .frame(height: screenWidth * 0.064)
                                .padding(.bottom , screenWidth * 0.0427)
                                .padding(.top , screenWidth * 0.0427)
                           // MyMontserratText(text:language.rawValue,fontWeight: .medium)

                            Spacer()
                            
                            if selectedLanguage == language {
                                Image("imgCheckLang") // Checkmark icon
                                    .foregroundColor(AppColors.primary) // Use your primary color for checkmark
                                    .font(.system(size: screenWidth * 0.05)) //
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
      
        .onTapGesture {
            dismiss()
        }
        .transition(.opacity)
                //.animation(.easeInOut, value: isShowingDeleteConfirmation)
        .edgesIgnoringSafeArea(.bottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity) // Make the VStack fill the screen to allow Spacer to work
        .background(    Color.black.opacity(0.2)
            .ignoresSafeArea()
            .background(.ultraThinMaterial) // Adds blur
            .transition(.opacity)
        )
        

    }
    
    func updateLanguage() {
      
    }
 
}
