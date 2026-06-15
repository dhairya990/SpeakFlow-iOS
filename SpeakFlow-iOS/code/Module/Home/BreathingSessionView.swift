//
//  BreathingSessionView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Active Guided Breathing Session
//

import SwiftUI

// MARK: - Breathing phase

private enum BreathingPhase: CaseIterable {
    case inhale
    case hold
    case exhale
    case rest

    var label: String {
        switch self {
        case .inhale: "Inhale"
        case .hold: "Hold"
        case .exhale: "Exhale"
        case .rest: "Rest"
        }
    }

    var duration: TimeInterval {
        switch self {
        case .inhale, .exhale: 4.0
        case .hold, .rest: 2.0
        }
    }

    var targetOrbScale: CGFloat? {
        switch self {
        case .inhale: 1.30
        case .exhale: 0.80
        case .hold, .rest: nil
        }
    }
}

// MARK: - Session view

struct BreathingSessionView: View {
    let duration: BreathingDuration

    @Environment(\.dismiss) private var dismiss
    @State private var audioEngine = BreathingAudioEngine()

    @State private var audioEnabled = true
    @State private var elapsedSeconds = 0
    @State private var breathingLabel = "Inhale"
    @State private var labelOpacity: Double = 1
    @State private var labelOffset: CGFloat = 0
    @State private var orbScale: CGFloat = 1.0
    @State private var pulseRingScale: CGFloat = 0.95
    @State private var pulseRingOpacity: Double = 0.5
    @State private var sessionRunning = true
    @State private var breathingStarted = false

    private var totalSeconds: Int { duration.minutes * 60 }

    private var progress: CGFloat {
        guard totalSeconds > 0 else { return 0 }
        return min(1, CGFloat(elapsedSeconds) / CGFloat(totalSeconds))
    }

    private var remainingText: String {
        let remaining = max(0, totalSeconds - elapsedSeconds)
        let mins = remaining / 60
        let secs = remaining % 60
        return String(format: "%d:%02d Remaining", mins, secs)
    }

