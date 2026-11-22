//
//  LoginView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct LoginView: View {
    let authService: AuthServicing
    let onLogin: (AuthUser) -> Void
    let onCreateAccount: () -> Void

    @FocusState private var focusedField: AuthField?
    @State private var email = ""
    @State private var password = ""
    @State private var validationMessage: String?
    @State private var infoMessage: String?
    @State private var isSubmitting = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                AuthWaveBackground()

                ScrollView {
                    loginCard
                        .padding(.horizontal, 24)
                        .padding(.vertical, 32)
                        .frame(maxWidth: 520)
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .authKeyboardToolbar(focusedField: $focusedField)
    }

    private var loginCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Welcome")
                .font(.largeTitle.bold())
                .foregroundStyle(AppColors.onSurface)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)

            AuthAvatar(image: nil)
                .frame(maxWidth: 160)
                .frame(maxWidth: .infinity)

            VStack(spacing: 16) {
                AuthLabeledField(title: "Email Address") {
                    AuthEmailField(text: $email, focusedField: $focusedField) {
                        focusedField = .password
                    }
                }

                AuthLabeledField(title: "Password") {
                    AuthPasswordField(
                        text: $password,
                        field: .password,
                        contentType: .password,
                        focusedField: $focusedField,
                        onSubmit: submit
                    )
                }

                HStack {
                    Spacer()
                    Button("Forgot Password", action: sendPasswordReset)
                        .disabled(isSubmitting)
                    .font(.body)
                    .foregroundStyle(AppColors.primary)
                }

                AuthValidationMessage(message: validationMessage)
                AuthValidationMessage(message: infoMessage, isError: false)
            }

            AuthPrimaryButton(title: "Login", isFullWidth: true, isLoading: isSubmitting, action: submit)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    createAccountPrompt
                    createAccountButton
                }

                VStack(alignment: .leading, spacing: 4) {
                    createAccountPrompt
                    createAccountButton
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 28)
        .background {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(AppColors.authSurface)
                .shadow(color: .black.opacity(0.15), radius: 12, y: 10)
        }
    }

    private var createAccountPrompt: some View {
        Text("Don't have an account?")
            .font(.body)
            .foregroundStyle(AppColors.onSurface)
    }

    private var createAccountButton: some View {
        Button("Create Account") {
            validationMessage = nil
            infoMessage = nil
            onCreateAccount()
        }
        .font(.body)
        .foregroundStyle(AppColors.primary)
    }

    private func submit() {
        focusedField = nil
        infoMessage = nil
        if let message = AuthValidator.message(email: email, password: password) {
            validationMessage = message
            return
        }
        validationMessage = nil
        isSubmitting = true
        Task {
            defer { isSubmitting = false }
            do {
                let user = try await authService.signIn(email: normalizedEmail, password: password)
                onLogin(user)
            } catch {
                validationMessage = error.localizedDescription
            }
        }
    }

    private func sendPasswordReset() {
        focusedField = nil
        infoMessage = nil
        guard AuthValidator.isValidEmail(normalizedEmail) else {
            validationMessage = "Enter your email address above, then tap Forgot Password."
            return
        }
        validationMessage = nil
        isSubmitting = true
        Task {
            defer { isSubmitting = false }
            do {
                try await authService.sendPasswordReset(email: normalizedEmail)
                infoMessage = "If an account exists for \(normalizedEmail), we've sent a password reset link."
            } catch {
                validationMessage = error.localizedDescription
            }
        }
    }

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
