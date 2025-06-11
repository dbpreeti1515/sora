//
//  RouteView.swift
//  SoraStore
//
//  Created by Trilok Shivhare on 29/05/25.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab = 0
    var body: some View {
        switch appState.currentRoute {
        case .splash:
            SplashView()
                .onAppear {
               // Simulate delay for splash
               DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                   appState.updateRouteBasedOnSession()
               }
           }
        case .onboarding:
            OnboardingView()
        case .home:
            BottomNavBar(selectedTab: $selectedTab)
        case .changeAccount:
            ChangeAccount()
        case .login:
            LoginView()
        case .createAccount:
            CreateAccountView()
        case .guestHome:
            BottomNavBar(selectedTab: $selectedTab)
        }
    }
}
