//
//  Extension+Image.swift
//  DemoMFSDK-SwiftUI
//
//  Created by Muhammad Bassiouny on 12/21/23.
//  Copyright © 2023 MyFatoorah. All rights reserved.
//

import SwiftUI

extension Image {
    func imageModifier(_ maxWidth: CGFloat) -> some View {
        self
            .resizable()
            .scaledToFit()
            .frame(maxWidth: maxWidth)
    }
    
    func iconModifier() -> some View {
        self
            .imageModifier(100)
            .opacity(0.5)
    }
    
    func checkMarkModifier(_ color: Color) -> some View {
        self
            .resizable()
            .foregroundColor(.white)
            .frame(width: 10)
            .padding(6)
            .background(color)
            .clipShape(Circle())
    }
    
}
