//
//  AuthLabeledField.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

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
