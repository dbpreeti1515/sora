//
//  MyFatoorahPaymentView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 18/06/25.
//

import SwiftUI
//import MFSDK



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
//        let token = "rLtt6JWvbUHDDhsZnfpAhpYk4dxYDQkbcPTyGaKp2TYqQgG7FGZ5Th_WD53Oq8Ebz6A53njUoo1w3pjU1D4vs_ZMqFiz_j0urb_BH9Oq9VZoKFoJEDAbRZepGcQanImyYrry7Kt6MnMdgfG5jn4HngWoRdKduNNyP4kzcp3mRv7x00ahkm9LAK7ZRieg7k1PDAnBIOG3EyVSJ5kK4WLMvYr7sCwHbHcu4A5WwelxYK0GMJy37bNAarSJDFQsJ2ZvJjvMDmfWwDVFEVe_5tOomfVNt6bOg9mexbGjMrnHBnKnZR1vQbBtQieDlQepzTZMuQrSuKn-t5XZM7V6fCW7oP-uXGX-sMOajeX65JOf6XVpk29DP6ro8WTAflCDANC193yof8-f5_EYY-3hXhJj7RBXmizDpneEQDSaSz5sFk0sV5qPcARJ9zGG73vuGFyenjPPmtDtXtpx35A-BVcOSBYVIWe9kndG3nclfefjKEuZ3m4jL9Gg1h2JBvmXSMYiZtp9MR5I6pvbvylU_PP5xJFSjVTIz7IQSjcVGO41npnwIxRXNRxFOdIUHn0tjQ-7LwvEcTXyPsHXcMD8WtgBh-wxR8aKX7WPSsT1O8d8reb2aR7K3rkV3K82K_0OgawImEpwSvp9MNKynEAJQS6ZHe_J_l77652xwPNxMRTMASk1ZsJL"
//        MFSettings.shared.configure(token: token, country: .kuwait, environment: .test)
//
//        let theme = MFTheme(navigationTintColor: .white, navigationBarTintColor: .lightGray, navigationTitle: "Payment", cancelButtonTitle: "Cancel")
//        MFSettings.shared.setTheme(theme: theme)
//
//        // Initiate Payment
//        let invoiceValue = Decimal(amount)
//
//        let initiatePayment = MFInitiatePaymentRequest(invoiceAmount: invoiceValue, currencyIso: .kuwait_KWD)
//        MFPaymentRequest.shared.initiatePayment(request: initiatePayment, apiLanguage: .english) { (response) in
//            switch response {
//            case .success(let initiatePaymentResponse):
//                if let paymentMethods = initiatePaymentResponse.paymentMethods, !paymentMethods.isEmpty {
//                    let request = MFExecutePaymentRequest(invoiceValue: invoiceValue, paymentMethod: paymentMethods[0].paymentMethodId)
//
//                    // Execute Payment
//                    MFPaymentRequest.shared.executePayment(request: request, apiLanguage: .english) { (response, invoiceId) in
//                        switch response {
//                        case .success(let executePaymentResponse):
//                            print("Payment Status: \(executePaymentResponse.invoiceStatus ?? "")")
//                            print("Invoice ID: \(executePaymentResponse.invoiceID ?? 123 )")
//                            print("Transaction ID: \(executePaymentResponse.invoiceTransactions?[0].transactionID ?? "No Transaction ID")")
//                            // Send invoice ID and transaction ID to success handler
//                            onSuccess?(executePaymentResponse.invoiceID ?? 0, executePaymentResponse.invoiceTransactions?[0].transactionID ?? "No Transaction ID")
//                        case .failure(let failError):
//                            print("Error: \(failError.localizedDescription)")
//                            print("Transaction ID: \(invoiceId ?? "No Transaction ID")")
//                            // Send error message, invoice ID (if available), and transaction ID (if available)
//                            onFailure?(failError.localizedDescription, invoiceId, invoiceId)
//                        }
//                    }
//                }
//            case .failure(let failError):
//                print("Error: \(failError.localizedDescription)")
//                // Send failure error message and null invoice ID, transaction ID
//                onFailure?(failError.localizedDescription, nil, nil)
//            }
//        }
    }
}


