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
   
    private init() {} // Prevent external instantiation

    // MARK: - Email Validation
    func isValidEmail(_ email: String) -> Bool {
        // Basic email regex
        let emailRegEx = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        let predicate = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return predicate.evaluate(with: email)
    }
    
//    func isValidPassword(_ password: String) -> Bool {
//        // Minimum 6 characters, at least 1 letter and 1 number
//        let regex = "^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d]{6,}$"
//        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: password)
//    }
    func isValidPassword(_ password: String) -> Bool {
        let regex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d)(?=.*[!@#$%^&*(),.?\":{}|<>])[A-Za-z\\d!@#$%^&*(),.?\":{}|<>]{8,16}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
        return predicate.evaluate(with: password)
    }
    
    func openWhatsApp(phoneNumber: String, message: String) {
           let baseURL = "https://wa.me/\(phoneNumber)"
           let encodedMessage = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
           let fullURLString = "\(baseURL)?text=\(encodedMessage)"
           
           if let url = URL(string: fullURLString), UIApplication.shared.canOpenURL(url) {
               UIApplication.shared.open(url)
           } else {
               print("❌ WhatsApp is not installed or URL is invalid.")
           }
       }
    
    func hideKeyboard() {
       UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
   }
    

}


extension String {
    func removeSpaces() -> String {
        return self.replacingOccurrences(of: " ", with: "")
    }
}


extension Encodable {
    func toJSON() -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted // Optional: for formatted JSON output
        do {
            let jsonData = try encoder.encode(self)
            return String(data: jsonData, encoding: .utf8)
        } catch {
            print("Error encoding to JSON: \(error)")
            return nil
        }
    }
}

extension String {
    static func localized(_ key: String, _ args: CVarArg...) -> String {
        let format = NSLocalizedString(key, comment: "")
        return String(format: format, arguments: args)
    }
}


extension Dictionary where Key == String {
    /// Converts the dictionary to a JSON string.
    /// - Parameter prettyPrinted: If true, formats the JSON with indentation. Defaults to true.
    /// - Returns: A JSON string representation of the dictionary, or nil if conversion fails.
    func toJSONString(prettyPrinted: Bool = true) -> String? {
        do {
            let options: JSONSerialization.WritingOptions = prettyPrinted ? .prettyPrinted : []
            let jsonData = try JSONSerialization.data(withJSONObject: self, options: options)
            return String(data: jsonData, encoding: .utf8)
        } catch {
            print("Error converting dictionary to JSON: \(error)")
            return nil
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
