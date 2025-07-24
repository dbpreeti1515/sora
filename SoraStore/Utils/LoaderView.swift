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

    private init() {}

    func show(message: String = "loader") {
        DispatchQueue.main.async {
            self.message = message
            self.isLoading = true
        }
    }

    func hide() {
        DispatchQueue.main.async {
            self.isLoading = false
        }
    }
}

struct GlobalLoaderView: View {
    @ObservedObject var loader = LoaderManager.shared

    var body: some View {
        Group {
            if loader.isLoading {
                ZStack {
                    Color.black.opacity(0.4).ignoresSafeArea()

                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
                            .scaleEffect(1.6)
                        
                        MyMontserratText(text: loader.message, fontSize: w * 0.056, color: AppColors.primary, fontWeight: .bold)
                    }
                    .padding()
                    .background(Color.white.opacity(0.9))
                    .cornerRadius(16)
                }
                .transition(.opacity)
                .animation(.easeInOut, value: loader.isLoading)
            }
        }
    }
}
