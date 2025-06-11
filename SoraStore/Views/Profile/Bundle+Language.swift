//
//  Bundle+Language.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 05/06/25.
//


import SwiftUI
import Combine

class LocalizationManager: ObservableObject {
    static let shared = LocalizationManager()

    @Published var currentLanguage: String {
        didSet {
            UserDefaults.standard.set(currentLanguage, forKey: "app_language")
        }
    }
    
    init() {
        // Load the current language setting (defaults to English)
        self.currentLanguage = UserDefaults.standard.string(forKey: "app_language") ?? "en"
    }

    // Method to change the app's language
    func changeLanguage(to language: String) {
        currentLanguage = language
        Bundle.setLanguage(language)
    }
    
}

extension Bundle {
    private static var bundle: Bundle?

    static func setLanguage(_ language: String) {
        guard let path = Bundle.main.path(forResource: language, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return }

        Bundle.bundle = bundle
    }

    static func localizedString(forKey key: String) -> String {
        return Bundle.bundle?.localizedString(forKey: key, value: nil, table: nil) ?? key
    }
}
