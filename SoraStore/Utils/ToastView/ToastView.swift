//
//  ToastView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 13/06/25.
//

import SwiftUI

struct ToastView: View {
    var message: String
    var image: Image? = nil // Optional icon
    var backgroundColor: Color = .black.opacity(0.7)
    var textColor: Color = .white
    var duration: TimeInterval = 2.0 // How long the toast stays visible

    @Binding var isShowing: Bool

    var body: some View {
        VStack {
            Spacer() // Pushes the toast to the bottom
            if isShowing {
                HStack(spacing: 8) {
                    image?
                        .font(.headline)
                        .foregroundColor(textColor)

                    Text(message)
                        .font(.subheadline)
                        .foregroundColor(textColor)
                        .lineLimit(2) // Limit the number of lines
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(backgroundColor)
                .cornerRadius(10)
                .shadow(radius: 5)
                .transition(.move(edge: .bottom).combined(with: .opacity)) // Slide up from bottom and fade in
                .onAppear {
                    // Automatically dismiss after 'duration' seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                        withAnimation {
                            isShowing = false
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 50) // Adjust if you want it higher from the bottom
    }
}

// MARK: - Extension to make it easy to present from any View
extension View {
    func toast(
        message: String,
        image: Image? = nil,
        backgroundColor: Color = .black.opacity(0.7),
        textColor: Color = .white,
        duration: TimeInterval = 2.0,
        isShowing: Binding<Bool>
    ) -> some View {
        self.overlay(
            ToastView(
                message: message,
                image: image,
                backgroundColor: backgroundColor,
                textColor: textColor,
                duration: duration,
                isShowing: isShowing
            )
        )
    }
}
