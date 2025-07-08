//
//  LoaderView.swift
//  demoApp
//
//  Created by Pratibha&Pramod on 10/06/25.
//

import SwiftUI

//struct LoaderView: View {
//    var loadingText: String = "Loading..."
//
//    var body: some View {
//        ZStack {
//            Color(.clear).opacity(0.5)
//                .edgesIgnoringSafeArea(.all)
//
//            VStack(spacing: 20) {
//                ProgressView()
//                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
//                    .scaleEffect(2) // makes the loader bigger
//
//                Text(loadingText)
//                    .font(.headline)
//                    .foregroundColor(.gray)
//            }
//        }
//        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
//    }
//}


final class LoaderManager: ObservableObject {
    static let shared = LoaderManager()

    @Published var isLoading: Bool = false
    @Published var message: String = "Loading..."

    private init() {}

    func show(message: String = "Loading...") {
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

                        Text(loader.message)
                            .foregroundColor(AppColors.primary)
                            .font(.headline)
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
