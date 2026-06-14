//
//  HomeDashboardView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Home Dashboard - Updated Practice Plan
//

import SwiftUI

enum HomeTab: String, CaseIterable {
    case practice = "Home"
    case exercise = "Exercise"
    case insights = "Insights"
    case library = "Library"
}

struct HomeDashboardView: View {
    @State private var selectedTab: HomeTab = .practice
    @State private var showGuidedBreathing = false
    @State private var showTherapyPlan = false
    @State private var showAISession = false
    @Namespace private var tabNamespace

    private var isOverlayPresented: Bool {
        showGuidedBreathing || showTherapyPlan
    }

    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack {
                ZStack {
                    AppColors.pageBackground
                        .ignoresSafeArea()

                    tabContent
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            if !isOverlayPresented {
                                customBottomTabBar
                            }
                        }
                        .fullScreenCover(isPresented: $showAISession) {
                            AISessionFlowView()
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

    private var tabContent: some View {
        TabView(selection: $selectedTab) {
            PracticeDashboardView(
                showGuidedBreathing: $showGuidedBreathing,
                showTherapyPlan: $showTherapyPlan,
                showAISession: $showAISession
            )
            .tag(HomeTab.practice)

            PracticeExercisesView()
                .tag(HomeTab.exercise)

            ProgressInsightsView()
                .tag(HomeTab.insights)

            TechniqueLibraryView()
                .tag(HomeTab.library)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    // MARK: - Bottom Tab Bar

    private var customBottomTabBar: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 0) {
                tabItem(
                    tab: .practice,
                    title: "Home",
                    icon: "house",
                    filledIcon: "house.fill"
                )

                tabItem(
                    tab: .exercise,
                    title: "Exercise",
                    icon: "dumbbell.fill",
                    filledIcon: "dumbbell.fill"
                )

                centerMicButton

                tabItem(
                    tab: .insights,
                    title: "Insights",
                    icon: "chart.bar",
                    filledIcon: "chart.bar.fill"
                )

                tabItem(
                    tab: .library,
                    title: "Library",
                    icon: "book",
                    filledIcon: "book.fill"
                )
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 8)
        }
        .background {
            Rectangle()
                .fill(AppColors.surface.opacity(0.80))
                .background(.ultraThinMaterial)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.white.opacity(0.20))
                        .frame(height: 0.5)
                }
                .shadow(color: .black.opacity(0.04), radius: 15, y: -8)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    private func tabItem(
        tab: HomeTab,
        title: String,
        icon: String,
        filledIcon: String
    ) -> some View {
        let isSelected = selectedTab == tab

        return Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.76)) {
                selectedTab = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: isSelected ? filledIcon : icon)
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))

                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .bold : .medium))
            }
            .foregroundStyle(isSelected ? AppColors.primary : AppColors.onSurfaceVariant)
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppColors.primary.opacity(0.08))
                        .matchedGeometryEffect(id: "activeTabIndicator", in: tabNamespace)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(TabBarPressStyle())
    }

    private var centerMicButton: some View {
        Button {
            showAISession = true
        } label: {
            Image(systemName: "mic.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(
                    LinearGradient(
                        colors: [AppColors.tertiary, AppColors.primary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: Circle()
                )
                .shadow(color: AppColors.tertiary.opacity(0.30), radius: 10, y: 8)
        }
        .buttonStyle(TabBarPressStyle())
        .offset(y: -24)
        .frame(width: 72)
    }
}

// MARK: - Press style

private struct TabBarPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    HomeDashboardView()
}
