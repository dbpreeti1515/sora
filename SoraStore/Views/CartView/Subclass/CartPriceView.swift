//
//  CartPriceView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 05/06/25.
//

import SwiftUI

struct CartPriceView: View {
    var text: String?
    var value:String?
    
    let w = UIScreen.main.bounds.width
    var body: some View {
        HStack {
            MyMontserratText(text: text ?? "text", fontSize: w *  0.0372,color: AppColors.threeText, fontWeight: .regular)
            Spacer()
            MyMontserratText(text: value ?? "value", fontSize: w *  0.0372,color: .black, fontWeight: .regular)
                   
        }
    
    }
}

#Preview {
    CartPriceView()
}
