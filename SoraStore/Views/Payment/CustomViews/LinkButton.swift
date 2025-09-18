//
//  LinkButton.swift
//  DemoMFSDK-SwiftUI
//
//  Created by Muhammad Bassiouny on 12/19/23.
//  Copyright © 2023 MyFatoorah. All rights reserved.
//

import SwiftUI

struct LinkButton: View {
    @State private var isLinkPresented = false
    var title: String
    var url: URL
    
    var body: some View {
        Button(title) {
            isLinkPresented = true
        }
        .sheet(isPresented: $isLinkPresented) {
            LinkSheetView(title: title, url: url, isLinkPresented: $isLinkPresented)
        }
    }
}


#Preview {
    LinkButton(title: "Test", url: URL(string: "https://www.google.com")!)
}
