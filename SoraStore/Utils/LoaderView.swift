//
//  LoaderView.swift
//  demoApp
//
//  Created by Pratibha&Pramod on 10/06/25.
//

import SwiftUI

struct LoaderView: View {
    var loadingText: String = "Loading..."

    var body: some View {
        ZStack {
            Color(.clear).opacity(0.2)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
                    .scaleEffect(2) // makes the loader bigger

                Text(loadingText)
                    .font(.headline)
                    .foregroundColor(.gray)
            }
        }
    }
}
