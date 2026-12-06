import SwiftUI
import WebKit

struct TurnstileWebView: UIViewRepresentable {
    let challengeURL: URL
    let onToken: (String) -> Void
    let onError: () -> Void

    func makeCoordinator() -> TurnstileNavigationDelegate {
        TurnstileNavigationDelegate(
            allowedBaseHost: challengeURL.host,
            onToken: onToken,
            onError: onError,
        )
    }

    func makeUIView(context: Context) -> WKWebView {
        let controller = WKUserContentController()
        controller.add(context.coordinator.scriptHandler, name: TurnstileScriptHandler.handlerName)

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller
        configuration.websiteDataStore = .nonPersistent()

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.allowedBaseHost = challengeURL.host
        context.coordinator.scriptHandler.onToken = onToken
        context.coordinator.scriptHandler.onError = onError

        guard !context.coordinator.hasLoadedHTML else {
            return
        }

        context.coordinator.hasLoadedHTML = true
        let request = URLRequest(
            url: challengeURL,
            cachePolicy: .reloadIgnoringLocalCacheData,
        )
        webView.load(request)
    }

    static func dismantleUIView(_ webView: WKWebView, coordinator: TurnstileNavigationDelegate) {
        webView.configuration.userContentController.removeScriptMessageHandler(
            forName: TurnstileScriptHandler.handlerName
        )
        webView.navigationDelegate = nil
    }
}
