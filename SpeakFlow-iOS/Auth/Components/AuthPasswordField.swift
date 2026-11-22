//
//  AuthPasswordField.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI
import UIKit

struct AuthPasswordField: View {
    @Binding var text: String
    let field: AuthField
    let contentType: UITextContentType
    var focusedField: FocusState<AuthField?>.Binding
    let onSubmit: () -> Void

    @State private var isVisible = false

    var body: some View {
        HStack {
            Group {
                if isVisible {
                    TextField("Enter Password", text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } else {
                    SecureField("Enter Password", text: $text)
                }
            }
            .textContentType(contentType)
            .focused(focusedField, equals: field)
            .submitLabel(.done)
            .onSubmit(onSubmit)

            Button {
                isVisible.toggle()
            } label: {
                Image(systemName: isVisible ? "eye.slash" : "eye")
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(isVisible ? "Hide password" : "Show password")
        }
    }
}
