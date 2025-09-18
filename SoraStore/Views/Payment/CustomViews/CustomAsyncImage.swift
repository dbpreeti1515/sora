//
//  CuustomAsyncImage.swift
//  DemoMFSDK-SwiftUI
//
//  Created by Muhammad Bassiouny on 12/21/23.
//  Copyright © 2023 MyFatoorah. All rights reserved.
//

import SwiftUI

struct CustomAsyncImage: View {
    var imageURL: URL?
    
    var body: some View {
        AsyncImage(
            url: imageURL,
            transaction: Transaction(animation: .spring(response: 0.5, dampingFraction: 0.6, blendDuration: 0.25))
        ) { phase in
            switch phase {
            case .success(let image):
                image
                    .imageModifier(100)
                    .transition(.scale)
            case .failure(_):
                Image(systemName: "ant.circle.fill").iconModifier()
            case .empty:
                Image(systemName: "photo.circle.fill").iconModifier()
            @unknown default:
                ProgressView()
            }
        }
    }
}

