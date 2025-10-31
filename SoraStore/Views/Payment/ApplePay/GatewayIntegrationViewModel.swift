//
//  ViewModel.swift
//  DemoMFSDK-SwiftUI
//
//  Created by Muhammad Bassiouny on 11/6/23.
//  Copyright © 2023 MyFatoorah. All rights reserved.
//

import Foundation
import MFSDK



@MainActor
class GatewayIntegrationViewModel: ObservableObject {
    @Published var session: MFInitiateSessionResponse?
    @Published var request: MFExecutePaymentRequest?
    @Published var paymentMethods: [MFPaymentMethod]?
    @Published var savedToken: [MFCustomerToken]?
    @Published var sessionnDetails: MFCallbackResponse? {
        didSet {
            cardBrand = sessionnDetails?.cardBrand
            cardBin = sessionnDetails?.first8Digits
        }
    }
    @Published var errorDescription: String?
    @Published var shouldStartPayment = false
    @Published var amount: Double?
    @Published var updatedAmount: Double?
    @Published var height: CGFloat? = 170
    @Published var cardBin: String?
    @Published var cardBrand: String?
    @Published var paymentStatus: String?
    @Published var transID: String?
    @Published var paymentMethod: Int?
    @Published var selectedToken: String?
    @Published var cvv: String = ""
    @Published var customerName: String?
    @Published var customerEmail: String?
    @Published var customerMobile: String?
    @Published var mobileCountryCode: String?
    @Published var customerCivilId: String?
    @Published var customerAddress: MFCustomerAddress?
    @Published var invoiceItems: [MFProduct]? = []
    
    
    func getSession() async {
       
        request = MFExecutePaymentRequest(invoiceValue: Decimal(amount ?? 0), displayCurrencyIso: .kuwait_KWD)
        let session = await MFPaymentRequest.shared.initiateSession(request: MFInitiateSessionRequest(customerIdentifier: "\(SessionManager.shared.userId ?? SessionManager.shared.guestUserId ?? "1234")"), apiLanguage: localizationManager.currentLanguage == "ar" ? .arabic :  .english)
        switch session {
        case .success(let session):
            self.session = session
            self.savedToken = session.customerTokens
        case .failure(let error):
            errorDescription = error.errorDescription
        }
    }
    
    func getPaymentMethods() async {
        let result = await MFPaymentRequest.shared.initiatePayment(request: MFInitiatePaymentRequest(), apiLanguage: localizationManager.currentLanguage == "ar" ? .arabic :  .english)
        switch result {
        case .success(let respone):
            self.paymentMethods = respone.paymentMethods
        case .failure(let error):
            errorDescription = error.errorDescription
        }
    }
    
    func executePayment() async {
        resetView()
        let request = MFExecutePaymentRequest(invoiceValue:  Decimal(amount ?? 0), paymentMethod: paymentMethod ?? 1)
        request.customerName = customerName ?? ""
        request.customerEmail = customerEmail ?? ""
        request.customerMobile = customerMobile ?? ""
        request.mobileCountryCode = mobileCountryCode ?? ""
       // request.customerCivilId = customerCivilId ?? ""
        request.customerAddress = customerAddress
        //request.invoiceItems = invoiceItems ?? []
        
        let (response, _) = await MFPaymentRequest.shared.executePayment(request: request, apiLanguage: localizationManager.currentLanguage == "ar" ? .arabic :  .english)
        switch response {
        case .success(let executePaymentResponse):
            paymentStatus = executePaymentResponse.invoiceStatus ?? ""
            transID = executePaymentResponse.invoiceTransactions?.first?.transactionID ?? ""
        case .failure(let error):
            errorDescription = error.errorDescription
        }
    }
    
    func tokenPayment() async {
        resetView()
        let request = MFExecutePaymentRequest(invoiceValue:  Decimal(amount ?? 0.0))
        
        
        if let token = selectedToken, !cvv.isEmpty, let session = session?.sessionId {
            let (response, _) = await MFPaymentRequest.shared.executeTokenPayment(updateSessionRequest: MFUpdateSessionRequest(sessionId: session, tokenType: .mfToken, token: token, securityCode: cvv), paymentRequest: request, apiLanguage: localizationManager.currentLanguage == "ar" ? .arabic :  .english)
            switch response {
            case .success(let executePaymentResponse):
                paymentStatus = executePaymentResponse.invoiceStatus ?? ""
                transID = executePaymentResponse.invoiceTransactions?.first?.transactionID ?? ""
            case .failure(let error):
                errorDescription = error.errorDescription
            }
        }
    }
    
    func getConfiguration() -> MFCardConfigureBuilder {
        let configure = MFCardConfigureBuilder.default
        let theme = MFCardTheme(inputColor: .black, labelColor: .black, errorColor: .red, borderColor: .black)
        configure.setTheme(theme)
        configure.setCardInput(MFCardInput(inputHeight: 30, inputMargin: 0))
        configure.setTokenHeight(155)
        configure.setCardHeight(170)
        return configure
    }
    
    func updateView(_ result: Result<MFPaymentStatusResponse, MFFailResponse>, _ id: String?) {
        switch result {
        case.success(let response):
            paymentStatus = response.invoiceStatus ?? ""
            transID = response.invoiceTransactions?.first?.transactionID ?? ""
        case.failure(let error):
            errorDescription = error.errorDescription
        }
    }
    
    func resetView() {
        errorDescription = nil
        paymentStatus = nil
        cardBin = nil
        cardBrand = nil
    }
}


