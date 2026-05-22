//
//  OnboardingPages.swift
//  SpeakFlow-iOS
//
//  Onboarding - AI Coaching & Onboarding - Progress & Growth
//

import SwiftUI

// MARK: - AI Coaching

struct OnboardingAICoachingPage: View {
    var onNext: () -> Void
    var onSkip: () -> Void

    var body: some View {
        OnboardingScreenLayout(
            showsSkip: true,
            onSkip: onSkip,
            title: "Your personal AI speech coach.",
            subtitle: "SpeakFlow listens and learns your unique speech patterns to provide supportive, real-time guidance.",
            primaryTitle: "Next",
            stepMessage: "Step 1 of 2: Discover Gentle AI Coaching",
            primaryAction: onNext
        ) { heroWidth, heroHeight in
            aiAvatarSection(size: min(heroWidth, heroHeight))
        }
    }

    private func aiAvatarSection(size: CGFloat) -> some View {
        let avatarSize = size * 0.67
        let ringSize = size * 0.8

        return ZStack {
            ExpandingPulseRings(size: ringSize)

            Circle()
                .fill(.white.opacity(0.7))
                .background(.ultraThinMaterial)
                .frame(width: avatarSize, height: avatarSize)
                .overlay {
                    Image("OnboardingAIAvatar")
                        .resizable()
                        .scaledToFill()
                        .clipShape(Circle())
                        .opacity(0.9)
                }
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
                .overlay(
                    LinearGradient(
                        colors: [AppColors.primary.opacity(0.10), .clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(Circle())
                )

            Image(systemName: "mic.fill")
                .font(.system(size: size * 0.08, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: size * 0.2, height: size * 0.2)
                .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: AppColors.primary.opacity(0.3), radius: 8, y: 4)
                .rotationEffect(.degrees(12))
                .offset(x: avatarSize * 0.45, y: avatarSize * 0.45)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Progress & Growth

struct OnboardingProgressPage: View {
    var onGetStarted: () -> Void
    var onMaybeLater: () -> Void

    var body: some View {
        OnboardingScreenLayout(
            title: "Find your voice with confidence.",
            subtitle: "Track your fluency milestones and master scientifically-proven techniques at your own pace.",
            primaryTitle: "Get Started",
            stepMessage: "Step 2 of 2: Build Confidence & Growth",
            primaryAction: onGetStarted,
            secondaryTitle: "Maybe later",
            secondaryAction: onMaybeLater
        ) { heroWidth, heroHeight in
            progressIllustration(width: heroWidth, height: heroHeight)
        }
    }

    private func progressIllustration(width: CGFloat, height: CGFloat) -> some View {
        let imageWidth = width * 0.94
        let imageHeight = height * 0.89
        let cornerRadius = min(40, width * 0.12)

        return ZStack(alignment: .bottomTrailing) {
            Image("OnboardingGrowth")
                .resizable()
                .scaledToFill()
                .frame(width: imageWidth, height: imageHeight)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
                .verticalBounce(distance: 12, duration: 3)

            ConfidenceBadgeView()
                .offset(x: width * 0.03, y: height * 0.05)
        }
        .frame(width: width, height: height)
    }
}

// MARK: - Confidence badge

private struct ConfidenceBadgeView: View {
    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(AppColors.primary)

            Text("+24% Confidence")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(AppColors.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.white.opacity(0.75))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.5), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        }
        .ballBounce(distance: 8, fallDuration: 0.28, riseDuration: 0.48)
    }
}
