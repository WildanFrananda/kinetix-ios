import Foundation

public struct TurnstileConfig: Sendable, Equatable, Hashable {
    public static let defaultChallengePath = "/api/v1/edge/turnstile/challenge"

    public let baseURL: URL?

    public init(baseURL: URL? = nil) {
        self.baseURL = baseURL
    }

    public func resolveChallengeURL(challengePath: String? = nil) -> URL? {
        guard
            let baseURL,
            baseURL.scheme?.lowercased() == "https",
            let host = baseURL.host,
            !host.isEmpty
        else {
            return nil
        }

        let candidate: String
        if let challengePath {
            let trimmed = challengePath.trimmingCharacters(in: .whitespacesAndNewlines)
            candidate = trimmed.isEmpty ? Self.defaultChallengePath : trimmed
        } else {
            candidate = Self.defaultChallengePath
        }

        guard
            candidate.hasPrefix("/"),
            !candidate.hasPrefix("//"),
            !candidate.contains(".."),
            Self.isSafePath(candidate)
        else {
            return nil
        }

        var components = URLComponents()
        components.scheme = baseURL.scheme
        components.host = host
        components.port = baseURL.port
        components.path = candidate
        return components.url
    }

    private static func isSafePath(_ path: String) -> Bool {
        return path.unicodeScalars.allSatisfy { scalar in
            let v = scalar.value
            return (v >= 48 && v <= 57)
                || (v >= 65 && v <= 90)
                || (v >= 97 && v <= 122)
                || v == 45
                || v == 46
                || v == 47
                || v == 95
        }
    }
}
