//
//  GitHubMarkdownView.swift
//  GITFYP
//

import SwiftUI
import WebKit

struct GitHubMarkdownView: View {
    let html: String
    let repository: GitHubRepository

    @State private var contentHeight: CGFloat = 360

    var body: some View {
        ReadmeWebView(
            html: html,
            baseURL: ReadmeRenderer.baseURL(for: repository),
            contentHeight: $contentHeight
        )
        .frame(minHeight: 240)
        .frame(height: contentHeight)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct ReadmeWebView: UIViewRepresentable {
    let html: String
    let baseURL: URL?
    @Binding var contentHeight: CGFloat

    func makeCoordinator() -> Coordinator {
        Coordinator(contentHeight: $contentHeight)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.backgroundColor = .clear
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.loadHTMLString(html, baseURL: baseURL)
        context.coordinator.currentHTML = html
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.currentHTML != html else {
            context.coordinator.updateHeight(for: webView)
            return
        }

        context.coordinator.currentHTML = html
        webView.loadHTMLString(html, baseURL: baseURL)
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        @Binding private var contentHeight: CGFloat
        var currentHTML = ""

        init(contentHeight: Binding<CGFloat>) {
            _contentHeight = contentHeight
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            updateHeight(for: webView)

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                self.updateHeight(for: webView)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.updateHeight(for: webView)
            }
        }

        func updateHeight(for webView: WKWebView) {
            webView.evaluateJavaScript(
                "Math.max(document.body.scrollHeight, document.documentElement.scrollHeight)"
            ) { result, _ in
                let height: CGFloat
                if let number = result as? NSNumber {
                    height = CGFloat(truncating: number)
                } else if let double = result as? Double {
                    height = CGFloat(double)
                } else {
                    return
                }

                guard height > 0 else { return }
                self.contentHeight = max(240, height)
            }
        }
    }
}
