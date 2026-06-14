//
//  TherapyPlanSheetView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Today's Therapy Plan
//

import SwiftUI

// MARK: - Models

private enum TherapyTaskStatus {
    case completed
    case inProgress
    case locked

    var iconName: String {
        switch self {
        case .completed: "checkmark.circle.fill"
        case .inProgress: "play.fill"
        case .locked: "lock.fill"
        }
    }
}

private struct TherapyTask: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let status: TherapyTaskStatus
}

// MARK: - Sheet content

struct TherapyPlanSheetView: View {
    var onDismiss: () -> Void
    var bottomInset: CGFloat = 0

    private let progress: CGFloat = 0.72
    private let completedMinutes = 18
    private let goalMinutes = 25

    private let tasks: [TherapyTask] = [
        TherapyTask(title: "Easy Onset Practice", subtitle: "10 mins • Completed", status: .completed),
        TherapyTask(title: "Breathing Exercise", subtitle: "5 mins • Completed", status: .completed),
        TherapyTask(title: "Slow Speech Practice", subtitle: "8 mins • In Progress", status: .inProgress),
        TherapyTask(title: "Listen & Repeat Session", subtitle: "15 mins • Locked", status: .locked),
    ]

    private let coachAvatarURL = URL(
        string: "https://lh3.googleusercontent.com/aida-public/AB6AXuAdIc-Wn5Mk3tX3Dpj8VAtftWa4Jj9bTEYkD-4ANWmYJFbkAPQMRrxiiMy6Qw2vTdzXl64OdPbr3bMm96QFdZncEkBRVCTm7zngS7i17UPlRW8i_CZpGzf5aNghshvKtrE9JcLnfu4c0N5Ws3fTtUnI9n1uCbHIp2KgnefggovP8na3PLZ5-_F8_GXtayPdYuBSj_tyHMcH3DCx6byJO0o6iYpuNBQOH91h4fdo6R4amRHwM-BcuG20Xuoog9yxcH6wAVt39pgjWSNw"
    )

    @State private var ringProgress: CGFloat = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.5

    var body: some View {
        VStack(spacing: 0) {
            dragHandle
            sheetHeader

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    progressRingSection
                    coachingCard
                    tasksSection
                }
                .padding(.horizontal, 24)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }

            sheetFooter
        }
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.92))
        .background(.ultraThinMaterial)
        .clipShape(UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
        .shadow(color: .black.opacity(0.12), radius: 24, y: -8)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                ringProgress = progress
            }
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                pulseScale = 1.05
                pulseOpacity = 0.8
            }
        }
    }

    private var dragHandle: some View {
        Capsule()
            .fill(AppColors.outlineVariant.opacity(0.40))
            .frame(width: 48, height: 6)
            .padding(.top, 12)
            .padding(.bottom, 8)
    }

    // MARK: - Header

    private var sheetHeader: some View {
        HStack {
            Text("Today's Therapy Plan")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.onSurface)

            Spacer()

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.outline)
                    .frame(width: 32, height: 32)
                    .background(AppColors.surfaceContainerHigh, in: Circle())
            }
            .buttonStyle(TherapyPlanPressStyle())
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
    }

    // MARK: - Progress ring

    private var progressRingSection: some View {
        ZStack {
            Circle()
                .fill(AppColors.secondaryContainer.opacity(0.20))
                .frame(width: 168, height: 168)
                .scaleEffect(pulseScale)
                .opacity(pulseOpacity)

            Circle()
                .stroke(AppColors.surfaceContainerHigh, lineWidth: 12)
                .frame(width: 148, height: 148)

            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(
                    AppColors.primary,
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .frame(width: 148, height: 148)
                .rotationEffect(.degrees(-90))

            VStack(spacing: 4) {
                Text("TODAY")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppColors.outline)
                    .tracking(1.5)

                Text("72%")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(AppColors.primary)

                Text("\(completedMinutes) / \(goalMinutes) mins")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
        .frame(width: 176, height: 176)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Coaching card

    private var coachingCard: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack(alignment: .bottomTrailing) {
                AsyncImage(url: coachAvatarURL) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        Image("OnboardingAIAvatar")
                            .resizable()
                            .scaledToFill()
                    }
                }
                .frame(width: 48, height: 48)
                .clipShape(Circle())

                Circle()
                    .fill(Color.green)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                    .offset(x: 2, y: 2)
            }

            Text(coachingMessage)
                .font(.system(size: 15))
                .foregroundStyle(AppColors.onSurface)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(AppColors.surface)
                .shadow(color: .black.opacity(0.04), radius: 8, x: 8, y: 8)
                .shadow(color: .white.opacity(0.8), radius: 8, x: -8, y: -8)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
                )
        }
    }

    private var coachingMessage: AttributedString {
        var message = AttributedString("Great momentum, Alex! Completing your Slow Speech exercise today will help maintain your ")
        var streak = AttributedString("12-day streak")
        streak.font = .system(size: 15, weight: .bold)
        streak.foregroundColor = AppColors.tertiary
        message.append(streak)
        message.append(AttributedString("."))
        return message
    }

    // MARK: - Tasks

    private var tasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("DAILY TASKS")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(AppColors.outline)
                .tracking(2)
                .padding(.horizontal, 4)

            ForEach(tasks) { task in
                TherapyTaskRow(task: task)
            }
        }
    }

    // MARK: - Footer

    private var sheetFooter: some View {
        VStack(spacing: 16) {
            Button {
                onDismiss()
            } label: {
                HStack(spacing: 8) {
                    Text("Continue Practice")
                        .font(.system(size: 13, weight: .medium))
                    Image(systemName: "arrow.forward")
                        .font(.system(size: 18, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(AppColors.primaryButton, in: Capsule())
                .shadow(color: AppColors.primary.opacity(0.20), radius: 10, y: 4)
            }
            .buttonStyle(TherapyPlanPressStyle())

            Button(action: onDismiss) {
                Text("Dismiss")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppColors.outline)
            }
            .buttonStyle(TherapyPlanPressStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, bottomInset + 20)
        .background {
            Rectangle()
                .fill(.white.opacity(0.40))
                .background(.ultraThinMaterial)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.white.opacity(0.20))
                        .frame(height: 0.5)
                }
        }
    }
}

