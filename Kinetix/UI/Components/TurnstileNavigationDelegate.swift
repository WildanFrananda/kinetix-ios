import Foundation
import WebKit

final class TurnstileNavigationDelegate: NSObject, WKNavigationDelegate {
    let scriptHandler: TurnstileScriptHandler
    var allowedBaseHost: String?
    var hasLoadedHTML = false

    init(
        allowedBaseHost: String?,
        onToken: @escaping (String) -> Void,
        onError: @escaping () -> Void,
    ) {
        self.allowedBaseHost = allowedBaseHost
        self.scriptHandler = TurnstileScriptHandler(
            onToken: onToken,
            onError: onError,
        )
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void,
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }

        if url.absoluteString == "about:blank" {
            decisionHandler(.allow)
            return
        }

        guard let scheme = url.scheme?.lowercased(), scheme == "https",
            let host = url.host?.lowercased()
        else {
            decisionHandler(.cancel)
            return
        }

        let isAllowedHost =
            host == "challenges.cloudflare.com"
            || host.hasSuffix(".cloudflare.com")
            || (allowedBaseHost != nil && host == allowedBaseHost?.lowercased())

        decisionHandler(isAllowedHost ? .allow : .cancel)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationResponse: WKNavigationResponse,
        decisionHandler: @escaping @MainActor (WKNavigationResponsePolicy) -> Void,
    ) {
        let mimeType = navigationResponse.response.mimeType?.lowercased()
        if navigationResponse.isForMainFrame, mimeType != "text/html" {
            decisionHandler(.cancel)
            scriptHandler.onError()
            return
        }

        decisionHandler(.allow)
    }

    func webView(
        _ webView: WKWebView,
        didFail navigation: WKNavigation!,
        withError error: any Error,
    ) {
        scriptHandler.onError()
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: any Error,
    ) {
        scriptHandler.onError()
    }
}
