//
//  LoaderView.swift
//  demoApp
//
//  Created by Pratibha&Pramod on 10/06/25.
//

import SwiftUI

final class LoaderManager: ObservableObject {
    static let shared = LoaderManager()

    @Published var isLoading: Bool = false
    @Published var message: String = "loader"
    @State var overlayOpacity: Double = 0.8
    private init() {}

    func show(message: String = "loader") {
        DispatchQueue.main.async {
            self.message = message
            self.isLoading = true
            self.overlayOpacity = 0.8
        }
    }

    func hide() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { // Increased initial delay
            withAnimation(.easeInOut(duration: 1.4)) { // Adjusted fade-out duration
                self.overlayOpacity = 0.0 // Start the fade-out animation
            }

            // 3. Crucially, delay 'newLoader = false' until AFTER the animation completes.
            // This duration should match or be slightly longer than the 'withAnimation' duration.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { // Matches fade-out duration
                self.isLoading = false // Remove the loader entirely
            }
        }
    }
}

struct GlobalLoaderView: View {
    @ObservedObject var loader = LoaderManager.shared

    var body: some View {
        Group {
            if loader.isLoading {
                ZStack {
                        Color.white
                            .ignoresSafeArea()
                            .opacity(loader.overlayOpacity) // Apply opacity to the entire overlay
                            .overlay(
                                VStack {
                                    LottieView1("loading_animation")
                                        .frame(width: 180, height: 180) .transition(.opacity) // This transition applies when 'newLoader' changes
                                }
                            )
                            .transition(.opacity) // This transition applies when 'newLoader' changes
                            .zIndex(1)
                }
                .transition(.opacity)
                .animation(.easeInOut, value: loader.isLoading)
            }
        }
    }
}







struct FadeLoaderView: View {
    var isVisible: Bool
    var opacity: Double
    var backgroundColor: Color = .white

    var body: some View {
        backgroundColor
            .opacity(opacity)
            .ignoresSafeArea()
            .overlay(
                VStack {
                    LottieView1("loading_animation") // Hardcoded animation name
                        .frame(width: 180, height: 180)
                        .transition(.opacity)
                        .scaleEffect(isVisible ? 1.0 : 0.95)
                        .opacity(isVisible ? 1.0 : 0.0)
                        .animation(.easeInOut(duration: 0.5), value: isVisible)
                }
            )
            .transition(.opacity)
            .zIndex(1)
    }
}
