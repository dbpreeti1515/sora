//
//  CardPriceView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 05/06/25.
//

import SwiftUI

struct CardPriceView: View {
    var text: String?
    let w = UIScreen.main.bounds.width
    var body: some View {
        MyMontserratText(text: text ?? "Demo", fontSize: w * 0.04 , color: .black)
                .lineSpacing(18 - 14) // line spacing
    }
}

#Preview {
    CardPriceView()
}
