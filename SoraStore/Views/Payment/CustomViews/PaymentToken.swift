//
//  PaymentToken.swift
//  DemoMFSDK-SwiftUI
//
//  Created by Muhammad Bassiouny on 12/20/23.
//  Copyright © 2023 MyFatoorah. All rights reserved.
//

import SwiftUI
import MFSDK

struct PaymentToken: View {
    @Binding var paymentMethods: [MFCustomerToken]?
    @Binding var selectedToken: String?
    @Binding var cvv: String
    
    var body: some View {
        VStack (alignment: .leading, spacing: 8) {
            ForEach(paymentMethods ?? [], id: \.self) { cardInfo in
                HStack {
                    if selectedToken == cardInfo.token {
                        Image(systemName: "checkmark")
                            .checkMarkModifier(.green)

                    } else {
                        Image(systemName: "checkmark")
                            .checkMarkModifier(.gray)
                    }
                    Image(cardInfo.cardBrand ?? "Card")
                        .imageModifier(30)
                    
                    Text(cardInfo.cardNumber ?? "")
                }
                .onTapGesture {
                    selectedToken = cardInfo.token
                }
            }
            TextField("Add CVV", text: $cvv)
                .padding(.vertical)
                .keyboardType(.numberPad)
        }
    }
}
