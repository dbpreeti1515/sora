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
        case .onboarding:
            OnboardingView()
        case .home:
            BottomNavBar(selectedTab: $selectedTab)
        }
    }
}
