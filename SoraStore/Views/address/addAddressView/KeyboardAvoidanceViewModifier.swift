//
//  KeyboardAvoidanceViewModifier.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 06/06/25.
//

import SwiftUI
import UIKit

// Modifier that adjusts the content's offset based on keyboard height
struct KeyboardAvoidanceViewModifier: ViewModifier {
    var keyboardHeight: CGFloat
    
    func body(content: Content) -> some View {
        content
            .offset(y: -keyboardHeight) // Adjust view's position based on keyboard height
            .animation(.spring(), value: keyboardHeight)
    }
}

extension View {
    func keyboardAvoidance(keyboardHeight: CGFloat) -> some View {
        self.modifier(KeyboardAvoidanceViewModifier(keyboardHeight: keyboardHeight))
    }
}

//    .keyboardAvoidance(keyboardHeight: value) // Pass the state to the modifier
//           .onAppear {
//               // Add observers for keyboard appearance and disappearance
//               NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { notification in
//                   if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
//                       // Update the keyboard height directly
//                       self.value = keyboardFrame.height
//                   }
//               }
//
//               NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
//                   // Reset the keyboard height when it hides
//                   self.value = 0
//               }
//           }
//           .onDisappear {
//               // Remove observers when the view disappears
//               NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
//               NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
//           }
