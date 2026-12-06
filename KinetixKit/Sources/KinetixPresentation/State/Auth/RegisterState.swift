import Foundation
import KinetixDomain

nonisolated public enum RegisterState: Sendable, Equatable {
    case idle
    case submitting
    case botChallengeRequired(URL)
    case rateLimited(secondsRemaining: Int)
    case failed(Failure)
    case registered(AuthSession)
}
