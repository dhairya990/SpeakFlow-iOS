//
//  ContentView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 08/11/25.
//

import SwiftUI

struct ContentView: View {
    private let authService: AuthServicing = SupabaseAuthService()

    @State private var route: AppRoute = .launching
    @State private var currentUser: AuthUser?

    var body: some View {
        Group {
            switch route {
            case .launching:
                ZStack {
                    AppColors.authSurface.ignoresSafeArea()
                    ProgressView()
                        .controlSize(.large)
                        .accessibilityLabel("Loading")
                }
                .task { await restoreSession() }
            case .authentication:
                AuthenticationView(authService: authService, onAuthenticated: didAuthenticate)
            case .assessment:
                AssessmentOnboardingView(onComplete: { _ in
                    if let currentUser {
                        AssessmentProgress.markCompleted(for: currentUser.id)
                    }
                    route = .home
                })
            case .home:
                MainTabView(userName: currentUser?.fullName)
            }
        }
    }

    private func restoreSession() async {
        if let user = await authService.restoreSession() {
            didAuthenticate(user)
        } else {
            route = .authentication
        }
    }

    private func didAuthenticate(_ user: AuthUser) {
        currentUser = user
        route = AssessmentProgress.isCompleted(for: user.id) ? .home : .assessment
    }
}

private enum AppRoute {
    case launching
    case authentication
    case assessment
    case home
}

private enum AssessmentProgress {
    private static func key(for userID: UUID) -> String {
        "assessmentCompleted.\(userID.uuidString)"
    }

    static func isCompleted(for userID: UUID) -> Bool {
        UserDefaults.standard.bool(forKey: key(for: userID))
    }

    static func markCompleted(for userID: UUID) {
        UserDefaults.standard.set(true, forKey: key(for: userID))
    }
}

#Preview {
    ContentView()
}
