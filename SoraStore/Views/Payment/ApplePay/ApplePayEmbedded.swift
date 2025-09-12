////
////  ApplePay.swift
////  DemoMFSDK-SwiftUI
////
////  Created by Muhammad Bassiouny on 11/12/23.
////  Copyright © 2023 MyFatoorah. All rights reserved.
////
//
//import SwiftUI
//import MFSDK
//
//
//struct MFApplePayViewSwiftUI: UIViewRepresentable {
//    var session: MFInitiateSessionResponse?
//    var request: MFExecutePaymentRequest?
//    @Binding var sessionDetails: MFCallbackResponse?
//    @Binding var newAmount: Double?
//    let configuration: MFInApplePayConfigureBuilder?
//    let handler: (Result<MFPaymentStatusResponse, MFFailResponse>, _ invoiceId: String?) -> Void
//    
//    init(
//        session: MFInitiateSessionResponse?,
//        request: MFExecutePaymentRequest?,
//        configuration: MFInApplePayConfigureBuilder? = nil,
//        sessionDetails: Binding<MFCallbackResponse?> = .constant(nil),
//        newAmount: Binding<Double?> = .constant(nil),
//        handler: @escaping (Result<MFPaymentStatusResponse, MFFailResponse>, _: String?) -> Void
//    ) {
//        self.session = session
//        self.request = request
//        self._sessionDetails = sessionDetails
//        self._newAmount = newAmount
//        self.configuration = configuration
//        self.handler = handler
//    }
//    
//    func makeUIView(context: Context) -> MFApplePayButton {
//        return context.coordinator.applePay
//    }
//
//    func updateUIView(_ uiView: MFApplePayButton, context: Context) {
//        if let session = session, let request = request {
//            if session.sessionId != context.coordinator.currentSession {
//                context.coordinator.currentSession = session.sessionId
//                context.coordinator.createView(with: session, request: request)
//            }
//        }
//        if request != context.coordinator.parent.request {
//            context.coordinator.parent.request = request
//            context.coordinator.applePay.update(amount: request?.invoiceValue.mfDoubleConversion ?? 1)
//        }
//    }
//    
//    func makeCoordinator() -> MFApplePayCoordinator {
//        return MFApplePayCoordinator(self)
//    }
//    
//    class MFApplePayCoordinator {
//        let applePay = MFApplePayButton()
//        var parent: MFApplePayViewSwiftUI
//        var currentSession: String?
//
//        init(_ parent: MFApplePayViewSwiftUI) {
//            self.parent = parent
//            if let configure = parent.configuration {
//                applePay.configure = configure.build()
//            }
//        }
//        
//        func createView(with session: MFInitiateSessionResponse, request: MFExecutePaymentRequest) {
//            applePay.display(session, request, .english) { [weak self] result in
//                switch result {
//                case.success(let sessionDetails):
//                    self?.parent.sessionDetails = sessionDetails
//                    self?.applePay.executePayment(request: self?.parent.request) { response, ivoiceId  in
//                        self?.parent.handler(response, ivoiceId)
//                    }
//                case.failure(let error):
//                    self?.parent.handler(.failure(error), nil)
//                }
//            }
//        }
//    }
//}
