//
//  OnboardingView.swift
//  SpeakFlow-iOS
//
//  Two-screen flow: AI Coaching → Progress & Growth
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    var onComplete: () -> Void = {}

    var body: some View {
        ZStack {
            OnboardingBackground()

            TabView(selection: $currentPage) {
                OnboardingAICoachingPage(
                    onNext: { currentPage = 1 },
                    onSkip: onComplete
                )
                .tag(0)

                OnboardingProgressPage(
                    onGetStarted: onComplete,
                    onMaybeLater: onComplete
                )
                .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.35), value: currentPage)
            .background(Color.clear)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    OnboardingView()
}
