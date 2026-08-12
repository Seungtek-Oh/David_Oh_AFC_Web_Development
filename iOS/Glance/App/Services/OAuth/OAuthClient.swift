import AuthenticationServices
import CryptoKit
import Foundation
import UIKit

/// A minimal OAuth 2.0 authorization-code + PKCE client, good enough for both
/// Google and Microsoft.
///
/// Deliberately dependency-free: no GoogleSignIn, no MSAL. Both vendor SDKs
/// pull in a lot of surface area for what is, at heart, two HTTPS calls and a
/// system web view — and avoiding them keeps this project buildable with a
/// plain `xcodegen generate` and no package resolution step.
@MainActor
final class OAuthClient {
    private let configuration: OAuthConfiguration
    private let providerName: String
    private let tokenStore = TokenStore()
    private let account: CalendarSource

    /// Held for the duration of a sign-in so ARC does not deallocate the
    /// session out from under the presented web view.
    private var session: ASWebAuthenticationSession?

    /// The context provider is a separate, non-isolated object on purpose:
    /// `ASWebAuthenticationPresentationContextProviding` is not actor-annotated,
    /// so satisfying it from a `@MainActor` type fights the isolation checker.
    private let presentationProvider = WebAuthPresentationProvider()

    init(configuration: OAuthConfiguration, account: CalendarSource) {
        self.configuration = configuration
        self.account = account
        self.providerName = account.displayName
    }

    var isConfigured: Bool { configuration.isConfigured }
    var isSignedIn: Bool { tokenStore.hasToken(for: account) }

    // MARK: - Sign in

    func signIn() async throws {
        guard configuration.isConfigured else {
            throw OAuthError.notConfigured(providerName)
        }

        let verifier = Self.makeCodeVerifier()
        let challenge = Self.codeChallenge(for: verifier)
        let state = UUID().uuidString

        let callbackURL = try await presentAuthorization(challenge: challenge, state: state)

        let components = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)
        let items = components?.queryItems ?? []

        // Reject a response whose state does not match: that is the CSRF check
        // the parameter exists for.
        guard items.first(where: { $0.name == "state" })?.value == state else {
            throw OAuthError.missingAuthorizationCode
        }
        guard let code = items.first(where: { $0.name == "code" })?.value else {
            throw OAuthError.missingAuthorizationCode
        }

        let token = try await exchange(code: code, verifier: verifier)
        try tokenStore.save(token, for: account)
    }

    func signOut() {
        tokenStore.delete(for: account)
    }

    // MARK: - Access tokens

    /// Returns a valid access token, refreshing transparently when needed.
    func validAccessToken() async throws -> String {
        guard let token = tokenStore.load(for: account) else {
            throw OAuthError.notSignedIn
        }
        guard token.isExpired else {
            return token.accessToken
        }
        guard let refreshToken = token.refreshToken else {
            throw OAuthError.refreshUnavailable
        }

        let refreshed = try await refresh(using: refreshToken)
        try tokenStore.save(refreshed, for: account)
        return refreshed.accessToken
    }

    // MARK: - Authorization request

    private func presentAuthorization(challenge: String, state: String) async throws -> URL {
        var components = URLComponents(
            url: configuration.authorizationEndpoint,
            resolvingAgainstBaseURL: false
        )!

        var queryItems = [
            URLQueryItem(name: "client_id", value: configuration.clientID),
            URLQueryItem(name: "redirect_uri", value: configuration.redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: configuration.scopes.joined(separator: " ")),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256")
        ]
        queryItems += configuration.additionalAuthorizationParameters.map {
            URLQueryItem(name: $0.key, value: $0.value)
        }
        components.queryItems = queryItems

        guard let url = components.url else {
            throw OAuthError.notConfigured(providerName)
        }

        return try await withCheckedThrowingContinuation { continuation in
            let session = ASWebAuthenticationSession(
                url: url,
                callbackURLScheme: configuration.callbackScheme
            ) { callbackURL, error in
                if let error {
                    let code = (error as NSError).code
                    if code == ASWebAuthenticationSessionError.canceledLogin.rawValue {
                        continuation.resume(throwing: OAuthError.cancelled)
                    } else {
                        continuation.resume(throwing: error)
                    }
                    return
                }
                guard let callbackURL else {
                    continuation.resume(throwing: OAuthError.missingAuthorizationCode)
                    return
                }
                continuation.resume(returning: callbackURL)
            }

            session.presentationContextProvider = self.presentationProvider
            // Use the shared cookie jar so an already-signed-in Safari session
            // makes this a single tap.
            session.prefersEphemeralWebBrowserSession = false
            self.session = session
            session.start()
        }
    }

    // MARK: - Token endpoint

    private func exchange(code: String, verifier: String) async throws -> OAuthToken {
        try await postToken(parameters: [
            "client_id": configuration.clientID,
            "code": code,
            "code_verifier": verifier,
            "grant_type": "authorization_code",
            "redirect_uri": configuration.redirectURI
        ])
    }

    private func refresh(using refreshToken: String) async throws -> OAuthToken {
        var token = try await postToken(parameters: [
            "client_id": configuration.clientID,
            "refresh_token": refreshToken,
            "grant_type": "refresh_token",
            "scope": configuration.scopes.joined(separator: " ")
        ])
        // Google omits the refresh token on refresh responses; keep the old one
        // rather than losing offline access.
        if token.refreshToken == nil {
            token.refreshToken = refreshToken
        }
        return token
    }

    private func postToken(parameters: [String: String]) async throws -> OAuthToken {
        var request = URLRequest(url: configuration.tokenEndpoint)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Self.formEncoded(parameters).data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw OAuthError.tokenRequestFailed(
                status: status,
                body: String(data: data, encoding: .utf8) ?? ""
            )
        }

        struct TokenResponse: Decodable {
            let access_token: String
            let refresh_token: String?
            let expires_in: Double?
            let scope: String?
        }

        let decoded = try JSONDecoder().decode(TokenResponse.self, from: data)
        return OAuthToken(
            accessToken: decoded.access_token,
            refreshToken: decoded.refresh_token,
            expiresAt: Date.now.addingTimeInterval(decoded.expires_in ?? 3600),
            scope: decoded.scope
        )
    }

    // MARK: - PKCE

    private static func makeCodeVerifier() -> String {
        var bytes = [UInt8](repeating: 0, count: 64)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return base64URLEncoded(Data(bytes))
    }

    private static func codeChallenge(for verifier: String) -> String {
        let digest = SHA256.hash(data: Data(verifier.utf8))
        return base64URLEncoded(Data(digest))
    }

    private static func base64URLEncoded(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private static func formEncoded(_ parameters: [String: String]) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return parameters
            .map { key, value in
                let encoded = value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
                return "\(key)=\(encoded)"
            }
            .joined(separator: "&")
    }
}

/// Supplies the window `ASWebAuthenticationSession` presents its sheet over.
private final class WebAuthPresentationProvider: NSObject,
                                                 ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        // AuthenticationServices always calls this on the main thread, so the
        // assumption is safe — and it lets us touch UIApplication without
        // making the whole conformance async.
        MainActor.assumeIsolated {
            let scene = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first { $0.activationState == .foregroundActive }

            return scene?.keyWindow ?? ASPresentationAnchor()
        }
    }
}
