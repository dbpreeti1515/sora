////
////  ApplePayButtonView.swift
////  SoraStore
////
////  Created by Developer Bazaar Technologies on 11/09/25.
////
//import SwiftUI
//import PassKit
//import MyFatoorah
//
//struct ApplePayButtonView: View {
//    var body: some View {
//        if PKPaymentAuthorizationViewController.canMakePayments() {
//            Button(action: {
//                initiatePayment()
//            }) {
//                Text("Pay with Apple Pay")
//                    .foregroundColor(.white)
//                    .padding()
//                    .background(Color.black)
//                    .cornerRadius(10)
//            }
//        } else {
//            Text("Apple Pay is not available")
//        }
//    }
//    
//    func initiatePayment() {
//        // Step 1: Request a payment session from MyFatoorah
//      
//        MFPaymentRequest.shared.initiateSession(apiLanguage: .english) { response in
//            switch response {
//            case .success(let session):
//                // Step 2: Prepare Apple Pay payment request
//                configureApplePay(sessionId: session.sessionId)
//            case .failure(let error):
//                print("Error initiating session: \(error)")
//            }
//        }
//    }
//    
//    func configureApplePay(sessionId: String) {
//        // Step 3: Configure payment request for Apple Pay
//        let paymentRequest = PKPaymentRequest()
//        paymentRequest.merchantIdentifier = "com.example.merchant" // Use your Merchant ID
//        paymentRequest.supportedNetworks = [.visa, .masterCard, .amex]
//        paymentRequest.merchantCapabilities = .capability3DS
//        paymentRequest.countryCode = "US"
//        paymentRequest.currencyCode = "USD"
//        
//        // Step 4: Set the payment amount and other required info
//        let paymentSummaryItem = PKPaymentSummaryItem(label: "Item Name", amount: NSDecimalNumber(string: "20.00"))
//        paymentRequest.paymentSummaryItems = [paymentSummaryItem]
//        
//        // Step 5: Present Apple Pay sheet
//        if let applePayVC = PKPaymentAuthorizationViewController(paymentRequest: paymentRequest) {
//            applePayVC.delegate = self
//            // Present the Apple Pay VC
//            if let controller = UIApplication.shared.windows.first?.rootViewController {
//                controller.present(applePayVC, animated: true)
//            }
//        } else {
//            print("Apple Pay is not available on this device.")
//        }
//    }
//}
//
//extension ApplePayButtonView: PKPaymentAuthorizationViewControllerDelegate {
//    // Step 6: Handle the payment authorization
//    func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
//        controller.dismiss(animated: true)
//    }
//    
//    func paymentAuthorizationViewController(_ controller: PKPaymentAuthorizationViewController, didAuthorizePayment payment: PKPayment, handler: @escaping (PKPaymentAuthorizationStatus) -> Void) {
//        // Step 7: Process the payment with MyFatoorah
//        processPayment(payment: payment, handler: handler)
//    }
//    
//    func processPayment(payment: PKPayment, handler: @escaping (PKPaymentAuthorizationStatus) -> Void) {
//        // Extract payment information (e.g., payment token)
//        let paymentToken = payment.token.paymentData
//        
//        // Create a request to send to MyFatoorah for payment processing
//        let request = MFExecutePaymentRequest(invoiceValue: 20.00)
//        request.sessionId = "your_session_id_here" // Use the actual session ID
//        request.paymentToken = paymentToken
//        
//        // Step 8: Execute payment request
//        MFPaymentRequest.shared.executePayment(request) { response in
//            switch response {
//            case .success:
//                handler(.success)
//            case .failure(let error):
//                print("Payment failed: \(error)")
//                handler(.failure)
//            }
//        }
//    }
//}
