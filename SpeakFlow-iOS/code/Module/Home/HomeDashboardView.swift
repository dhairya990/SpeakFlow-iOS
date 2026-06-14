//
//  HomeDashboardView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Home Dashboard - Updated Practice Plan
//

import SwiftUI

enum HomeTab: String, CaseIterable {
    case practice = "Practice"
    case exercise = "Exercise"
    case insights = "Insights"
    case library = "Library"
}

struct HomeDashboardView: View {
    @State private var selectedTab: HomeTab = .practice
    @State private var showGuidedBreathing = false
    @State private var showTherapyPlan = false

    private var isOverlayPresented: Bool {
        showGuidedBreathing || showTherapyPlan
    }

    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack {
                ZStack(alignment: .bottom) {
                    AppColors.pageBackground
                        .ignoresSafeArea()

                    Group {
                        switch selectedTab {
                        case .practice:
                            PracticeDashboardView(
                                showGuidedBreathing: $showGuidedBreathing,
                                showTherapyPlan: $showTherapyPlan
                            )
                        case .exercise:
                            PracticeExercisesView()
                        case .insights:
                            ProgressInsightsView()
                        case .library:
                            TechniqueLibraryView()
                        }
                    }

                    if !isOverlayPresented {
                        customBottomTabBar
                    }

                    if showGuidedBreathing {
                        GuidedBreathingOverlay(isPresented: $showGuidedBreathing)
                            .zIndex(10)
                            .transition(.opacity)
                    }

                    if showTherapyPlan {
                        TherapyPlanOverlay(isPresented: $showTherapyPlan)
                            .zIndex(10)
                            .transition(.opacity)
                    }
                }
            }
        } else {
            // Fallback on earlier versions
        }
    }

    // MARK: - Floating Custom Tab Bar

    private var customBottomTabBar: some View {
        HStack(spacing: 8) {
            ForEach(HomeTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: iconForTab(tab, isSelected: isSelected))
                            .font(.system(size: 20, weight: isSelected ? .bold : .medium))

                        if isSelected {
                            Text(tab.rawValue)
                                .font(.system(size: 12, weight: .bold))
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, isSelected ? 16 : 12)
                    .foregroundStyle(isSelected ? .white : AppColors.onSurfaceVariant)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(AppColors.primary)
                                .shadow(color: AppColors.primary.opacity(0.25), radius: 6, y: 3)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background {
            Capsule()
                .fill(Color.white.opacity(0.7))
                .background(.ultraThinMaterial, in: Capsule())
                .shadow(color: .black.opacity(0.06), radius: 10, y: -4)
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                )
        }
        .padding(.bottom, 24) // offset from safe area bottom for standard floating style
    }

    private func iconForTab(_ tab: HomeTab, isSelected: Bool) -> String {
        switch tab {
        case .practice:
            return isSelected ? "mic.fill" : "mic"
        case .exercise:
            return isSelected ? "play.circle.fill" : "play.circle"
        case .insights:
            return isSelected ? "chart.bar.xaxis" : "chart.bar"
        case .library:
            return isSelected ? "book.closed.fill" : "book.closed"
        }
    }
}

#Preview {
    HomeDashboardView()
}
