//
//  AssessmentComponents.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct AssessmentStepLayout<Artwork: View, Accessory: View>: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey?
    let onNext: () -> Void
    @ViewBuilder let artwork: Artwork
    @ViewBuilder let accessory: Accessory

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 28) {
                    artwork

                    VStack(spacing: 12) {
                        Text(title)
                            .font(.title2.bold())
                            .foregroundStyle(AppColors.onSurface)
                            .accessibilityAddTraits(.isHeader)

                        if let message {
                            Text(message)
                                .font(.body)
                                .foregroundStyle(AppColors.onSurfaceVariant)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)

                    accessory
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 24)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        .background(AppColors.assessmentBackground.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            AssessmentNextButton(action: onNext)
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 16)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .background(AppColors.assessmentBackground.ignoresSafeArea())
        }
    }
}

extension AssessmentStepLayout where Accessory == EmptyView {
    init(
        title: LocalizedStringKey,
        message: LocalizedStringKey?,
        onNext: @escaping () -> Void,
        @ViewBuilder artwork: () -> Artwork
    ) {
        self.init(title: title, message: message, onNext: onNext, artwork: artwork, accessory: { EmptyView() })
    }
}

struct AssessmentNextButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Next")
                .font(.title3.bold())
                .foregroundStyle(AppColors.primary)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    AppColors.assessmentButton,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct AssessmentIllustration: View {
    let imageName: String

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: 300)
            .frame(maxWidth: .infinity)
            .frame(height: 260)
            .accessibilityHidden(true)
    }
}
