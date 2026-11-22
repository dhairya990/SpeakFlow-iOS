//
//  AuthenticationView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 21/11/26.
//

import SwiftUI

struct AuthenticationView: View {
    let onAuthenticated: () -> Void

    @State private var isShowingCreateAccount = false

    var body: some View {
        NavigationStack {
            LoginView(
                onLogin: onAuthenticated,
                onCreateAccount: { isShowingCreateAccount = true }
            )
            .navigationDestination(isPresented: $isShowingCreateAccount) {
                CreateAccountView(onCreateAccount: onAuthenticated)
            }
        }
        .tint(AppColors.primary)
        .environment(\.colorScheme, .light)
    }
}