//struct MyFatoorahPaymentView: UIViewControllerRepresentable {
//    var amount: Double
//    var onSuccess: ((_ invoiceID: String?) -> Void)?
//    var onFailure: ((_ errorMessage: String, _ invoiceID: String?) -> Void)?
//
//    // MARK: - UIViewControllerRepresentable Protocol Methods
//
//    func makeUIViewController(context: Context) -> UIViewController {
//        let viewController = UIViewController()
//        // Initiate the payment process when the view controller is created.
//        startPayment(on: viewController)
//        return viewController
//    }
//
//    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
//
//    // MARK: - MyFatoorah Payment Logic
//
//    private func startPayment(on rootViewController: UIViewController) {
//        // Setup MyFatoorah SDK Configuration
//        let token = "rLtt6JWvbUHDDhsZnfpAhpYk4dxYDQkbcPTyGaKp2TYqQgG7FGZ5Th_WD53Oq8Ebz6A53njUoo1w3pjU1D4vs_ZMqFiz_j0urb_BH9Oq9VZoKFoJEDAbRZepGcQanImyYrry7Kt6MnMdgfG5jn4HngWoRdKduNNyP4kzcp3mRv7x00ahkm9LAK7ZRieg7k1PDAnBIOG3EyVSJ5kK4WLMvYr7sCwHbHcu4A5WwelxYK0GMJy37bNAarSJDFQsJ2ZvJjvMDmfWwDVFEVe_5tOomfVNt6bOg9mexbGjMrnHBnKnZR1vQbBtQieDlQepzTZMuQrSuKn-t5XZM7V6fCW7oP-uXGX-sMOajeX65JOf6XVpk29DP6ro8WTAflCDANC193yof8-f5_EYY-3hXhJj7RBXmizDpneEQDSaSz5sFk0sV5qPcARJ9zGG73vuGFyenjPPmtDtXtpx35A-BVcOSBYVIWe9kndG3nclfefjKEuZ3m4jL9Gg1h2JBvmXSMYiZtp9MR5I6pvbvylU_PP5xJFSjVTIz7IQSjcVGO41npnwIxRXNRxFOdIUHn0tjQ-7LwvEcTXyPsHXcMD8WtgBh-wxR8aKX7WPSsT1O8d8reb2aR7K3rkV3K82K_0OgawImEpwSvp9MNKynEAJQS6ZHe_J_l77652xwPNxMRTMASk1ZsJL"
//        MFSettings.shared.configure(token: token, country: .kuwait, environment: .test)
//
//        let theme = MFTheme(navigationTintColor: .white, navigationBarTintColor: .darkGray, navigationTitle: "Payment", cancelButtonTitle: "Cancel")
//        MFSettings.shared.setTheme(theme: theme)
//
//        // Initiate Payment
//        let invoiceValue = Decimal(amount)
//
//        let initiatePayment = MFInitiatePaymentRequest(invoiceAmount: invoiceValue, currencyIso: .kuwait_KWD)
//        MFPaymentRequest.shared.initiatePayment(request: initiatePayment, apiLanguage: .english) { (response) in
//            switch response {
//            case .success(let initiatePaymentResponse):
//                if let paymentMethods = initiatePaymentResponse.paymentMethods, !paymentMethods.isEmpty {
//                    let request = MFExecutePaymentRequest(invoiceValue: invoiceValue, paymentMethod: paymentMethods[0].paymentMethodId)
//
//                    // Execute Payment
//                    MFPaymentRequest.shared.executePayment(request: request, apiLanguage: .english) { (response, invoiceId) in
//                        switch response {
//                        case .success(let executePaymentResponse):
//                            print("\(executePaymentResponse.invoiceStatus ?? "")")
//                            print("\(executePaymentResponse.invoiceID ?? 123 )")
//                            // Send invoice ID to success handler
//                            onSuccess?(invoiceId)
//                        case .failure(let failError):
//                            print(failError)
//                            // Send error message and the invoice ID (if available)
//                            onFailure?(failError.localizedDescription, invoiceId)
//                        }
//                    }
//                }
//            case .failure(let failError):
//                print(failError)
//                // Send failure error message and null invoice ID
//                onFailure?(failError.localizedDescription, nil)
//            }
//        }
//    }
//}

