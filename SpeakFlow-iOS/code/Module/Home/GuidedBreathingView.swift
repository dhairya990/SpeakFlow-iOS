//
//  GuidedBreathingView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Guided Breathing (bottom sheet)
//

import SwiftUI

enum BreathingDuration: String, CaseIterable, Identifiable {
    case quick
    case daily
    case deep

    var id: String { rawValue }

    var title: String {
        switch self {
        case .quick: "Quick"
        case .daily: "Daily"
        case .deep: "Deep"
        }
    }

    var minutesLabel: String {
        switch self {
        case .quick: "1 min"
        case .daily: "3 min"
        case .deep: "5 min"
        }
    }

    var minutes: Int {
        switch self {
        case .quick: 1
        case .daily: 3
        case .deep: 5
        }
    }
}

struct GuidedBreathingView: View {
    var onDismiss: () -> Void
    var bottomInset: CGFloat = 0

    @State private var selectedDuration: BreathingDuration = .quick
    @State private var showSession = false
    @State private var orbScale: CGFloat = 1.0
    @State private var orbOpacity: Double = 0.8
    @State private var orbBlur: CGFloat = 30

    var body: some View {
        breathingSheet
            .onAppear {
                startOrbAnimation()
            }
            .fullScreenCover(isPresented: $showSession) {
                BreathingSessionView(duration: selectedDuration)
            }
    }

    // MARK: - Bottom sheet

    private var breathingSheet: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.black.opacity(0.10))
                .frame(width: 36, height: 5)
                .padding(.top, 12)
                .padding(.bottom, 20)

            VStack(spacing: 0) {
                headerSection
                    .padding(.bottom, 28)

                breathingOrb
                    .padding(.bottom, 32)

                durationPicker
                    .padding(.bottom, 32)

                actionSection
            }
            .padding(.horizontal, 20)
        }
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
        .shadow(color: .black.opacity(0.10), radius: 24, y: -8)
        .ignoresSafeArea(edges: .bottom)
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Guided Breathing")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.onSurface)

            Text("Align your breath with the orb to reduce speech tension.")
                .font(.system(size: 15))
                .foregroundStyle(AppColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }

    private var breathingOrb: some View {
        ZStack {
            Circle()
                .fill(AppColors.secondaryContainer.opacity(0.30))
                .frame(width: 160, height: 160)
                .scaleEffect(orbScale)
                .opacity(orbOpacity)
                .blur(radius: orbBlur)

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.primary, AppColors.secondaryFixed],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 112, height: 112)
                    .shadow(color: AppColors.primary.opacity(0.35), radius: 16)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.30), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 112, height: 112)
                    .opacity(0.6)

                Image(systemName: "wind")
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 168)
    }

    private var durationPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(BreathingDuration.allCases) { duration in
                    DurationChip(
                        duration: duration,
                        isSelected: selectedDuration == duration
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedDuration = duration
                        }
                    }
                    .frame(width: 108)
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private var actionSection: some View {
        VStack(spacing: 16) {
            Button {
                showSession = true
            } label: {
                Text("Start Session")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryContainer],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                    )
            }
            .buttonStyle(BreathingPressStyle())

            Button(action: onDismiss) {
                Text("Dismiss")
                    .font(.system(size: 17))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
            .buttonStyle(BreathingPressStyle())
        }
        .padding(.bottom, bottomInset + 8)
    }

    private func startOrbAnimation() {
        withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
            orbScale = 1.12
            orbOpacity = 0.5
            orbBlur = 30
        }
    }
}

// MARK: - Home overlay wrapper

struct GuidedBreathingOverlay: View {
    @Binding var isPresented: Bool

    @State private var backdropOpacity: Double = 0
    @State private var sheetOffset: CGFloat = 500

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.04 * backdropOpacity)
                    .background(.ultraThinMaterial.opacity(0.35 * backdropOpacity))
                    .ignoresSafeArea()
                    .onTapGesture { dismissSheet() }

                GuidedBreathingView(
                    onDismiss: dismissSheet,
                    bottomInset: geometry.safeAreaInsets.bottom
                )
                .offset(y: sheetOffset)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.spring(response: 0.52, dampingFraction: 0.84)) {
                backdropOpacity = 1
                sheetOffset = 0
            }
        }
    }

    private func dismissSheet() {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.9)) {
            backdropOpacity = 0
            sheetOffset = 500
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
            isPresented = false
        }
    }
}

// MARK: - Duration chip

private struct DurationChip: View {
    let duration: BreathingDuration
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(duration.title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.70))

                Text(duration.minutesLabel)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(isSelected ? AppColors.primary : AppColors.onSurface)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? AppColors.primary.opacity(0.08) : Color.white)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        isSelected ? AppColors.primary : AppColors.outlineVariant,
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(BreathingPressStyle())
    }
}

// MARK: - Press style

private struct BreathingPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        AppColors.pageBackground.ignoresSafeArea()
        GuidedBreathingOverlay(isPresented: .constant(true))
    }
}
