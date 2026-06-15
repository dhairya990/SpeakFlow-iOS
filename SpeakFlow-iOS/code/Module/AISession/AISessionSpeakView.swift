import SwiftUI
internal import Combine

struct AISessionSpeakView: View {
    let onContinue: () -> Void

    @State private var isRecording = true
    @State private var seconds: Int = 12

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 16) {
            orb
            liveTranscript
            statsGrid
            controls
        }
        .frame(maxWidth: .infinity)
        .onReceive(timer) { _ in
            guard isRecording else { return }
            seconds += 1
        }
    }

    private var orb: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(AppColors.primaryContainer.opacity(0.10))
                    .frame(width: 148, height: 148)
                    .blur(radius: 18)

                RoundedRectangle(cornerRadius: 999, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .background(Color.white.opacity(0.70))
                    .frame(width: 108, height: 108)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.55), lineWidth: 1))

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.primary, AppColors.secondaryContainer],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 88, height: 88)
                    .overlay {
                        ZStack {
                            Color.black.opacity(0.12)
                            Image(systemName: "mic.fill")
                                .font(.system(size: 30, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .clipShape(Circle())
                    .shadow(color: AppColors.primary.opacity(0.35), radius: 14)
            }

            VStack(spacing: 2) {
                Text(timeString)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(AppColors.onSurface)
                Text(isRecording ? "Recording..." : "Paused")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(isRecording ? AppColors.primary : AppColors.onSurfaceVariant)
            }
        }
        .padding(.top, 8)
    }

    private var liveTranscript: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("LIVE TRANSCRIPT")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.6)
                    .foregroundStyle(AppColors.primary)
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 6, height: 6)
                    .opacity(isRecording ? 1 : 0.3)
            }

            Text(attributedTranscript)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.onSurface)
                .lineSpacing(5)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .aiNeuCard()
    }

    private var statsGrid: some View {
        HStack(spacing: 12) {
            statCard(title: "Speech Confidence", value: "82%", progress: 0.82)
            statCard(title: "Volume", value: "Good", progress: 0.70)
        }
        .frame(maxWidth: .infinity)
    }

    private func statCard(title: String, value: String, progress: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AppColors.onSurfaceVariant)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(AppColors.onSurface)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppColors.surfaceContainerHighest)
                    Capsule()
                        .fill(AppColors.primaryButtonHorizontal)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 8)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .aiNeuCard()
    }

    private var controls: some View {
        HStack(spacing: 32) {
            Button {} label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .frame(width: 48, height: 48)
                    .aiNeuCard()
            }

            Button {
                isRecording.toggle()
                if !isRecording {
                    onContinue()
                }
            } label: {
                Circle()
                    .fill(isRecording ? AppColors.error : AppColors.primary)
                    .frame(width: 72, height: 72)
                    .overlay(Circle().stroke(Color.white, lineWidth: 4))
                    .shadow(color: (isRecording ? AppColors.primary : AppColors.error).opacity(0.25), radius: 16, y: 8)
                    .overlay {
                        Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(.white)
                    }
            }

            Button {} label: {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .frame(width: 48, height: 48)
                    .aiNeuCard()
            }
        }
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    private var timeString: String {
        let mm = seconds / 60
        let ss = seconds % 60
        return String(format: "%02d:%02d", mm, ss)
    }

    private var attributedTranscript: AttributedString {
        var base = AttributedString("The quick brown fox jumps over the lazy dog.")
        if let r = base.range(of: "quick") {
            base[r].foregroundColor = AppColors.primary
            base[r].backgroundColor = AppColors.primaryFixed.opacity(0.30)
        }
        return base
    }
}

#Preview {
    AISessionSpeakView(onContinue: {})
}

