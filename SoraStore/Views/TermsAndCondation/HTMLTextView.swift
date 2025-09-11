//
//  HTMLTextView.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import SwiftUI
import WebKit

struct HTMLTextView: UIViewRepresentable {
    let htmlContent: String
    @Binding var isLoading: Bool

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: HTMLTextView

        init(parent: HTMLTextView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async {
//                LoaderManager.shared.hide()
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async {
//                LoaderManager.shared.hide()
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.showsVerticalScrollIndicator = false
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
//        LoaderManager.shared.show()
        uiView.loadHTMLString(htmlContent, baseURL: nil)
    }
}
