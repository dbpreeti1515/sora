//
//  SelectLanguageView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 02/07/25.
//
import SwiftUI

// MARK: - SelectLanguageView
struct SelectLanguageView: View {
    // @Binding var isShowing = false // This is typically managed by the presenter (e.g., .sheet)
                                     // You can keep it if you have a custom presentation logic
    @Environment(\.dismiss) private var dismiss // For dismissing the sheet/modal

    // Access screen dimensions for proportional sizing
    private let screenWidth = UIScreen.main.bounds.width
    private let screenHeight = UIScreen.main.bounds.height

    @StateObject var localizationManager = LocalizationManager.shared // Assuming this is correctly set up
    @State private var selectedLanguage: Language // Initialize in init based on current language

    // MARK: Language Enum
    enum Language: String, CaseIterable, Identifiable {
        case english = "English"
        case arabic = "عربي"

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

    // MARK: Initialization
    init() {
        // Initialize selectedLanguage based on the current app language
        _selectedLanguage = State(initialValue: LocalizationManager.shared.currentLanguage == "ar" ? .arabic : .english)
    }

    // MARK: Body
    var body: some View {
        VStack {
            // Pushes the content (VStack below) to the bottom of the screen
            Spacer()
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
                    }) {
                        Image("imgCancel") // SF Symbol for close
                            .resizable()
                            .scaledToFit()
                            .frame(width: screenWidth * 0.06, height: screenWidth * 0.06, alignment: .center) // Proportional size
                    }
                }
                .padding(.top, 20)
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
                                    .frame(width: screenWidth * 0.09, height: screenWidth * 0.09) // Flag size
                                    .clipShape(Circle()) // Clip to circle for round flags
                                    .overlay(
                                        Circle() // Add a subtle border for flags
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 0.5)
                                    )

                                MyMontserratText(
                                    text: language.rawValue,
                                    fontSize: screenWidth * 0.04, // Adjust font size for language names
                                    color: .black, // Language text color
                                    fontWeight: .medium
                                )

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
                                .padding(.leading, screenWidth * 0.15) // Indent divider to align with text
                               // .padding(.trailing, 20) // Align trailing edge
                        }
                    }
                }
            


                // MARK: Continue Button
                CustomButton(title: "Save", fontWeight: .bold) {
                    print("Selected language: \(selectedLanguage.rawValue)")
                    localizationManager.changeLanguage(to: selectedLanguage.languageCode)
                    dismiss() // Dismiss the sheet after changing language
                }
                .padding(.bottom, 20)
              
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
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
        .background(Color.black.opacity(0.4).ignoresSafeArea())
        

    }
}


#Preview {
    SelectLanguageView()
}
