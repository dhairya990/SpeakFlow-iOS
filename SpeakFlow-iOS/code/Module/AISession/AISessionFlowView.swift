import SwiftUI

enum AISessionPhase: Int, CaseIterable {
    case listen
    case speak
    case analyze
    case feedback

    var title: String {
        switch self {
        case .listen: return "Listen"
        case .speak: return "Speak"
        case .analyze: return "Analyze"
        case .feedback: return "Feedback"
        }
    }

    var icon: String {
        switch self {
        case .listen: return "speaker.wave.2.fill"
        case .speak: return "mic.fill"
        case .analyze: return "brain.head.profile"
        case .feedback: return "checklist"
        }
    }
}

struct AISessionFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var phase: AISessionPhase = .listen

    var body: some View {
        ZStack {
            sessionBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                AISessionTopBar(
                    title: "AI Therapy Session",
                    onBack: { dismiss() },
                    showsTrailingAction: phase != .listen,
                    onMore: {}
                )

                Group {
                    if phase == .listen {
                        AISessionListenView(onContinue: { phase = .speak })
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            phaseScrollContent
                        }
                    }
                }
            }
        }
    }

    private var phaseScrollContent: some View {
        VStack(spacing: 24) {
            if phase == .analyze || phase == .feedback {
                AISessionConnectedStepper(current: phase)
            } else {
                AISessionStepper(current: phase)
            }

            Group {
                switch phase {
                case .listen:
                    EmptyView()
                case .speak:
                    AISessionSpeakView(onContinue: { phase = .analyze })
                case .analyze:
                    AISessionAnalyzeView(onContinue: { phase = .feedback })
                case .feedback:
                    AISessionFeedbackView(
                        onPracticeAgain: { phase = .speak },
                        onNextSentence: { phase = .listen }
                    )
                }
            }
            .animation(.spring(response: 0.45, dampingFraction: 0.85), value: phase)

            Color.clear.frame(height: 28)
        }
        .padding(.horizontal, 20)
        .padding(.top, phase == .feedback ? 12 : 16)
        .padding(.bottom, phase == .feedback ? 32 : 20)
    }

    private var sessionBackground: Color {
        switch phase {
        case .analyze, .feedback:
            return AppColors.surface
        default:
            return AppColors.libraryBackground
        }
    }
}

#Preview {
    AISessionFlowView()
}

