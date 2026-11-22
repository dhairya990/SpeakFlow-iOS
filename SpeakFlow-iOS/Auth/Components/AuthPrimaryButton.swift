//
//  AuthPrimaryButton.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct AuthPrimaryButton: View {
    let title: LocalizedStringKey
    let isFullWidth: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .frame(maxWidth: isFullWidth ? .infinity : nil, minHeight: 56)
                .background(AppColors.authButton, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
