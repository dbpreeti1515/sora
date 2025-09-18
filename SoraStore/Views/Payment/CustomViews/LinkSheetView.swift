//
//  LinkSheetView.swift
//  DemoMFSDK-SwiftUI
//
//  Created by Muhammad Bassiouny on 12/19/23.
//  Copyright © 2023 MyFatoorah. All rights reserved.
//

import SwiftUI

struct LinkSheetView: View {
    var title: String
    var url: URL
    @Binding var isLinkPresented: Bool
    @State private var isLoading = false

    var body: some View {
        VStack {
            HStack {
                Text(title)
                Spacer()
                Button("Close") {
                    isLinkPresented = false
                }
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            
            ZStack {
                WebView(url: url, isLoading: $isLoading)
                    .edgesIgnoringSafeArea(.all)
                
                if isLoading {
                    ProgressView("Loading...")
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        .scaleEffect(1.5)
                }
            }
        }
    }
}

#Preview {
    LinkSheetView(title: "Test", url: URL(string: "https://www.google.com")!, isLinkPresented: .constant(true))
}
