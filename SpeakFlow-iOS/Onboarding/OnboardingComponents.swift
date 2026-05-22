//
//  OnboardingComponents.swift
//  SpeakFlow-iOS
//

import SwiftUI

// MARK: - Background

struct OnboardingBackground: View {
    var body: some View {
        GeometryReader { geometry in
            let totalHeight = geometry.size.height + geometry.safeAreaInsets.top + geometry.safeAreaInsets.bottom

            ZStack {
                AppColors.pageBackground
                    .frame(width: geometry.size.width, height: totalHeight)
                    .position(
                        x: geometry.size.width / 2,
                        y: geometry.size.height / 2 - geometry.safeAreaInsets.top / 2
                    )

                Circle()
                    .fill(AppColors.primary.opacity(0.05))
                    .frame(width: 384, height: 384)
                    .blur(radius: 50)
                    .offset(x: -96, y: -geometry.safeAreaInsets.top - 40)

                Circle()
                    .fill(AppColors.secondary.opacity(0.05))
                    .frame(width: 384, height: 384)
                    .blur(radius: 50)
                    .offset(x: 96, y: geometry.size.height * 0.28)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Vertical bounce (smooth float for hero card)

struct VerticalBounceModifier: ViewModifier {
    var distance: CGFloat
    var duration: Double

    @State private var offsetY: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(y: offsetY)
            .onAppear {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    offsetY = -distance
                }
            }
    }
}

extension View {
    func verticalBounce(distance: CGFloat = 12, duration: Double = 6) -> some View {
        modifier(VerticalBounceModifier(distance: distance, duration: duration))
    }
}

// MARK: - Ball bounce (fast at bottom, slow at top — confidence badge)

struct BallBounceModifier: ViewModifier {
    var distance: CGFloat
    var fallDuration: Double
    var riseDuration: Double
    /// Pause at the top of each arc before the next drop (debounce between bounces).
    var restDuration: Double = 0

    @State private var offsetY: CGFloat = 0
    @State private var isActive = false

    func body(content: Content) -> some View {
        content
            .offset(y: offsetY)
            .onAppear {
                isActive = true
                runCycle()
            }
            .onDisappear { isActive = false }
    }

    private func runCycle() {
        guard isActive else { return }

        withAnimation(.easeIn(duration: fallDuration)) {
            offsetY = distance
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + fallDuration) {
            guard isActive else { return }
            withAnimation(.easeOut(duration: riseDuration)) {
                offsetY = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + riseDuration + restDuration) {
                runCycle()
            }
        }
    }
}

extension View {
    /// Positive `distance` moves view downward on impact; falls fast, rises slow.
    func ballBounce(
        distance: CGFloat = 12,
        fallDuration: Double = 0.22,
        riseDuration: Double = 0.55,
        restDuration: Double = 0
    ) -> some View {
        modifier(
            BallBounceModifier(
                distance: distance,
                fallDuration: fallDuration,
                riseDuration: riseDuration,
                restDuration: restDuration
            )
        )
    }
}

// MARK: - Buttons

struct OnboardingPrimaryButton: View {
    let title: String
    var showsArrow = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 22, weight: .semibold))
                if showsArrow {
                    Image(systemName: "arrow.forward")
                        .font(.system(size: 18, weight: .semibold))
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(AppColors.primaryButton)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: AppColors.primary.opacity(0.25), radius: 12, y: 5)
        }
        .buttonStyle(OnboardingPressStyle())
    }
}

struct OnboardingBottomBar: View {
    let primaryTitle: String
    let stepMessage: String
    let primaryAction: () -> Void
    var secondaryTitle: String?
    var secondaryAction: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            OnboardingPrimaryButton(title: primaryTitle, showsArrow: false, action: primaryAction)

            Group {
                if let secondaryTitle, let secondaryAction {
                    Button(secondaryTitle, action: secondaryAction)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColors.primary)
                } else {
                    Text(" ")
                        .font(.system(size: 13, weight: .medium))
                }
            }
            .frame(height: 20)

            Text(stepMessage)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AppColors.outline)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Shared screen layout (consistent alignment on all devices)

struct OnboardingScreenLayout<Hero: View>: View {
    var showsSkip: Bool = false
    var onSkip: (() -> Void)?
    let title: String
    let subtitle: String
    let primaryTitle: String
    let stepMessage: String
    let primaryAction: () -> Void
    var secondaryTitle: String?
    var secondaryAction: (() -> Void)?
    @ViewBuilder var hero: (CGFloat, CGFloat) -> Hero

    var body: some View {
        GeometryReader { geometry in
            let safeTop = geometry.safeAreaInsets.top
            let safeBottom = geometry.safeAreaInsets.bottom
            let contentWidth = geometry.size.width
            let contentHeight = geometry.size.height
            let horizontalPadding: CGFloat = 20

            let bottomBarHeight: CGFloat = 132
            let headerHeight: CGFloat = 44
            let textBlockHeight: CGFloat = 120
            let verticalGaps: CGFloat = 40

            let heroMaxHeight = max(
                160,
                contentHeight - safeTop - safeBottom - headerHeight - bottomBarHeight - textBlockHeight - verticalGaps
            )
            let heroWidth = min(contentWidth - horizontalPadding * 2, 320)
            let heroHeight = min(heroMaxHeight, heroWidth * 1.12)

            VStack(spacing: 0) {
                header(safeTop: safeTop)

                Spacer(minLength: 12)

                VStack(spacing: 20) {
                    hero(heroWidth, heroHeight)
                        .frame(width: heroWidth, height: heroHeight)

                    textBlock
                }
                .frame(maxWidth: .infinity)

                Spacer(minLength: 12)

                OnboardingBottomBar(
                    primaryTitle: primaryTitle,
                    stepMessage: stepMessage,
                    primaryAction: primaryAction,
                    secondaryTitle: secondaryTitle,
                    secondaryAction: secondaryAction
                )
                .padding(.bottom, safeBottom + 8)
            }
            .padding(.horizontal, horizontalPadding)
            .frame(width: contentWidth, height: contentHeight)
        }
    }

    @ViewBuilder
    private func header(safeTop: CGFloat) -> some View {
        HStack {
            if showsSkip {
                Spacer()
                Button("Skip", action: { onSkip?() })
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
        .frame(height: 44)
        .padding(.top, safeTop)
    }

    private var textBlock: some View {
        VStack(spacing: 12) {
            Text(title)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppColors.onSurface)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(subtitle)
                .font(.system(size: 17))
                .foregroundStyle(AppColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: 320)
    }
}

struct OnboardingPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Pulse rings

struct ExpandingPulseRings: View {
    var size: CGFloat = 192

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                ExpandingPulseRing(size: size, delay: Double(index))
            }
        }
        .frame(width: size, height: size)
    }
}

private struct ExpandingPulseRing: View {
    let size: CGFloat
    let delay: Double

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30)) { context in
            let t = (context.date.timeIntervalSinceReferenceDate + delay).truncatingRemainder(dividingBy: 4) / 4
            let scale = 0.8 + t * 1.7
            let opacity = max(0, 0.5 - t * 0.5)

            Circle()
                .fill(AppColors.primary.opacity(0.10))
                .frame(width: size, height: size)
                .scaleEffect(scale)
                .opacity(opacity)
        }
    }
}
