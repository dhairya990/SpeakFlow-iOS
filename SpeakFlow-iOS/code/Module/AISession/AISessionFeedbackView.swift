import SwiftUI

struct AISessionFeedbackView: View {
    let onPracticeAgain: () -> Void
    let onNextSentence: () -> Void

    private let score: CGFloat = 0.88
    private let cardPadding: CGFloat = 24
    private let sectionSpacing: CGFloat = 24

    var body: some View {
        VStack(spacing: sectionSpacing) {
            fluencyCard
            speechCard
            coachFeedbackCard
            techniqueCard
            actions
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Fluency Score

    private var fluencyCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Fluency Score")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppColors.onSurfaceVariant)

            HStack(alignment: .center, spacing: 16) {
                ring
                    .frame(width: 100, height: 100)

                VStack(spacing: 14) {
                    metricRow(icon: "speedometer", tint: AppColors.secondary, bg: AppColors.secondaryContainer.opacity(0.20), title: "Pace", value: "85%", valueColor: .green)
                    metricRow(icon: "brain.head.profile", tint: AppColors.primary, bg: AppColors.primaryFixed.opacity(0.30), title: "Confidence", value: "90%", valueColor: .green)
                    metricRow(icon: "waveform", tint: AppColors.tertiary, bg: AppColors.tertiaryFixed.opacity(0.40), title: "Pronunciation", value: "92%", valueColor: .green)
                    metricRow(icon: "heart.text.square.fill", tint: AppColors.onSurfaceVariant, bg: AppColors.surfaceContainerHigh, title: "Stability", value: "83%", valueColor: .orange)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .aiNeuCard()
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(AppColors.surfaceContainer, lineWidth: 6)

            Circle()
                .trim(from: 0, to: score)
                .stroke(
                    AppColors.primary,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.9), value: score)

            VStack(spacing: 2) {
                Text("\(Int(score * 100))%")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppColors.onSurface)
                Text("Great Job! 🎉")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
    }

    private func metricRow(icon: String, tint: Color, bg: Color, title: String, value: String, valueColor: Color) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(bg)
                .frame(width: 28, height: 28)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tint)
                }

            Text(title)
                .font(.system(size: 15, weight: .regular))
                .foregroundStyle(AppColors.onSurface)
                .lineLimit(1)
                .minimumScaleFactor(0.85)

            Spacer(minLength: 4)

            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(valueColor)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Your Speech

    private var speechCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Speech")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppColors.onSurfaceVariant)

            Text(attributedSpeech)
                .font(.system(size: 17))
                .foregroundStyle(AppColors.onSurface)
                .lineSpacing(5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(AppColors.surfaceContainerLow)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.03), radius: 8, x: 4, y: 4)
                .shadow(color: .white.opacity(0.9), radius: 8, x: -4, y: -4)

            HStack(spacing: 12) {
                legendDot(color: AppColors.error, text: "Repetition")
                legendDot(color: .orange, text: "Prolongation")
                legendDot(color: .yellow, text: "Block")
                legendDot(color: .green, text: "Good")
            }
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(AppColors.onSurfaceVariant)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .aiNeuCard()
    }

    private func legendDot(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(text)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
        }
    }

    // MARK: - AI Coach Feedback

    private var coachFeedbackCard: some View {
        HStack(alignment: .top, spacing: 16) {
            coachAvatar

            VStack(alignment: .leading, spacing: 12) {
                Text("AI Coach Feedback")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppColors.primary)

                Text(attributedCoachText)
                    .font(.system(size: 15))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    // listen again
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 14, weight: .bold))
                        Text("Listen Again")
                            .font(.system(size: 13, weight: .bold))
                    }
                    .foregroundStyle(AppColors.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(AppColors.outlineVariant.opacity(0.30), lineWidth: 1))
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                // play_circle
            } label: {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 40, height: 40)
                    .background {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .background(Color.white.opacity(0.70))
                    }
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
            }
        }
        .padding(cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.primaryFixed.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AppColors.primary.opacity(0.08), lineWidth: 1)
        }
    }

    private var coachAvatar: some View {
        ZStack {
            Circle()
                .fill(AppColors.primary.opacity(0.10))
                .frame(width: 56, height: 56)

            AsyncImage(url: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuDzG8wonOe1k4MW_wepP6950tIk6UWXW4ldr4tgcaObBaWw1PYV_1x0d0xJjQdX-zqEgyxKR4ini06cNnf2S5MFW15uRStkzlUnF327apP1s33hsRMgNddWXURm6Cov4hV8jlcj3JUFUnXTIMpPGSZYvtop3izKTVsD39d4yhhDTrZpyPlHfZ5-VN-fCcmmFLwogpcmKuk3PEQb7uCkvid5PwTe6RWZ_1O_2hQUlCtjzUb0K0AK0nxkChaC_TSguDUh8PMf3u_OZHMD")) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(AppColors.primary.opacity(0.55))
                }
            }
            .frame(width: 48, height: 48)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.white.opacity(0.50), lineWidth: 2))
        }
        .frame(width: 48, height: 48)
    }

    // MARK: - Recommended Technique

    private var techniqueCard: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(AppColors.tertiaryFixed.opacity(0.30))
                .frame(width: 48, height: 48)
                .overlay {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(AppColors.tertiary)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text("Recommended Technique")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(AppColors.tertiary)
                Text("Easy Onset")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(AppColors.onSurface)
                Text("Helps start words smoothly without tension.")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(AppColors.outlineVariant)
        }
        .padding(cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .aiNeuCard()
    }

    // MARK: - Actions

    private var actions: some View {
        HStack(spacing: 16) {
            Button(action: onPracticeAgain) {
                Text("Practice Again")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(AppColors.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
            }
            .background(Color.white.opacity(0.50))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(AppColors.primary.opacity(0.20), lineWidth: 2))
            .shadow(color: .black.opacity(0.05), radius: 10, y: 4)

            Button(action: onNextSentence) {
                Text("Next Sentence")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
            }
            .background(AppColors.primaryButtonHorizontal)
            .clipShape(Capsule())
            .shadow(color: AppColors.primary.opacity(0.18), radius: 14, y: 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Attributed text

    private var attributedSpeech: AttributedString {
        var base = AttributedString("T-t-today is a beautiful day.")
        if let range = base.range(of: "T-t-today") {
            base[range].foregroundColor = AppColors.error
            base[range].backgroundColor = AppColors.errorContainer.opacity(0.60)
        }
        return base
    }

    private var attributedCoachText: AttributedString {
        var base = AttributedString("Great effort! I noticed a repetition at the beginning. Try using Easy Onset and a gentle start.")
        if let r = base.range(of: "Easy Onset") {
            base[r].foregroundColor = AppColors.primary
            base[r].font = .system(size: 15, weight: .bold)
        }
        return base
    }
}

#Preview {
    ScrollView {
        AISessionFeedbackView(onPracticeAgain: {}, onNextSentence: {})
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
    }
    .background(AppColors.surface)
}