//
//struct MyFatoorahPaymentView: UIViewControllerRepresentable {
//    var amount: Double
//   // var currency: String = "KWD" // Default currency set to KWD
//    var onSuccess: ((_ invoiceID: Int) -> Void)?
//    var onFailure: ((String) -> Void)?
//
//    // MARK: - UIViewControllerRepresentable Protocol Methods
//
//    /// Creates and returns the initial UIViewController.
//    /// This method is called once when the SwiftUI view first appears.
//    func makeUIViewController(context: Context) -> UIViewController {
//        let viewController = UIViewController()
//        // Initiate the payment process when the view controller is created.
//        startPayment(on: viewController)
//        return viewController
//    }
//
//    /// Updates the UIViewController.
//    /// This method is called when SwiftUI state changes and the view needs to be updated.
//    /// In this case, we don't need to perform any updates here for the payment flow.
//    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
//
//    // MARK: - MyFatoorah Payment Logic
//
//    /// Initiates the MyFatoorah payment process.
//    /// - Parameter rootViewController: The UIViewController from which the payment flow will be presented.
//    private func startPayment(on rootViewController: UIViewController) {
//        // ✅ Step 1: Setup MyFatoorah SDK Configuration
//        // IMPORTANT:
//        let token = "rLtt6JWvbUHDDhsZnfpAhpYk4dxYDQkbcPTyGaKp2TYqQgG7FGZ5Th_WD53Oq8Ebz6A53njUoo1w3pjU1D4vs_ZMqFiz_j0urb_BH9Oq9VZoKFoJEDAbRZepGcQanImyYrry7Kt6MnMdgfG5jn4HngWoRdKduNNyP4kzcp3mRv7x00ahkm9LAK7ZRieg7k1PDAnBIOG3EyVSJ5kK4WLMvYr7sCwHbHcu4A5WwelxYK0GMJy37bNAarSJDFQsJ2ZvJjvMDmfWwDVFEVe_5tOomfVNt6bOg9mexbGjMrnHBnKnZR1vQbBtQieDlQepzTZMuQrSuKn-t5XZM7V6fCW7oP-uXGX-sMOajeX65JOf6XVpk29DP6ro8WTAflCDANC193yof8-f5_EYY-3hXhJj7RBXmizDpneEQDSaSz5sFk0sV5qPcARJ9zGG73vuGFyenjPPmtDtXtpx35A-BVcOSBYVIWe9kndG3nclfefjKEuZ3m4jL9Gg1h2JBvmXSMYiZtp9MR5I6pvbvylU_PP5xJFSjVTIz7IQSjcVGO41npnwIxRXNRxFOdIUHn0tjQ-7LwvEcTXyPsHXcMD8WtgBh-wxR8aKX7WPSsT1O8d8reb2aR7K3rkV3K82K_0OgawImEpwSvp9MNKynEAJQS6ZHe_J_l77652xwPNxMRTMASk1ZsJL"
//        MFSettings.shared.configure(token: token, country: .kuwait, environment: .test)
//        
//        let them = MFTheme(navigationTintColor: .white, navigationBarTintColor: .lightGray, navigationTitle: "Payment", cancelButtonTitle: "Cancel")
//        MFSettings.shared.setTheme(theme: them)
//
//
//        // ✅ Step 2: Initiate Payment (as per documentation snippet)
//        let invoiceValue = Decimal(amount)
//  
//        let initiatePayment = MFInitiatePaymentRequest(invoiceAmount: invoiceValue, currencyIso: .kuwait_KWD)
//               MFPaymentRequest.shared.initiatePayment(request: initiatePayment, apiLanguage: .english) { (response) in
//                   switch response {
//                   case .success(let initiatePaymentResponse):
//                       _ = initiatePaymentResponse.paymentMethods
//                       if let paymentMethods = initiatePaymentResponse.paymentMethods, !paymentMethods.isEmpty {
//                      
//                           
//                           let request = MFExecutePaymentRequest(invoiceValue: invoiceValue, paymentMethod: paymentMethods[0].paymentMethodId)
//                          
//                          MFPaymentRequest.shared.executePayment(request: request, apiLanguage: .english) { (response,invoiceId) in
//                              switch response {
//                              case .success(let executePaymentResponse):
//                                  print("\(executePaymentResponse.invoiceStatus ?? "")")
//                                  print("\(executePaymentResponse.invoiceID ?? 123 )")
//                                  onSuccess?(executePaymentResponse.invoiceID ?? 0)
//                              case .failure(let failError):
//                                  print(failError)
//                                  onFailure?(failError.localizedDescription)
//                              }
//                          }
//                       }
//                   case .failure(let failError):
//                       print(failError)
//                       onFailure?(failError.localizedDescription)
//                   }
//               }
//    }
//}
