//
//  AuthenticationView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 21/11/26.
//

import SwiftUI

struct AuthenticationView: View {
    let authService: AuthServicing
    let onAuthenticated: (AuthUser) -> Void

    @State private var isShowingCreateAccount = false

    var body: some View {
        NavigationStack {
            LoginView(
                authService: authService,
                onLogin: onAuthenticated,
                onCreateAccount: { isShowingCreateAccount = true }
            )
            .navigationDestination(isPresented: $isShowingCreateAccount) {
                CreateAccountView(authService: authService, onCreateAccount: onAuthenticated)
            }
        }
        .tint(AppColors.primary)
        .environment(\.colorScheme, .light)
    }
}