    var body: some View {
        ZStack {
            sessionBackground

            VStack(spacing: 0) {
                headerSection
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                Spacer(minLength: 12)

                centralSection
                    .padding(.horizontal, 20)

                Spacer(minLength: 12)

                footerSection
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .onAppear {
            audioEngine.prepareSession()
            startPulseRingAnimation()
            startSessionTimer()
            startBreathingCycle()
        }
        .onChange(of: audioEnabled) { enabled in
            if !enabled {
                audioEngine.stop()
            }
        }
        .onDisappear {
            sessionRunning = false
            audioEngine.tearDown()
        }
    }

    // MARK: - Background

    private var sessionBackground: some View {
        ZStack {
            Color.white

            Circle()
                .fill(AppColors.primaryFixed.opacity(0.35))
                .frame(width: 260, height: 260)
                .blur(radius: 80)
                .offset(x: -90, y: -120)

            Circle()
                .fill(AppColors.secondaryFixed.opacity(0.25))
                .frame(width: 220, height: 220)
                .blur(radius: 70)
                .offset(x: 110, y: 180)
        }
        .ignoresSafeArea()
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 12) {
            GlassCapsule {
                HStack(spacing: 8) {
                    Image(systemName: audioEnabled ? "waveform" : "speaker.slash")
                        .font(.system(size: 18))
                        .foregroundStyle(audioEnabled ? AppColors.secondary : AppColors.outline)
                    Text(audioEnabled ? "Audio Active" : "Audio Muted")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            Spacer(minLength: 0)

            Button {
                audioEnabled.toggle()
            } label: {
                Image(systemName: audioEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(audioEnabled ? AppColors.onSurface : AppColors.outline)
                    .frame(width: 44, height: 44)
                    .background {
                        Circle()
                            .fill(.white.opacity(0.50))
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.40), lineWidth: 0.5))
                    }
            }
            .buttonStyle(BreathingSessionPressStyle())
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Central orb

    private var centralSection: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(AppColors.outlineVariant.opacity(0.20), lineWidth: 2)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AppColors.primary,
                        style: StrokeStyle(lineWidth: 2, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                Circle()
                    .fill(AppColors.secondaryContainer.opacity(0.25))
                    .scaleEffect(pulseRingScale)
                    .opacity(pulseRingOpacity)
                    .blur(radius: 8)

                breathingOrb
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: 280)
            .frame(maxWidth: .infinity)

            VStack(spacing: 8) {
                Text(breathingLabel)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppColors.primary)
                    .opacity(labelOpacity)
                    .offset(y: labelOffset)

                Text(remainingText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .tracking(1.5)
                    .textCase(.uppercase)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 72)
        }
        .frame(maxWidth: .infinity)
    }

    private var breathingOrb: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        AppColors.primary.opacity(0.70),
                        AppColors.primary.opacity(0.40),
                    ],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: 90
                )
            )
            .overlay {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                Image(systemName: "wind")
                    .font(.system(size: 32, weight: .light))
                    .foregroundStyle(.white.opacity(0.85))
            }
            .shadow(color: AppColors.primary.opacity(0.35), radius: 24)
            .frame(width: 120, height: 120)
            .scaleEffect(orbScale)
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: 32) {
            Capsule()
                .fill(AppColors.outlineVariant.opacity(0.30))
                .frame(height: 2)
                .overlay(alignment: .leading) {
                    GeometryReader { geometry in
                        Capsule()
                            .fill(AppColors.primary)
                            .frame(width: geometry.size.width * progress, height: 2)
                            .animation(.linear(duration: 1), value: progress)
                    }
                }

            Button {
                sessionRunning = false
                audioEngine.stop()
                dismiss()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .semibold))
                    Text("End Session")
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundStyle(AppColors.onSurfaceVariant)
                .padding(.horizontal, 40)
                .padding(.vertical, 16)
                .background {
                    Capsule()
                        .fill(.white.opacity(0.50))
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.40), lineWidth: 0.5))
                }
            }
            .buttonStyle(BreathingSessionPressStyle())
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Session logic

    private func startPulseRingAnimation() {
        withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
            pulseRingScale = 1.05
            pulseRingOpacity = 0.2
        }
    }

    private func startSessionTimer() {
        Task { @MainActor in
            while sessionRunning, elapsedSeconds < totalSeconds {
                try? await Task.sleep(for: .seconds(1))
                guard sessionRunning else { break }
                elapsedSeconds += 1
            }
            if sessionRunning, elapsedSeconds >= totalSeconds {
                sessionRunning = false
                dismiss()
            }
        }
    }

    private func startBreathingCycle() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(800))
            breathingStarted = true

            var phaseIndex = 0
            while sessionRunning {
                let phase = BreathingPhase.allCases[phaseIndex]
                await transitionToPhase(phase)
                guard sessionRunning else { break }
                try? await Task.sleep(for: .seconds(phase.duration))
                phaseIndex = (phaseIndex + 1) % BreathingPhase.allCases.count
            }
        }
    }

    private func transitionToPhase(_ phase: BreathingPhase) async {
        guard breathingStarted else { return }

        withAnimation(.easeInOut(duration: 0.5)) {
            labelOpacity = 0
            labelOffset = 10
        }

        try? await Task.sleep(for: .milliseconds(500))

        breathingLabel = phase.label

        withAnimation(.easeInOut(duration: 0.5)) {
            labelOpacity = 1
            labelOffset = 0
        }

        if let targetScale = phase.targetOrbScale {
            withAnimation(.easeInOut(duration: phase.duration)) {
                orbScale = targetScale
            }
        }

        playPhaseAudio(phase)
    }

    private func playPhaseAudio(_ phase: BreathingPhase) {
        let audioPhase: BreathingAudioPhase
        switch phase {
        case .inhale: audioPhase = .inhale
        case .hold: audioPhase = .hold
        case .exhale: audioPhase = .exhale
        case .rest: audioPhase = .rest
        }

        audioEngine.play(phase: audioPhase, duration: phase.duration, enabled: audioEnabled)
    }
}

// MARK: - Glass capsule

private struct GlassCapsule<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .background {
                Capsule()
                    .fill(.white.opacity(0.50))
                    .background(.ultraThinMaterial, in: Capsule())
                    .overlay(Capsule().stroke(Color.white.opacity(0.40), lineWidth: 0.5))
            }
    }
}

// MARK: - Press style

private struct BreathingSessionPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    BreathingSessionView(duration: .deep)
}
