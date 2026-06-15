import SwiftUI
internal import Combine

private enum ListenPlaybackState {
    case idle
    case loading
    case playing
}

struct AISessionListenView: View {
    let onContinue: () -> Void

    @State private var playbackState: ListenPlaybackState = .idle
    @State private var progress: CGFloat = 0.09
    @State private var tick: Int = 1
    @State private var loadingRotation: Double = 0

    private let totalSeconds = 8
    private let progressTimer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    private var isSpeaking: Bool {
        playbackState == .loading || playbackState == .playing
    }

    private let waveformHeights: [CGFloat] = [10, 18, 12, 22, 14, 26, 12, 20, 28, 14]
    private let waveformColors: [Color] = [
        AppColors.primary,
        AppColors.primary,
        Color(hex: 0xADC6FF),
        AppColors.primary,
        AppColors.primaryContainer,
        AppColors.primary,
        Color(hex: 0xADC6FF),
        AppColors.primary,
        AppColors.primary,
        AppColors.primaryContainer
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: isSpeaking ? 10 : 20) {
                    AISessionStepper(current: .listen)

                    orbSection
                        .scaleEffect(isSpeaking ? 0.88 : 1, anchor: .top)
                        .offset(y: isSpeaking ? -8 : 0)

                    phraseCard
                        .offset(y: isSpeaking ? -28 : 0)

                    metaGrid
                        .offset(y: isSpeaking ? -28 : 0)

                    Color.clear.frame(height: 120)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .animation(.spring(response: 0.5, dampingFraction: 0.82), value: isSpeaking)
            }

            bottomControls
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                startPlayback()
            }
        }
        .onReceive(progressTimer) { _ in
            guard playbackState == .playing else { return }
            progress = min(1, progress + 0.005)
            if progress >= 1 {
                stopPlayback()
            }
        }
    }

    private var orbSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.10))
                    .frame(width: 192, height: 192)
                    .blur(radius: 24)
                    .scaleEffect(playbackState == .playing ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: tick)

                Circle()
                    .fill(AppColors.primary.opacity(0.20))
                    .frame(width: 160, height: 160)
                    .blur(radius: 16)
                    .padding(16)

                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 128, height: 128)

                    Circle()
                        .fill(AppColors.onSurface)
                        .frame(width: 120, height: 120)

                    HStack(spacing: 16) {
                        Capsule()
                            .fill(AppColors.primary)
                            .frame(width: 24, height: 16)
                            .blur(radius: 2)
                            .shadow(color: AppColors.primary.opacity(0.35), radius: 12)
                        Capsule()
                            .fill(AppColors.primary)
                            .frame(width: 24, height: 16)
                            .blur(radius: 2)
                            .shadow(color: AppColors.primary.opacity(0.35), radius: 12)
                    }
                }
                .shadow(color: AppColors.primary.opacity(0.20), radius: 24, y: 16)
            }
            .frame(height: isSpeaking ? 160 : 200)
            .onAppear { tick += 1 }

            Text("AI is speaking...")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.primary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 6)
    }

    private var phraseCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(attributedPhrase)
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(AppColors.onSurface)
                .lineSpacing(6)

            VStack(spacing: 16) {
                HStack(alignment: .bottom) {
                    waveform
                    Spacer()
                    Text(playbackTimeLabel)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(AppColors.surfaceContainerHigh)
                        Capsule()
                            .fill(AppColors.primary)
                            .frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 6)
            }
            .padding(.top, 8)
        }
        .padding(24)
        .aiNeuCard()
    }

    private var metaGrid: some View {
        HStack(spacing: 16) {
            metaCard(icon: "speedometer", tint: AppColors.secondary, bg: AppColors.secondaryContainer.opacity(0.30), title: "Moderate Pace")
            metaCard(icon: "scope", tint: AppColors.tertiary, bg: AppColors.tertiaryFixed.opacity(0.30), title: "Focus Sound: \"Qu\"")
        }
    }

    private func metaCard(icon: String, tint: Color, bg: Color, title: String) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(bg)
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(tint)
                }
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AppColors.onSurfaceVariant)
            Spacer(minLength: 0)
        }
        .padding(16)
        .aiNeuCard()
    }

    private var waveform: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(0..<10, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(waveformColors[idx])
                    .frame(width: 6, height: playbackState == .playing ? waveformHeights[idx] : 10)
                    .animation(
                        playbackState == .playing
                            ? .easeInOut(duration: 1.2).repeatForever(autoreverses: true).delay(Double(idx) * 0.1)
                            : .default,
                        value: tick
                    )
            }
        }
        .frame(height: 32)
        .onAppear { tick += 1 }
    }

    private var bottomControls: some View {
        HStack(spacing: 24) {
            Button {
                // mute toggle placeholder
            } label: {
                Image(systemName: "speaker.slash.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .frame(width: 48, height: 48)
                    .background(AppColors.surface)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.04), radius: 8, x: 4, y: 4)
                    .shadow(color: .white.opacity(0.9), radius: 8, x: -4, y: -4)
            }

            playStopButton

            speedButton
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .background(Color.white.opacity(0.72))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.45), lineWidth: 0.5)
                }
                .shadow(color: .black.opacity(0.08), radius: 20, y: 10)
        }
    }

    private var playStopButton: some View {
        ZStack {
            if playbackState == .loading {
                Circle()
                    .stroke(AppColors.primary.opacity(0.30), lineWidth: 2)
                    .frame(width: 56, height: 56)
                Circle()
                    .trim(from: 0, to: 0.28)
                    .stroke(AppColors.primary, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(loadingRotation))
            }

            if playbackState == .playing {
                Button(action: stopPlayback) {
                    Image(systemName: "stop.fill")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(AppColors.primary)
                        .frame(width: 56, height: 56)
                        .background(.ultraThinMaterial)
                        .background(Color.white.opacity(0.70))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(AppColors.primary.opacity(0.20), lineWidth: 1))
                }
            } else {
                Button(action: startPlayback) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(AppColors.primary)
                        .clipShape(Circle())
                        .shadow(color: AppColors.primary.opacity(0.25), radius: 10, y: 6)
                        .opacity(playbackState == .loading ? 0.5 : 1)
                }
                .disabled(playbackState == .loading)
            }
        }
        .frame(width: 56, height: 56)
    }

    private var speedButton: some View {
        Button {} label: {
            VStack(spacing: 2) {
                Text("1.0x")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(AppColors.primary)
                Text("Speed")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
        }
    }

    private var playbackTimeLabel: String {
        let current = min(totalSeconds, max(0, Int(progress * CGFloat(totalSeconds))))
        return String(format: "0:%02d / 0:08", current)
    }

    private var attributedPhrase: AttributedString {
        var base = AttributedString("The quick brown fox jumps over the lazy dog.")
        if let range = base.range(of: "The") {
            base[range].foregroundColor = AppColors.primary
            base[range].backgroundColor = AppColors.primaryContainer.opacity(0.20)
        }
        return base
    }

    private func startPlayback() {
        guard playbackState == .idle else { return }
        playbackState = .loading
        withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
            loadingRotation = 360
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            loadingRotation = 0
            playbackState = .playing
            tick += 1
        }
    }

    private func stopPlayback() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            playbackState = .idle
        }
        loadingRotation = 0
        if progress >= 0.95 {
            onContinue()
        }
    }
}

#Preview {
    AISessionListenView(onContinue: {})
}
