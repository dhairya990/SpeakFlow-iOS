import SwiftUI

private enum AnalyzeChecklistState: Equatable {
    case done
    case loading
    case pending
}

struct AISessionAnalyzeView: View {
    let onContinue: () -> Void

    @State private var pulse = false
    @State private var checklistStates: [AnalyzeChecklistState] = [
        .done, .done, .done, .loading, .pending
    ]

    private let checklistItems = [
        "Detecting repetitions",
        "Detecting blocks",
        "Detecting prolongations",
        "Analyzing speech pace",
        "Calculating fluency score"
    ]

    var body: some View {
        VStack(spacing: 24) {
            animationSection
            checklist
            tipCard
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            pulse = true
            startAnalysisSequence()
        }
    }

    private func startAnalysisSequence() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.easeInOut(duration: 0.35)) {
                checklistStates[3] = .done
                checklistStates[4] = .loading
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 5.5) {
            withAnimation(.easeInOut(duration: 0.35)) {
                checklistStates[4] = .done
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                onContinue()
            }
        }
    }

    private var animationSection: some View {
        VStack(spacing: 8) {
            ZStack {
                pulseRing(size: 220, opacity: 0.05, delay: 0)
                pulseRing(size: 190, opacity: 0.10, delay: 1)
                pulseRing(size: 160, opacity: 0.20, delay: 2)

                Circle()
                    .fill(.ultraThinMaterial)
                    .background(Color.white.opacity(0.70))
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.40), lineWidth: 1))
                    .shadow(color: .black.opacity(0.08), radius: 16, y: 8)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.primary, AppColors.tertiary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: AppColors.primary.opacity(0.50), radius: 16)
                    .overlay {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundStyle(.white)
                    }
            }
            .frame(height: 220)

            Text("Analyzing your speech...")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(AppColors.primary)
                .multilineTextAlignment(.center)

            Text("This may take a few seconds")
                .font(.system(size: 15))
                .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.80))
        }
        .padding(.top, 8)
    }

    private func pulseRing(size: CGFloat, opacity: Double, delay: Double) -> some View {
        Circle()
            .fill(AppColors.primary.opacity(opacity))
            .frame(width: size, height: size)
            .scaleEffect(pulse ? 1.1 : 0.8)
            .opacity(pulse ? 0.2 : 0.5)
            .animation(
                .easeInOut(duration: 4)
                .repeatForever(autoreverses: true)
                .delay(delay),
                value: pulse
            )
    }

    private var checklist: some View {
        VStack(spacing: 0) {
            ForEach(checklistItems.indices, id: \.self) { index in
                if index > 0 {
                    divider
                }
                checklistRow(checklistItems[index], state: checklistStates[index])
            }
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.50), lineWidth: 0.5)
        }
        .shadow(color: .black.opacity(0.03), radius: 12, x: 6, y: 6)
        .shadow(color: .white.opacity(0.90), radius: 12, x: -6, y: -6)
    }

    private func checklistRow(_ text: String, state: AnalyzeChecklistState) -> some View {
        HStack(spacing: 12) {
            Group {
                switch state {
                case .done:
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.green)
                case .loading:
                    AISessionLoadingSpinner()
                case .pending:
                    Image(systemName: "circle")
                        .foregroundStyle(AppColors.primary.opacity(0.40))
                }
            }
            .font(.system(size: 20, weight: .semibold))
            .frame(width: 22, height: 22)

            Text(text)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(state == .pending ? AppColors.onSurfaceVariant.opacity(0.60) : AppColors.onSurface)

            Spacer()
        }
        .padding(.vertical, 10)
        .animation(.easeInOut(duration: 0.3), value: state)
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColors.outlineVariant.opacity(0.30))
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }

    private var tipCard: some View {
        HStack(alignment: .top, spacing: 16) {
            AsyncImage(url: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuDfznSpfOaGSpNOyC9u1cGoKA60dj42tdGAa34F1AUUXH7LyBGMGKntbQVIJXbuhFWwaIkRY2_tBG-nk8V1OxiFvZotLFQ3YfRPQyOzhoB5Xrv_xzoWEXNo4oir7ShIs1D665X7mIy80p1bkMB9va1DbRrPqQPuifLPEeYw51mFxSaDSaIwvdQGKpRZOcSvCs4FOJQ6eFucpM_ChgkXkuuVK6qbrTSbtQ4k-OXjziB-oVQnXo7pEiIacwUY6ILNTgqvniEqlz4CHrOA")) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    Circle()
                        .fill(Color.white)
                        .overlay {
                            Image(systemName: "sparkles")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(AppColors.primary)
                        }
                }
            }
            .frame(width: 56, height: 56)
            .clipShape(Circle())
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)

            VStack(alignment: .leading, spacing: 4) {
                Text("AI Coach Tip")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppColors.primary)
                Text("You are doing great! Remember to take a small breath before starting each sentence.")
                    .font(.system(size: 15))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(24)
        .background(AppColors.primary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AppColors.primary.opacity(0.10), lineWidth: 1)
        }
    }
}

#Preview {
    ZStack {
        AppColors.surface.ignoresSafeArea()
        AISessionAnalyzeView(onContinue: {})
            .padding(20)
    }
}
