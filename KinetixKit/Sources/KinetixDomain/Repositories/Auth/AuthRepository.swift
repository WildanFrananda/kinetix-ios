import Foundation

public protocol AuthRepository: Sendable {
    func signIn(
        email: String,
        password: String,
        turnstileToken: String?,
    ) async -> Result<SignInOutcome, Failure>

    func register(
        email: String,
        password: String,
        turnstileToken: String?,
    ) async -> Result<AuthSession, Failure>

    func verifyTwoFactor(
        challengeToken: String,
        code: String,
    ) async -> Result<AuthSession, Failure>

    func signOut() async -> Result<Void, Failure>
}

extension AuthRepository {
    public func signIn(
        email: String,
        password: String,
    ) async -> Result<SignInOutcome, Failure> {
        return await signIn(email: email, password: password, turnstileToken: nil)
    }

    public func register(
        email: String,
        password: String,
    ) async -> Result<AuthSession, Failure> {
        return await register(email: email, password: password, turnstileToken: nil)
    }
}
