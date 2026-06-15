import SwiftUI

struct AISessionTopBar: View {
    let title: String
    let onBack: () -> Void
    var showsTrailingAction: Bool = true
    let onMore: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppColors.primary)
                    .frame(width: 40, height: 40)
                    .background(AppColors.surface.opacity(0.001))
                    .clipShape(Circle())
            }

            Spacer()

            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppColors.onSurface)

            Spacer()

            if showsTrailingAction {
                Button(action: onMore) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(AppColors.primary)
                        .frame(width: 40, height: 40)
                        .background(AppColors.surface.opacity(0.001))
                        .clipShape(Circle())
                }
            } else {
                Color.clear.frame(width: 40, height: 40)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 64)
        .background {
            Rectangle()
                .fill(AppColors.surface.opacity(0.82))
                .background(.ultraThinMaterial)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(AppColors.outlineVariant.opacity(0.35))
                        .frame(height: 0.5)
                }
                .ignoresSafeArea(edges: .top)
        }
    }
}

struct AISessionStepper: View {
    let current: AISessionPhase

    private let circleSize: CGFloat = 32
    private let ringPadding: CGFloat = 6
    private let iconSize: CGFloat = 16
    private let labelSize: CGFloat = 10

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(AISessionPhase.allCases.enumerated()), id: \.offset) { index, item in
                if index > 0 {
                    Rectangle()
                        .fill(AppColors.surfaceVariant)
                        .frame(height: 2)
                        .padding(.top, stepRowHeight / 2 - 1)
                        .frame(maxWidth: .infinity)
                }

                VStack(spacing: 6) {
                    stepCircle(for: item)
                        .frame(maxWidth: .infinity)

                    Text(stepSubtitle(for: item))
                        .font(.system(size: labelSize, weight: current == item ? .bold : .semibold))
                        .foregroundStyle(current == item ? AppColors.primary : AppColors.onSurfaceVariant)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 8)
    }

    private var stepRowHeight: CGFloat { circleSize + ringPadding * 2 }

    private func stepCircle(for item: AISessionPhase) -> some View {
        let isCurrent = item == current
        let isCompleted = item.rawValue < current.rawValue

        return ZStack {
            Circle()
                .fill(AppColors.libraryBackground)
                .frame(width: stepRowHeight + 4, height: stepRowHeight + 4)

            if isCurrent {
                Circle()
                    .stroke(AppColors.primary.opacity(0.20), lineWidth: 3)
                    .frame(width: stepRowHeight, height: stepRowHeight)
            }

            Circle()
                .fill(isCurrent ? AppColors.primary : (isCompleted ? AppColors.primaryFixed : AppColors.surfaceContainer))
                .frame(width: circleSize, height: circleSize)
                .overlay {
                    if !isCurrent && !isCompleted {
                        Circle().stroke(AppColors.outlineVariant.opacity(0.20), lineWidth: 1)
                    }
                }
                .shadow(color: isCurrent ? AppColors.primary.opacity(0.12) : .clear, radius: 6, y: 4)

            Image(systemName: stepIcon(for: item, isCompleted: isCompleted))
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(isCurrent ? Color.white : (isCompleted ? AppColors.primary : AppColors.onSurfaceVariant))
        }
        .frame(width: stepRowHeight + 4, height: stepRowHeight + 4)
    }

    private func stepIcon(for item: AISessionPhase, isCompleted: Bool) -> String {
        if isCompleted { return "checkmark" }
        if item == .listen && current == .listen { return "speaker.wave.2.fill" }
        return item.icon
    }

    private func stepSubtitle(for item: AISessionPhase) -> String {
        switch item {
        case .speak where current == .listen:
            return "0:00 / 0:08"
        case .speak where current == .speak:
            return "0:01 / 0:08"
        default:
            return item.title
        }
    }
}

struct AISessionNeuCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 16, x: 8, y: 8)
            .shadow(color: .white.opacity(0.9), radius: 16, x: -8, y: -8)
    }
}

extension View {
    func aiNeuCard() -> some View { modifier(AISessionNeuCard()) }
}

