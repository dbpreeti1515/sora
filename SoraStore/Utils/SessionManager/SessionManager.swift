//
//  SessionManager.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 10/06/25.
//

import Foundation
import Security

final class SessionManager {
    static let shared = SessionManager()
    private let userDefaults = UserDefaults.standard

    // MARK: - Keys
    private let loginKey = "isLoggedIn"
    private let tokenKey = "authToken"
    private let userIdKey = "userId"
    private let isGuestKey = "isGuestLogin"
    private let guestUserIdKey = "guestUserId"
    private let deviceTokenKey = "deviceTokenID"
    private let firstTimeInstallKey = "firstTimeInstall"
    private let tabBarColorKey = "tabBarColor"
    
    private init() {}

    // MARK: - Real Login
    var isfirstTimeInstall: Bool {
        get { userDefaults.bool(forKey: firstTimeInstallKey) }
        set { userDefaults.set(newValue, forKey: firstTimeInstallKey) }
    }
    var isLoggedIn: Bool {
        get { userDefaults.bool(forKey: loginKey) }
        set { userDefaults.set(newValue, forKey: loginKey) }
    }
    
    var deviceToken: String? {
        get { userDefaults.string(forKey: deviceTokenKey) }
        set { userDefaults.set(newValue, forKey: deviceTokenKey) }
    }
    
    var tabBarViewColor: String? {
       get { userDefaults.string(forKey: tabBarColorKey) }
       set { userDefaults.set(newValue, forKey: tabBarColorKey) }
   }
   

    var userId: String? {
        get { userDefaults.string(forKey: userIdKey) }
        set { userDefaults.set(newValue, forKey: userIdKey) }
    }

    // MARK: - Guest Login
    var isGuest: Bool {
        get { userDefaults.bool(forKey: isGuestKey) }
        set { userDefaults.set(newValue, forKey: isGuestKey) }
    }

    var guestUserId: String? {
        get { userDefaults.string(forKey: guestUserIdKey) }
        set { userDefaults.set(newValue, forKey: guestUserIdKey) }
    }

    func createGuestSession() {
        isGuest = true
        isLoggedIn = false
        userId = nil
        guestUserId = "guest-\(UUID().uuidString)"
    }

    // MARK: - Combined Login State
    var isAuthenticated: Bool {
        return isLoggedIn || isGuest
    }

    // MARK: - Token Storage (Keychain)
    func saveToken(_ token: String) {
        let data = Data(token.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    func getToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        if status == errSecSuccess, let data = item as? Data {
            return String(data: data, encoding: .utf8)
        }
        return nil
    }

    func deleteToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: tokenKey
        ]
        SecItemDelete(query as CFDictionary)
    }

    // MARK: - Logout
    func logout() {
        deleteToken()
        deviceToken = nil
        isLoggedIn = false
        userId = nil
        isGuest = false
        guestUserId = nil
    }
}



// Example Usage
// Real user Login
//        SessionManager.shared.isLoggedIn = true
//        SessionManager.shared.userId = "123"
//        SessionManager.shared.saveToken("your_token_here")

    // Geust Login
//        SessionManager.shared.createGuestSession()
//        print("Guest User ID: \(SessionManager.shared.guestUserId ?? "N/A")")

// Check Login Status:

            //if SessionManager.shared.isAuthenticated {
            //    if SessionManager.shared.isGuest {
            //        print("Logged in as guest: \(SessionManager.shared.guestUserId ?? "")")
            //    } else {
            //        print("Logged in user ID: \(SessionManager.shared.userId ?? "")")
            //    }
            //}


// SessionManager.shared.logout()
