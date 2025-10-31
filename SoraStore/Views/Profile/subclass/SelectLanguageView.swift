//
//  SelectLanguageView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import SwiftUI


struct SelectLanguageView: View {
   
    @Binding var showModal: Bool
    var handle:((_ status:Bool?)->Void)?
    
    @Environment(\.dismiss) private var dismiss // For dismissing the sheet/modal

    // Access screen dimensions for proportional sizing
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height
    @StateObject private var viewModel = UserProfileVideModel()
    @StateObject private var homeViewModel = HomeViewModel()
    @StateObject var localizationManager = LocalizationManager.shared // Assuming this is correctly set up
    @State private var selectedLanguage: Language // Initialize in init based on current language

    // MARK: Language Enum
    enum Language: String, CaseIterable, Identifiable {
        case english = "English"
        case arabic = "العربية"

        var id: String { rawValue }

        var flagImageName: String {
            switch self {
            case .english:
                return ImageUtils.CountryFlag.English_flag // Ensure this asset is in your project
            case .arabic:
                return ImageUtils.CountryFlag.United_Arab_Emirates // Ensure this asset is in your project
            }
        }

        var languageCode: String {
            switch self {
            case .english:
                return "en"
            case .arabic:
                return "ar"
            }
        }
    }

    init(showModal: Binding<Bool>, handle: ((_ status: Bool?) -> Void)? = nil) {
        let initialLang = LocalizationManager.shared.currentLanguage == "ar" ? Language.arabic : Language.english
        _selectedLanguage = State(initialValue: initialLang)
        self._showModal = showModal
        self.handle = handle
    }

    // MARK: Body
    var body: some View {
        ZStack(alignment: .bottom) {
            AppColors.presentViewColor.opacity(0.2)
                         .ignoresSafeArea() // Extends across safe areas
                      
            // Pushes the content (VStack below) to the bottom of the screen
          //  Spacer()
            VStack { // Spacing between header, language options, and button
               
                HStack {
                    MyMontserratText(
                        text: "Select Language",
                        fontSize: screenWidth * 0.045, // Proportional font size
                        color: AppColors.primary, // Using your AppColors.primary
                        fontWeight: .bold
                    )

                    Spacer() // Pushes the title to the left and button to the right

                    Button(action: {
                        dismiss() // Dismiss the sheet/modal
                        showModal = false
                    }) {
                        Image("imgCancel") // SF Symbol for close
                            .resizable()
                            .scaledToFit()
                            .frame(width: screenWidth * 0.06, height: screenWidth * 0.06, alignment: .center) // Proportional size
                    }
                }
                .padding(.top, 16)
                .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
                
                // Top padding for the header (adjust as needed)


                // MARK: Language Options List
                VStack(spacing: 0) { // Set spacing to 0 here to make dividers abut items
                    ForEach(Language.allCases) { language in
                        Button(action: {
                            selectedLanguage = language // Update selected language
                        }) {
                            HStack {
                                Image(language.flagImageName) // Flag image
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: screenWidth * 0.064)
                                    .padding(.bottom , screenWidth * 0.0227)
                                    .padding(.top , screenWidth * 0.0227)
                                    
//                                MyMontserratText(
//                                    text: selectedLanguage == "English" ? "🇺🇸" : "🇰🇼",
//                                    fontSize: screenWidth * 0.064, // Adjust font size for language names
//                                    color: .black, // Language text color
//                                    fontWeight: .medium
//                                )
//
//                                MyMontserratText(
//                                    text: language.rawValue,
//                                    fontSize: screenWidth * 0.064, // Adjust font size for language names
//                                    color: .black, // Language text color
//                                    fontWeight: .medium
//                                )

                                Spacer() // Pushes text to left, checkmark to right

                                if selectedLanguage == language {
                                    Image("imgCheckLang") // Checkmark icon
                                        .foregroundColor(AppColors.primary) // Use your primary color for checkmark
                                        .font(.system(size: screenWidth * 0.05)) // Proportional size
                                }
                            }
                            //.padding(.horizontal, 20) // Horizontal padding for each language row
                            .padding(.vertical, 12) // Vertical padding for each language row
                            .contentShape(Rectangle()) // Make entire row tappable
                        }
                        .buttonStyle(PlainButtonStyle()) // To remove default button styling effects

                        // Divider between language options, but not after the last one
                        if language != Language.allCases.last {
                            Divider()
                                .frame(height: 0.5) // Set height
                                .background(AppColors.cartBorderColor)
                        }
                    }
                }  .environment(\.layoutDirection, localizationManager.currentLanguage == "ar" ? .rightToLeft : .leftToRight)
            

                // MARK: Continue Button
                CustomButton(title: "Save", fontWeight: .bold) {
                    print("Selected language: \(selectedLanguage.rawValue)")
                    
                    if selectedLanguage.languageCode == localizationManager.currentLanguage {
                        
                    } else {
                        localizationManager.changeLanguage(to: selectedLanguage.languageCode)
                       Task {
                           await homeViewModel.fetchAllData()
                           await viewModel.updateLanguage(to:selectedLanguage.languageCode) { status, mesage in
                               handle?(true)
                           }
                       }
                    }
                    showModal = false
                    dismiss() // Dismiss the sheet after changing language
                }
                .padding(.bottom, 20)
              
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(width: UIScreen.main.bounds.width) // Adjust width as needed
            .background(Color.white)
            .cornerRadius(40)
            .shadow(radius: 10)
        }
        .onTapGesture {
            dismiss()
        }
        .transition(.opacity)
                //.animation(.easeInOut, value: isShowingDeleteConfirmation)
        .edgesIgnoringSafeArea(.bottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity) // Make the VStack fill the screen to allow Spacer to work
     

    }
    
}


#Preview {
    SelectLanguageView(showModal: .constant(true))
}
