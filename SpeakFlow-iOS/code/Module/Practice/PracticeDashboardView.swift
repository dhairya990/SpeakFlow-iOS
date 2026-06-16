//
//  PracticeDashboardView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Home Dashboard - Updated Practice Plan
//

import SwiftUI

struct PracticeDashboardView: View {
    @Binding var showGuidedBreathing: Bool
    @Binding var showTherapyPlan: Bool
    @Binding var showAISession: Bool
    @State private var showGame = false

    @State private var practiceProgress: CGFloat = 0.0
    @State private var pulseScale: CGFloat = 0.9
    @State private var pulseOpacity: Double = 0.8

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {
                headerSection
                welcomeSection
                fluencyProgressCard
                bentoGridSection
                quickActionsSection
                insightSection

                Color.clear.frame(height: 16)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            // Animate practice progress bar to show 40% progress for demonstration
            withAnimation(.easeOut(duration: 1.2).delay(0.5)) {
                practiceProgress = 0.45 // e.g. 45% progress
            }
        }
        .fullScreenCover(isPresented: $showGame) {
            SpaceSpeechGameView()
        }
    }

    // MARK: - Navigation Header

    private var headerSection: some View {
        HStack {
            HStack(spacing: 12) {
                // User Profile Photo
                AsyncImage(url: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuD6A_v7oduxeRMg0ElfIGRbdZlIVQ9HEaC6zLY28Fp1qwbTxJQ2lJDk3dp3GCZH6UEjlt3Ht4AVEFjcGkT5JMRggC0_wHwiy6K4j_Jzn86nW6dIGOT4jinBuOM2zje6lDiKeEDtUMlel6D5LnpB2fxaBIFsNGJT0h_XYMy4LcwaEYzc6REQ-qeaJIbpuoj3-OxVSb6ES8qi-wujXezQfWImLoUtmpZm3ftH2ycC_fc1PS_0IECbyETl-1BckkEY-Ug-BJfpJuOefTM")) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .foregroundStyle(AppColors.primary.opacity(0.3))
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)

                Text("StutterEase AI")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(AppColors.primary)
            }

            Spacer()

            NavigationLink(destination: ProfileSettingsView()) {
                Image(systemName: "gearshape")
                    .font(.system(size: 22))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Welcome Section

    private var welcomeSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Good Morning, Alex")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppColors.onSurface)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Your fluency is improving. Ready for today's session?")
                .font(.system(size: 15))
                .foregroundStyle(AppColors.onSurfaceVariant)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Fluency Progress Card (Glassmorphic)

    private var fluencyProgressCard: some View {
        VStack(spacing: 20) {
            ZStack {
                // Progress Circle
                Circle()
                    .stroke(AppColors.surfaceContainerHigh, lineWidth: 12)
                    .frame(width: 170, height: 170)

                Circle()
                    .trim(from: 0.0, to: 0.75)
                    .stroke(
                        AppColors.primary,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 170, height: 170)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text("75%")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(AppColors.primary)

                    Text("FLUENCY SCORE")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.5)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
            }
            .padding(.top, 10)

            // Last Session Details
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    if #available(iOS 16.0, *) {
                        Text("LAST SESSION")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.8))
                            .tracking(0.5)
                    } else {
                        // Fallback on earlier versions
                    }

                    Text("12m 40s")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(AppColors.onSurface)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Rectangle()
                    .fill(AppColors.outlineVariant)
                    .frame(width: 1, height: 32)

                VStack(alignment: .trailing, spacing: 4) {
                    if #available(iOS 16.0, *) {
                        Text("STABILITY")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.8))
                            .tracking(0.5)
                    } else {
                        // Fallback on earlier versions
                    }

                    Text("+4.2%")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(AppColors.tertiary)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
            )
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white.opacity(0.65))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.7), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.04), radius: 12, y: 6)
        }
    }

    // MARK: - Bento Grid Section

    private var bentoGridSection: some View {
        HStack(spacing: 16) {
            // Daily Goal Tracker
            Button {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                    showTherapyPlan = true
                }
            } label: {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(AppColors.primary)

                        Text("Daily Goal")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(AppColors.onSurface)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .bottom, spacing: 2) {
                            Text("18")
                                .font(.system(size: 22, weight: .bold))
                            Text("/25 mins")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(AppColors.onSurfaceVariant)
                                .padding(.bottom, 2)
                        }

                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(AppColors.surfaceContainerHigh)
                                    .frame(height: 8)

                                Capsule()
                                    .fill(AppColors.primary)
                                    .frame(width: geometry.size.width * 0.72, height: 8)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.top, 4)

                    Text("7 mins remaining to keep your 12-day streak!")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
                .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                .background {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(AppColors.surfaceContainerLow)
                        .shadow(color: .black.opacity(0.02), radius: 8, y: 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(AppColors.outlineVariant.opacity(0.4), lineWidth: 0.5)
                        )
                }
            }
            .buttonStyle(PracticePressStyle())

            // Calm Breathing Widget
            Button {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                    showGuidedBreathing = true
                }
            } label: {
                VStack(spacing: 8) {
                    ZStack {
                        // Animated Ring
                        Circle()
                            .fill(AppColors.tertiary.opacity(0.12))
                            .frame(width: 76, height: 76)
                            .scaleEffect(pulseScale)
                            .opacity(pulseOpacity)
                            .onAppear {
                                withAnimation(
                                    .easeInOut(duration: 2.0)
                                    .repeatForever(autoreverses: true)
                                ) {
                                    pulseScale = 1.25
                                    pulseOpacity = 0.15
                                }
                            }

                        VStack(spacing: 2) {
                            Image(systemName: "wind")
                                .font(.system(size: 24))
                                .foregroundStyle(AppColors.tertiary)

                            Text("Breathe")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(AppColors.onSurface)

                            Text("Slow Pulse")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(AppColors.tertiary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 150)
                .background {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(AppColors.surfaceContainerLow)
                        .shadow(color: .black.opacity(0.02), radius: 8, y: 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(AppColors.outlineVariant.opacity(0.4), lineWidth: 0.5)
                        )
                }
            }
            .buttonStyle(PracticePressStyle())
        }
    }

    // MARK: - Quick Actions Section

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("QUICK ACTIONS")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.5)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .padding(.horizontal, 4)

            // Primary CTA: Start AI Session Button
            Button {
                showAISession = true
            } label: {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(.white.opacity(0.2))
                            .frame(width: 44, height: 44)

                        Image(systemName: "mic.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(.white)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Start AI Session")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                        Text("Real-time fluency analysis")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.85))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(16)
                .background {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.primaryContainer],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: AppColors.primary.opacity(0.12), radius: 10, y: 4)
                }
            }
            .buttonStyle(PracticePressStyle())

            // Secondary ctad: Practice Exercises
            actionRow(
                iconName: "dumbbell.fill",
                iconColor: AppColors.secondary,
                bgColor: AppColors.secondaryContainer.opacity(0.2),
                title: "Practice Exercises",
                subtitle: "Pacing and vocal resonance"
            )

            // Secondary ctad: Therapy Games
            actionRow(
                iconName: "gamecontroller.fill",
                iconColor: AppColors.tertiary,
                bgColor: AppColors.tertiaryContainer.opacity(0.2),
                title: "Therapy Games",
                subtitle: "Fun ways to practice speech",
                action: {
                    showGame = true
                }
            )
        }
    }

    private func actionRow(
        iconName: String,
        iconColor: Color,
        bgColor: Color,
        title: String,
        subtitle: String,
        action: @escaping () -> Void = {}
    ) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(bgColor)
                        .frame(width: 40, height: 40)

                    Image(systemName: iconName)
                        .font(.system(size: 16))
                        .foregroundStyle(iconColor)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(AppColors.onSurface)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.outlineVariant)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(AppColors.surfaceContainerLow)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(AppColors.outlineVariant.opacity(0.4), lineWidth: 0.5)
                    )
            }
        }
        .buttonStyle(PracticePressStyle())
    }

    // MARK: - Today's Insight Section

    private var insightSection: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 22))
                .foregroundStyle(AppColors.primary)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text("Today's Insight")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(AppColors.onSurface)

                Text("Users who practice breathing for 2 minutes before sessions show 15% better stability in their \"S\" and \"F\" sounds.")
                    .font(.system(size: 14))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .lineSpacing(4)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(AppColors.surfaceContainer.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(AppColors.outlineVariant.opacity(0.4), lineWidth: 0.5)
                )
        }
    }
}

// MARK: - Press Style

private struct PracticePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        AppColors.pageBackground.ignoresSafeArea()
        PracticeDashboardView(
            showGuidedBreathing: .constant(false),
            showTherapyPlan: .constant(false),
            showAISession: .constant(false)
        )
    }
}
