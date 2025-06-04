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
}
