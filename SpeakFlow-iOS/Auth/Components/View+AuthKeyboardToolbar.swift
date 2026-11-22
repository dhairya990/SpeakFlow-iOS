//
//  View+AuthKeyboardToolbar.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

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
