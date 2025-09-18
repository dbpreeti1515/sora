//
//  MyFatoorahPaymentView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 18/06/25.
//

import SwiftUI
import MFSDK



struct MyFatoorahPaymentView: UIViewControllerRepresentable {
    var amount: Double
    var onSuccess: ((_ invoiceID: Int, _ transactionID: String?) -> Void)?
    var onFailure: ((_ errorMessage: String, _ invoiceID: String?, _ transactionID: String?) -> Void)?

    // MARK: - UIViewControllerRepresentable Protocol Methods

    func makeUIViewController(context: Context) -> UIViewController {
        let viewController = UIViewController()
        // Initiate the payment process when the view controller is created.
        startPayment(on: viewController)
        return viewController
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

    // MARK: - MyFatoorah Payment Logic

    private func startPayment(on rootViewController: UIViewController) {
        // Setup MyFatoorah SDK Configuration
        let customColor = UIColor(hex: "#8A4C3D")
        let theme = MFTheme(navigationTintColor: customColor, navigationBarTintColor: .lightGray, navigationTitle: "Payment", cancelButtonTitle: "Cancel")
        
        MFSettings.shared.setTheme(theme: theme)

        // Initiate Payment
        let invoiceValue = Decimal(amount)

        

        let initiatePayment = MFInitiatePaymentRequest(invoiceAmount: invoiceValue, currencyIso: .kuwait_KWD)
        
        MFPaymentRequest.shared.initiatePayment(request: initiatePayment, apiLanguage: .english) { (response) in
            switch response {
            case .success(let initiatePaymentResponse):
                if let paymentMethods = initiatePaymentResponse.paymentMethods, !paymentMethods.isEmpty {
                    let request = MFExecutePaymentRequest(invoiceValue: invoiceValue, paymentMethod: paymentMethods[0].paymentMethodId)

                    // Execute Payment
                    MFPaymentRequest.shared.executePayment(request: request, apiLanguage: .english) { (response, invoiceId) in
                        switch response {
                        case .success(let executePaymentResponse):
                            print("Payment Status: \(executePaymentResponse.invoiceStatus ?? "")")
                            print("Invoice ID: \(executePaymentResponse.invoiceID ?? 123 )")
                            print("Transaction ID: \(executePaymentResponse.invoiceTransactions?[0].transactionID ?? "No Transaction ID")")
                            // Send invoice ID and transaction ID to success handler
                            onSuccess?(executePaymentResponse.invoiceID ?? 0, executePaymentResponse.invoiceTransactions?[0].transactionID ?? "No Transaction ID")
                        case .failure(let failError):
                            print("Error: \(failError.localizedDescription)")
                            print("Transaction ID: \(invoiceId ?? "No Transaction ID")")
                            // Send error message, invoice ID (if available), and transaction ID (if available)
                            onFailure?(failError.localizedDescription, invoiceId, invoiceId)
                        }
                    }
                }
            case .failure(let failError):
                print("Error: \(failError.localizedDescription)")
                // Send failure error message and null invoice ID, transaction ID
                onFailure?(failError.localizedDescription, nil, nil)
            }
        }
    }
}

extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        if hexSanitized.hasPrefix("#") {
            hexSanitized.remove(at: hexSanitized.startIndex)
        }
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        self.init(
            red: CGFloat((rgb & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgb & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgb & 0x0000FF) / 255.0,
            alpha: 1.0
        )
    }
}