struct AISessionGlassPanel: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .background(Color.white.opacity(0.70))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 0.5)
            }
    }
}

extension View {
    func aiGlassPanel() -> some View { modifier(AISessionGlassPanel()) }
}

// MARK: - Connected stepper (Analyze / Feedback phases)

struct AISessionConnectedStepper: View {
    let current: AISessionPhase

    private let circleSize: CGFloat = 32
    private let ringPadding: CGFloat = 6
    private let iconSize: CGFloat = 16
    private let labelSize: CGFloat = 10

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(AISessionPhase.allCases.enumerated()), id: \.offset) { index, item in
                if index > 0 {
                    Rectangle()
                        .fill(connectorColor(before: item))
                        .frame(height: 2)
                        .padding(.top, stepRowHeight / 2 - 1)
                        .frame(maxWidth: .infinity)
                }

                VStack(spacing: 6) {
                    stepCircle(for: item)
                        .frame(maxWidth: .infinity)

                    Text(item.title)
                        .font(.system(size: labelSize, weight: item == current ? .bold : .semibold))
                        .foregroundStyle(labelColor(for: item))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 8)
    }

    private var stepRowHeight: CGFloat { circleSize + ringPadding * 2 }

    private func stepCircle(for item: AISessionPhase) -> some View {
        let isCurrent = item == current
        let isCompleted = item.rawValue < current.rawValue

        return ZStack {
            Circle()
                .fill(AppColors.surface)
                .frame(width: stepRowHeight + 4, height: stepRowHeight + 4)

            if isCurrent {
                Circle()
                    .stroke(AppColors.primary.opacity(0.20), lineWidth: 3)
                    .frame(width: stepRowHeight, height: stepRowHeight)
            }

            Circle()
                .fill(circleFill(isCurrent: isCurrent, isCompleted: isCompleted))
                .frame(width: circleSize, height: circleSize)
                .overlay {
                    if !isCurrent && !isCompleted {
                        Circle().stroke(AppColors.outlineVariant.opacity(0.20), lineWidth: 1)
                    }
                }
                .shadow(color: isCurrent ? AppColors.primary.opacity(0.12) : .clear, radius: 6, y: 4)

            Image(systemName: stepIcon(for: item, isCompleted: isCompleted, isCurrent: isCurrent))
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(iconColor(isCurrent: isCurrent, isCompleted: isCompleted))
        }
        .frame(width: stepRowHeight + 4, height: stepRowHeight + 4)
    }

    private func labelColor(for item: AISessionPhase) -> Color {
        if item == current { return AppColors.primary }
        if item.rawValue > current.rawValue { return AppColors.onSurfaceVariant.opacity(0.40) }
        return AppColors.onSurfaceVariant
    }

    private func circleFill(isCurrent: Bool, isCompleted: Bool) -> Color {
        if isCurrent { return AppColors.primary }
        if isCompleted { return AppColors.primaryFixed }
        return AppColors.surfaceContainerHighest
    }

    private func iconColor(isCurrent: Bool, isCompleted: Bool) -> Color {
        if isCurrent { return .white }
        if isCompleted { return AppColors.primary }
        return AppColors.onSurfaceVariant.opacity(0.40)
    }

    private func stepIcon(for item: AISessionPhase, isCompleted: Bool, isCurrent: Bool) -> String {
        if isCompleted { return "checkmark" }
        if isCurrent && item == .analyze { return "brain.head.profile" }
        if isCurrent && item == .feedback { return "checklist" }
        if item == .feedback { return "text.bubble" }
        return item.icon
    }

    private func connectorColor(before item: AISessionPhase) -> Color {
        (item.rawValue - 1) < current.rawValue ? AppColors.primaryFixed : AppColors.surfaceVariant
    }
}

// MARK: - Loading spinner

struct AISessionLoadingSpinner: View {
    @State private var rotation: Double = 0

    var body: some View {
        Circle()
            .trim(from: 0.12, to: 0.88)
            .stroke(AppColors.primary, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            .frame(width: 20, height: 20)
            .rotationEffect(.degrees(rotation))
            .onAppear {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
            }
    }
}

