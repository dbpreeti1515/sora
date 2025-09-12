////
////  ApplePayWithNativeButton.swift
////  DemoMFSDK-SwiftUI
////
////  Created by Muhammad Bassiouny on 12/18/23.
////  Copyright © 2023 MyFatoorah. All rights reserved.
////
//
//import SwiftUI
//import PassKit
//import MFSDK
//
//
//struct MFApplePayButtonSwiftUI: UIViewRepresentable {
//    var session: MFInitiateSessionResponse?
//    var request: MFExecutePaymentRequest?
//    @Binding var sessionDetails: MFCallbackResponse?
//    @Binding var newAmount: Double?
//    let style: PKPaymentButtonStyle
//    let type: PKPaymentButtonType
//    let handler: (Result<MFPaymentStatusResponse, MFFailResponse>, _ invoiceId: String?) -> Void
//    
//    
//    init(
//        request: MFExecutePaymentRequest?,
//        session: MFInitiateSessionResponse?,
//        sessionDetails: Binding<MFCallbackResponse?> = .constant(nil),
//        newAmount: Binding<Double?> = .constant(nil),
//        style: PKPaymentButtonStyle = .automatic,
//        type: PKPaymentButtonType = .plain,
//        handler: @escaping (Result<MFPaymentStatusResponse, MFFailResponse>, _: String?) -> Void
//    ) {
//        self.request = request
//        self.session = session
//        self._sessionDetails = sessionDetails
//        self._newAmount = newAmount
//        self.handler = handler
//        self.style = style
//        self.type = type
//    }
//    
//    func makeUIView(context: Context) -> PKPaymentButton {
//        return context.coordinator.button
//    }
//    
//    func updateUIView(_ uiView: PKPaymentButton, context: Context) {
//        if let session = session, let request = request {
//            if session.sessionId != context.coordinator.currentSession {
//                context.coordinator.currentSession = session.sessionId
//                Task {
//                    await context.coordinator.applePay.setupApplePay(session, request)
//                }
//            }
//        }
//        
//        if request != context.coordinator.parent.request {
//            context.coordinator.parent.request = request
//        }
//    }
//    
//    func makeCoordinator() -> MFApplePayCoordinator {
//        return MFApplePayCoordinator(self)
//    }
//    
//    
//    class MFApplePayCoordinator {
//        var parent: MFApplePayButtonSwiftUI
//        let applePay = MFApplePay()
//        let button: PKPaymentButton
//        var currentSession: String?
//        
//        init(_ parent: MFApplePayButtonSwiftUI) {
//            self.parent = parent
//            self.button = PKPaymentButton(paymentButtonType: parent.type, paymentButtonStyle: parent.style)
//            button.addTarget(self, action: #selector(executePayment), for: .touchUpInside)
//            button.alpha = 0.7
//            applePay.didLoad = { [weak self] in
//                self?.button.alpha = 1
//            }
//        }
//        
//        @objc
//        func executePayment() {
//            applePay.update(amount: parent.request?.invoiceValue.mfDoubleConversion ?? 1)
//            applePay.openPaymentSheet { [weak self] result in
//                switch result {
//                case.success(let sessionDetails):
//                    self?.parent.sessionDetails = sessionDetails
//                    if sessionDetails.first8Digits == "52042404" {
//                        self?.parent.request = MFExecutePaymentRequest(invoiceValue: 8, displayCurrencyIso: .kuwait_KWD)
//                    }
//                    self?.applePay.executePayment(request: self?.parent.request) { response, ivoiceId in
//                        self?.parent.handler(response, ivoiceId)
//                    }
//                case.failure(let error):
//                    self?.parent.handler(.failure(error), nil)
//                }
//            }
//        }
//    }
//}
//
//
//extension Decimal {
//    var mfDoubleConversion: Double {
//        NSDecimalNumber(decimal: self).doubleValue
//    }
//}