// MARK: - Task row

private struct TherapyTaskRow: View {
    let task: TherapyTask

    var body: some View {
        HStack(spacing: 16) {
            statusIcon

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 13, weight: task.status == .inProgress ? .bold : .medium))
                    .foregroundStyle(titleColor)
                    .strikethrough(task.status == .completed, color: AppColors.outline.opacity(0.3))

                Text(task.subtitle)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(subtitleColor)
            }

            Spacer(minLength: 0)

            if task.status == .inProgress {
                HStack(spacing: 10) {
                    Text("NEXT")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(AppColors.primary, in: Capsule())

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppColors.primary)
                }
            } else {
                Image(systemName: task.status == .locked ? "lock.fill" : "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(trailingIconColor)
            }
        }
        .padding(16)
        .background { rowBackground }
        .overlay { rowBorder }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .opacity(task.status == .locked ? 0.6 : task.status == .completed ? 0.85 : 1)
    }

    private var statusIcon: some View {
        Image(systemName: task.status.iconName)
            .font(.system(size: task.status == .inProgress ? 16 : 18))
            .foregroundStyle(iconForeground)
            .frame(width: 40, height: 40)
            .background(iconBackground, in: Circle())
    }

    private var iconForeground: Color {
        switch task.status {
        case .completed: Color.green
        case .inProgress: .white
        case .locked: AppColors.outline
        }
    }

    private var iconBackground: Color {
        switch task.status {
        case .completed: Color.green.opacity(0.12)
        case .inProgress: AppColors.primaryContainer
        case .locked: AppColors.surfaceContainer
        }
    }

    private var titleColor: Color {
        switch task.status {
        case .inProgress: AppColors.primary
        case .locked: AppColors.onSurfaceVariant
        default: AppColors.onSurface
        }
    }

    private var subtitleColor: Color {
        task.status == .inProgress ? AppColors.primary.opacity(0.7) : AppColors.outline
    }

    private var trailingIconColor: Color {
        task.status == .inProgress ? AppColors.primary : AppColors.outlineVariant
    }

    @ViewBuilder
    private var rowBackground: some View {
        switch task.status {
        case .completed:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AppColors.surface)
                .shadow(color: .black.opacity(0.04), radius: 8, x: 4, y: 4)
                .shadow(color: .white, radius: 8, x: -4, y: -4)
        case .inProgress:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AppColors.primaryContainer.opacity(0.05))
        case .locked:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AppColors.surfaceContainerLow)
        }
    }

    @ViewBuilder
    private var rowBorder: some View {
        switch task.status {
        case .completed:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
        case .inProgress:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AppColors.primaryContainer, lineWidth: 2)
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(AppColors.primary)
                        .frame(width: 4)
                        .padding(.vertical, 14)
                }
        case .locked:
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AppColors.surfaceContainer, lineWidth: 1)
        }
    }
}

// MARK: - Overlay

struct TherapyPlanOverlay: View {
    @Binding var isPresented: Bool

    @State private var backdropOpacity: Double = 0
    @State private var sheetOffset: CGFloat = 700

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Color.black.opacity(0.04 * backdropOpacity)
                    .background(.ultraThinMaterial.opacity(0.35 * backdropOpacity))
                    .ignoresSafeArea()
                    .onTapGesture { dismissSheet() }

                TherapyPlanSheetView(
                    onDismiss: dismissSheet,
                    bottomInset: geometry.safeAreaInsets.bottom
                )
                .frame(maxHeight: geometry.size.height * 0.86)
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
            sheetOffset = 700
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
            isPresented = false
        }
    }
}

// MARK: - Press style

private struct TherapyPlanPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        AppColors.pageBackground.ignoresSafeArea()
        TherapyPlanOverlay(isPresented: .constant(true))
    }
}
