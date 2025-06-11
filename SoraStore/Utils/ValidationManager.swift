//
//  ValidationManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 10/06/25.
//

import Foundation
import SwiftUI

final class ValidationManager {
    static let shared = ValidationManager()
    @StateObject var localizationManager = LocalizationManager.shared
    private init() {} // Prevent external instantiation

    // MARK: - Email Validation
    func isValidEmail(_ email: String) -> Bool {
        // Basic email regex
        let emailRegEx = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        let predicate = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return predicate.evaluate(with: email)
    }
    
    func isValidPassword(_ password: String) -> Bool {
        // Minimum 6 characters, at least 1 letter and 1 number
        let regex = "^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d]{6,}$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: password)
    }
    
    // Method to apply language from query parameter (for one-time access)
    func addLanguageFromQuery(_ endPoint: String) -> String {
           // Get the current URL's query string (or any method to retrieve the URL)
        return "\(endPoint)?lang=\(localizationManager.currentLanguage)"
    }
}
