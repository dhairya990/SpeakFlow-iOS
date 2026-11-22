//
//  AuthComponents.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI
import UIKit

struct AuthLabeledField<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title3)
                .foregroundStyle(AppColors.onSurface)
            content
                .foregroundStyle(AppColors.onSurface)
                .padding(.horizontal, 12)
                .frame(minHeight: 48)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 2))
                .overlay {
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(AppColors.authFieldBorder, lineWidth: 1)
                }
        }
    }
}

struct AuthEmailField: View {
    @Binding var text: String
    var focusedField: FocusState<AuthField?>.Binding
    let onSubmit: () -> Void

    var body: some View {
        TextField("Enter Email", text: $text)
            .textContentType(.emailAddress)
            .textInputAutocapitalization(.never)
            .keyboardType(.emailAddress)
            .autocorrectionDisabled()
            .focused(focusedField, equals: .email)
            .submitLabel(.next)
            .onSubmit(onSubmit)
    }
}

struct AuthValidationMessage: View {
    let message: String?
    var isError = true

    var body: some View {
        if let message {
            Label(message, systemImage: isError ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                .font(.footnote)
                .foregroundStyle(isError ? AppColors.error : AppColors.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct AuthPrimaryButton: View {
    let title: LocalizedStringKey
    let isFullWidth: Bool
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(.white)
                }
            }
            .font(.title3.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 28)
            .frame(maxWidth: isFullWidth ? .infinity : nil, minHeight: 56)
            .background(AppColors.authButton.opacity(isLoading ? 0.8 : 1), in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .accessibilityValue(isLoading ? Text("Loading") : Text(""))
    }
}

struct AuthAvatar: View {
    let image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image("AuthWelcomeAvatar")
                    .resizable()
                    .scaledToFill()
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(Circle())
        .accessibilityLabel(image == nil ? "Welcome illustration" : "Selected profile photo")
        .accessibilityHidden(image == nil)
    }
}

extension View {
    func authKeyboardToolbar(focusedField: FocusState<AuthField?>.Binding) -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { focusedField.wrappedValue = nil }
            }
        }
    }
}

enum AuthField: Hashable {
    case name
    case email
    case password
}
