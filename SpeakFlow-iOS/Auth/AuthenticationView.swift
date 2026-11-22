//
//  AuthenticationView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 21/11/26.
//

import SwiftUI

struct AuthenticationView: View {
    let onAuthenticated: (_ userName: String?) -> Void

    @State private var isShowingCreateAccount = false

    var body: some View {
        NavigationStack {
            LoginView(
                onLogin: { onAuthenticated(nil) },
                onCreateAccount: { isShowingCreateAccount = true }
            )
            .navigationDestination(isPresented: $isShowingCreateAccount) {
                CreateAccountView(onCreateAccount: { name in onAuthenticated(name) })
            }
        }
        .tint(AppColors.primary)
        .environment(\.colorScheme, .light)
    }
}
