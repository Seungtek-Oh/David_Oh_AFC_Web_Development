import Foundation

/// Endpoints and client identifiers for one OAuth provider.
///
/// Both providers here are *public clients* — a shipped iOS app cannot keep a
/// secret — so the flow is authorization code + PKCE with no client secret,
/// which is what Google and Microsoft both require for native apps.
struct OAuthConfiguration: Sendable {
    var clientID: String
    var authorizationEndpoint: URL
    var tokenEndpoint: URL
    var redirectURI: String
    /// The custom URL scheme `ASWebAuthenticationSession` waits for.
    var callbackScheme: String
    var scopes: [String]
    /// Extra query items appended to the authorization request.
    var additionalAuthorizationParameters: [String: String] = [:]

    var isConfigured: Bool {
        !clientID.isEmpty
            && !clientID.hasPrefix("000000000000-")
            && clientID != "00000000-0000-0000-0000-000000000000"
    }

    // MARK: - Info.plist lookup

    private static func infoValue(_ key: String) -> String {
        (Bundle.main.object(forInfoDictionaryKey: key) as? String) ?? ""
    }

    // MARK: - Google

    static var google: OAuthConfiguration {
        let clientID = infoValue("GoogleClientID")
        let reversed = infoValue("GoogleReversedClientID")
        return OAuthConfiguration(
            clientID: clientID,
            authorizationEndpoint: URL(string: "https://accounts.google.com/o/oauth2/v2/auth")!,
            tokenEndpoint: URL(string: "https://oauth2.googleapis.com/token")!,
            redirectURI: "\(reversed):/oauthredirect",
            callbackScheme: reversed,
            scopes: [
                "https://www.googleapis.com/auth/calendar.readonly",
                "https://www.googleapis.com/auth/calendar.events.readonly"
            ],
            additionalAuthorizationParameters: [
                // Without these two Google only returns a refresh token on the
                // very first consent, and the app breaks a week later.
                "access_type": "offline",
                "prompt": "consent"
            ]
        )
    }

    // MARK: - Microsoft

    static var microsoft: OAuthConfiguration {
        let clientID = infoValue("MicrosoftClientID")
        let tenant = infoValue("MicrosoftTenant").isEmpty ? "common" : infoValue("MicrosoftTenant")
        return OAuthConfiguration(
            clientID: clientID,
            authorizationEndpoint: URL(string: "https://login.microsoftonline.com/\(tenant)/oauth2/v2.0/authorize")!,
            tokenEndpoint: URL(string: "https://login.microsoftonline.com/\(tenant)/oauth2/v2.0/token")!,
            redirectURI: "glance://auth/microsoft",
            callbackScheme: "glance",
            scopes: [
                "https://graph.microsoft.com/Calendars.Read",
                "https://graph.microsoft.com/User.Read",
                // `offline_access` is what gets us a refresh token from Entra ID.
                "offline_access"
            ]
        )
    }
}

/// The credentials we persist per provider.
struct OAuthToken: Codable, Sendable {
    var accessToken: String
    var refreshToken: String?
    var expiresAt: Date
    var scope: String?

    /// Treated as expired a minute early, so a request never starts with a
    /// token that dies mid-flight.
    var isExpired: Bool {
        Date.now >= expiresAt.addingTimeInterval(-60)
    }
}

enum OAuthError: LocalizedError {
    case notConfigured(String)
    case cancelled
    case missingAuthorizationCode
    case tokenRequestFailed(status: Int, body: String)
    case notSignedIn
    case refreshUnavailable

    var errorDescription: String? {
        switch self {
        case .notConfigured(let provider):
            "\(provider) is not configured. Add your client ID to Config/Secrets.xcconfig."
        case .cancelled:
            "Sign-in was cancelled."
        case .missingAuthorizationCode:
            "The sign-in response did not contain an authorization code."
        case .tokenRequestFailed(let status, let body):
            "The token request failed (HTTP \(status)). \(body)"
        case .notSignedIn:
            "You are not signed in to this account."
        case .refreshUnavailable:
            "This account needs to be signed in again."
        }
    }
}
