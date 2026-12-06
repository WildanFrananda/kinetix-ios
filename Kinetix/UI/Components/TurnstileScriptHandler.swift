import Foundation
import WebKit

final class TurnstileScriptHandler: NSObject, WKScriptMessageHandler {
    static let handlerName = "turnstileBridge"

    var onToken: (String) -> Void
    var onError: () -> Void

    init(
        onToken: @escaping (String) -> Void,
        onError: @escaping () -> Void,
    ) {
        self.onToken = onToken
        self.onError = onError
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage,
    ) {
        guard let body = message.body as? [String: Any],
            let eventType = body["type"] as? String
        else {
            return
        }

        switch eventType {
        case "token":
            let token =
                (body["value"] as? String)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if token.isEmpty {
                onError()
            } else {
                onToken(token)
            }
        case "error":
            onError()
        default:
            break
        }
    }
}
