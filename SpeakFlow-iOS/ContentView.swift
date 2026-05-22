//
//  ContentView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 08/11/25.
//

import SwiftUI

struct ContentView: View {
    @State private var hasCompletedOnboarding = false
    @State private var hasSubscribed = false

    var body: some View {
        if !hasCompletedOnboarding {
            OnboardingView(onComplete: { hasCompletedOnboarding = true })
        } else if !hasSubscribed {
            PremiumSubscriptionView(
                onClose: { hasSubscribed = true },
                onSubscribe: { _ in hasSubscribed = true }
            )
        } else {
            mainAppPlaceholder
        }
    }

    private var mainAppPlaceholder: some View {
        VStack(spacing: 16) {
            Image(systemName: "waveform.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(AppColors.primary)
            Text("Welcome to SpeakFlow")
                .font(.title2.bold())
            Text("Your main app experience goes here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.pageBackground)
    }
}

#Preview {
    ContentView()
}
