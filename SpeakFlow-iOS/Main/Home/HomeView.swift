//
//  HomeView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct HomeView: View {
    let userName: String?
    let onStartDailyExercise: () -> Void
    let onBreathing: () -> Void

    @State private var path: [HomeDestination] = []
    @State private var isShowingGame = false
    @State private var isShowingQuickTest = false

    private let featureColumns = [GridItem(.adaptive(minimum: 150), spacing: 15)]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HomeHeader(userName: userName) {
                        path.append(.profile)
                    }

                    HomeDailyExerciseCard(action: onStartDailyExercise)

                    Text("Features")
                        .font(.title2.bold())
                        .foregroundStyle(AppColors.onSurface)
                        .accessibilityAddTraits(.isHeader)

                    LazyVGrid(columns: featureColumns, spacing: 15) {
                        ForEach(Array(HomeFeature.allCases.enumerated()), id: \.element) { index, feature in
                            HomeFeatureTile(
                                feature: feature,
                                background: index % 3 == 0 ? AppColors.homePeach : AppColors.homeLavender
                            ) {
                                open(feature)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .background(AppColors.homeBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeDestination.self) { destination in
                switch destination {
                case .progress:
                    ProgressInsightsView()
                case .profile:
                    ProfileSettingsView()
                }
            }
            .fullScreenCover(isPresented: $isShowingGame) {
                SpaceSpeechGameView()
            }
            .fullScreenCover(isPresented: $isShowingQuickTest) {
                AISessionFlowView()
            }
        }
    }

    private func open(_ feature: HomeFeature) {
        switch feature {
        case .progress:
            path.append(.progress)
        case .games:
            isShowingGame = true
        case .breathing:
            onBreathing()
        case .quickTest:
            isShowingQuickTest = true
        }
    }
}

enum HomeFeature: CaseIterable, Hashable {
    case progress
    case games
    case breathing
    case quickTest

    var title: LocalizedStringKey {
        switch self {
        case .progress: return "Progress"
        case .games: return "Games"
        case .breathing: return "Breathing Exercise"
        case .quickTest: return "Quick Test"
        }
    }

    var imageName: String {
        switch self {
        case .progress: return "HomeFeatureProgress"
        case .games: return "HomeFeatureGames"
        case .breathing: return "HomeFeatureBreathing"
        case .quickTest: return "HomeFeatureQuickTest"
        }
    }
}

enum HomeDestination: Hashable {
    case progress
    case profile
}
