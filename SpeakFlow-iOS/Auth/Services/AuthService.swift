//
//  AuthService.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import Foundation
import Supabase

struct AuthUser: Equatable {
    let id: UUID
    let email: String?
    let fullName: String?
}

enum SignUpOutcome: Equatable {
    case signedIn(AuthUser)
    case confirmationRequired(email: String)
}

protocol AuthServicing {
    func restoreSession() async -> AuthUser?
    func signIn(email: String, password: String) async throws -> AuthUser
    func signUp(name: String, email: String, password: String) async throws -> SignUpOutcome
    func sendPasswordReset(email: String) async throws
    func signOut() async throws
}

struct AuthServiceError: LocalizedError {
    let message: String

    var errorDescription: String? { message }

    static let notConfigured = AuthServiceError(
        message: "Sign-in isn't set up yet. Add your Supabase URL and key to Supabase.plist."
    )
}

struct SupabaseAuthService: AuthServicing {
    private let client: SupabaseClient?

    init(client: SupabaseClient? = SupabaseClientProvider.shared) {
        self.client = client
    }

    func restoreSession() async -> AuthUser? {
        guard let client else { return nil }
        if let session = client.auth.currentSession, !session.isExpired {
            return AuthUser(session.user)
        }
        guard let session = try? await client.auth.session else { return nil }
        return AuthUser(session.user)
    }

    func signIn(email: String, password: String) async throws -> AuthUser {
        let client = try requireClient()
        do {
            let session = try await client.auth.signIn(email: email, password: password)
            return AuthUser(session.user)
        } catch {
            throw Self.friendlyError(error)
        }
    }

    func signUp(name: String, email: String, password: String) async throws -> SignUpOutcome {
        let client = try requireClient()
        do {
            let response = try await client.auth.signUp(
                email: email,
                password: password,
                data: ["full_name": .string(name)]
            )
            switch response {
            case .session(let session):
                return .signedIn(AuthUser(session.user))
            case .user:
                return .confirmationRequired(email: email)
            }
        } catch {
            throw Self.friendlyError(error)
        }
    }

    func sendPasswordReset(email: String) async throws {
        let client = try requireClient()
        do {
            try await client.auth.resetPasswordForEmail(email)
        } catch {
            throw Self.friendlyError(error)
        }
    }

    func signOut() async throws {
        let client = try requireClient()
        do {
            try await client.auth.signOut()
        } catch {
            throw Self.friendlyError(error)
        }
    }

    private func requireClient() throws -> SupabaseClient {
        guard let client else { throw AuthServiceError.notConfigured }
        return client
    }

    private static func friendlyError(_ error: Error) -> AuthServiceError {
        if error is URLError {
            return AuthServiceError(message: "You appear to be offline. Check your connection and try again.")
        }
        guard let authError = error as? AuthError else {
            return AuthServiceError(message: "Something went wrong. Please try again.")
        }
        switch authError {
        case .api(_, let code, _, _) where code == .invalidCredentials:
            return AuthServiceError(message: "Incorrect email or password.")
        case .api(_, let code, _, _) where code == .emailNotConfirmed:
            return AuthServiceError(message: "Please confirm your email address, then log in.")
        case .api(_, let code, _, _) where code == .userAlreadyExists:
            return AuthServiceError(message: "An account with this email already exists. Try logging in.")

            return AuthServiceError(message: message)
        default:
            return AuthServiceError(message: authError.message)
        }
    }
}

private extension AuthUser {
    init(_ user: User) {
        self.init(
            id: user.id,
            email: user.email,
            fullName: user.userMetadata["full_name"]?.stringValue
        )
    }
}
