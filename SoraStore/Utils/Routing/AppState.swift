//
//  AppState.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 29/05/25.
//
import Combine

class AppState: ObservableObject {
    // Initial route is splash
    @Published var currentRoute: AppRoute = .splash
    
    func updateRouteBasedOnSession() {
         if SessionManager.shared.isLoggedIn {
             currentRoute = .home
         } else if SessionManager.shared.isGuest {
             currentRoute = .guestHome
         } else {
             currentRoute = .onboarding
         }
     }
    
    
    func logoutAndReset() {
        SessionManager.shared.logout()
        currentRoute = .onboarding
    }

}
