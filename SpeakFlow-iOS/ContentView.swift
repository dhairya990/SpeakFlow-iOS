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
            HomeDashboardView()
        }
    }
}

#Preview {
    ContentView()
}
