//
//  AuthEmailField.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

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
