//
//  MainTabView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct MainTabView: View {
    let userName: String?

    @State private var selectedTab: MainTab = .home
    @State private var isShowingBreathing = false

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                HomeView(
                    userName: userName,
                    onStartDailyExercise: { selectedTab = .dailyExercise },
                    onBreathing: { withAnimation { isShowingBreathing = true } },
                    onAISession: { selectedTab = .aiSession }
                )
                .tabItem {
                    Label("Home", systemImage: selectedTab == .home ? "house.fill" : "house")
                }
                .tag(MainTab.home)

                QuickTestView()
                    .tabItem {
                        Label("AI Session", systemImage: "mic.fill")
                    }
                    .tag(MainTab.aiSession)

                DailyPracticeView()
                    .tabItem {
                        Label(
                            "Daily Exercise",
                            systemImage: selectedTab == .dailyExercise ? "book.pages.fill" : "book.pages"
                        )
                    }
                    .tag(MainTab.dailyExercise)
            }
            .tint(.blue)

            if isShowingBreathing {
                GuidedBreathingOverlay(isPresented: $isShowingBreathing)
                    .zIndex(10)
                    .transition(.opacity)
            }
        }
        .environment(\.colorScheme, .light)
    }
}

enum MainTab: Hashable {
    case home
    case aiSession
    case dailyExercise
}
