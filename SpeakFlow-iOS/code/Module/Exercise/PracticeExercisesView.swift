//
//  PracticeExercisesView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Daily Practice Calendar & Plan
//

import SwiftUI

struct PracticeExercisesView: View {
    var body: some View {
        ZStack(alignment: .top) {
            AppColors.pageBackground
                .ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    
                    // Empty space for top app bar
                    Color.clear.frame(height: 70)
                    
                    headerSection
                    
                    weeklyCalendar
                    
                    bentoGrid
                    
                    therapyPlanSection
                    
                    motivationQuote
                    
                    // Extra space at bottom to clear the fixed CTA and tab bar
                    Color.clear.frame(height: 180)
                }
                .padding(.horizontal, 20)
            }
            
            // Top App Bar
            topAppBar
            
            // Floating CTA Button
            VStack {
                Spacer()
                continuePracticeButton
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100) // Clear the bottom tab bar
            }
        }
    }
    
    // MARK: - Top App Bar
    
    private var topAppBar: some View {
        HStack(spacing: 12) {
            // Profile Icon
            AsyncImage(url: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuAdmoxNsFP-GyUN-q4JmhIkULey3OvuP_jqsWyCZ2kocO4Zh0bAA3nxmhbyNY_krKq2mWEN_nnBvqM4Slqo79eObY4HWXo4KVSflWd5zToZ-Cf65Zl1S_rRc_TTwLuFuUhUK83o0Bzgv2mWlHuKotalMHnou-igf-lM9pFerNCPXGMQVULITLKm1I0iOc1-mbDv6e4GKhx30q776cPcoDjUh7FddxxFTKFE1HQ1smtuv6HaDOjJCoozAVNl94NpqmN2cgzb_yqfj3Qa")) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    Color.white
                }
            }
            .frame(width: 32, height: 32)
            .clipShape(Circle())
            .overlay(Circle().stroke(AppColors.primary.opacity(0.1), lineWidth: 1))
            .background(Circle().fill(AppColors.primaryContainer.opacity(0.2)))
            
            Text("StutterEase")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.primary)
                .tracking(-0.5)
            
            Spacer()
            
            NavigationLink(destination: ProfileSettingsView()) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background {
            Color.white.opacity(0.7)
                .background(.ultraThinMaterial)
                .ignoresSafeArea(edges: .top)
        }
        .overlay(
            VStack {
                Spacer()
                Divider().opacity(0.2)
            }
        )
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text("OCTOBER 2023")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .tracking(1.0)
                
                Text("Daily Practice")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppColors.onSurface)
            }
            
            Spacer()
            
            // Streak Badge
            HStack(spacing: 6) {
                Text("🔥")
                    .font(.system(size: 16))
                Text("7 Day Streak")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(AppColors.primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background {
                Capsule()
                    .fill(Color(hex: 0xFAF9FE).opacity(0.7))
                    .background(.ultraThinMaterial)
                    .overlay(Capsule().stroke(AppColors.primary.opacity(0.1), lineWidth: 1))
                    .shadow(color: .black.opacity(0.02), radius: 4, x: 0, y: 2)
            }
        }
    }
    
    // MARK: - Weekly Calendar
    
    private var weeklyCalendar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // MON
                calendarDay(day: "MON", date: "16", status: .done)
                // TUE
                calendarDay(day: "TUE", date: "17", status: .done)
                // WED (Today)
                calendarDay(day: "WED", date: "18", status: .today)
                // THU
                calendarDay(day: "THU", date: "19", status: .future)
                // FRI
                calendarDay(day: "FRI", date: "20", status: .future)
                // SAT
                calendarDay(day: "SAT", date: "21", status: .future)
            }
            .padding(.vertical, 8)
        }
        // Negative padding to allow scroll to edge of screen
        .padding(.horizontal, -20)
        .padding(.horizontal, 20)
    }
    
    enum DayStatus {
        case done, today, future
    }
    
    private func calendarDay(day: String, date: String, status: DayStatus) -> some View {
        VStack(spacing: 4) {
            Text(day)
                .font(.system(size: 11, weight: .bold))
                .opacity(status == .today ? 0.8 : 1.0)
            
            Text(date)
                .font(.system(size: status == .today ? 22 : 18, weight: .semibold))
            
            if status == .done {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(AppColors.primary)
                    .padding(.top, 2)
            } else if status == .today {
                Circle()
                    .fill(Color.white)
                    .frame(width: 6, height: 6)
                    .padding(.top, 2)
            }
        }
        .foregroundStyle(status == .today ? Color.white : AppColors.onSurfaceVariant)
        .frame(width: status == .today ? 58 : 54, height: status == .today ? 96 : 80)
        .background {
            if status == .today {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: AppColors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
            } else {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(hex: 0xFAF9FE))
                    .shadow(color: .black.opacity(0.04), radius: 12, x: 6, y: 6)
                    .shadow(color: .white.opacity(0.8), radius: 12, x: -6, y: -6)
                    .opacity(status == .future ? 0.6 : 1.0)
            }
        }
        .offset(y: status == .today ? -8 : 0)
    }
    
    // MARK: - Bento Grid
    
    private var bentoGrid: some View {
        HStack(spacing: 16) {
            // Daily Progress Ring
            VStack {
                ZStack {
                    Circle()
                        .stroke(AppColors.surfaceContainerHighest, lineWidth: 8)
                    
                    Circle()
                        .trim(from: 0, to: 0.5)
                        .stroke(
                            LinearGradient(colors: [AppColors.primary, AppColors.tertiary], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 0) {
                        Text("50%")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(AppColors.primary)
                        Text("Today")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppColors.onSurfaceVariant)
                    }
                }
                .padding(8)
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(hex: 0xFAF9FE))
                    .shadow(color: .black.opacity(0.04), radius: 12, x: 6, y: 6)
                    .shadow(color: .white.opacity(0.8), radius: 12, x: -6, y: -6)
            }
            
            // AI Recommendation
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 16))
                    Text("AI COACH")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.5)
                }
                .foregroundStyle(AppColors.secondary)
                .padding(.bottom, 8)
                
                Text("Try a ")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.onSurface) +
                Text("5-min Breathing Warm-up")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(AppColors.onSurface) +
                Text(" before your first session to relax.")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.onSurface)
                
                Spacer()
                
                ZStack {
                    Circle()
                        .fill(AppColors.secondaryContainer.opacity(0.3))
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "play.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(AppColors.secondary)
                        .offset(x: 1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .aspectRatio(1, contentMode: .fill)
            .padding(20)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.white.opacity(0.7))
                    .background(.ultraThinMaterial)
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.5), lineWidth: 0.5))
            }
        }
    }
    
    // MARK: - Today's Therapy Plan
    
    private var therapyPlanSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Today's Therapy Plan")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AppColors.onSurface)
                .padding(.horizontal, 4)
            
            VStack(spacing: 16) {
                // Task 1: Done
                planTaskRow(
                    icon: "checkmark.circle.fill",
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primaryContainer.opacity(0.1),
                    title: "Easy Onset Practice",
                    duration: "10 mins",
                    difficulty: "Light",
                    difficultyColor: AppColors.secondary,
                    state: .done
                )
                
                // Task 2: Current
                planTaskRow(
                    icon: "mic.fill",
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primary.opacity(0.1),
                    title: "Slow Speech Exercise",
                    duration: "8 mins",
                    difficulty: "Medium",
                    difficultyColor: AppColors.tertiary,
                    state: .current
                )
                
                // Task 3: Locked
                planTaskRow(
                    icon: "lock.fill",
                    iconColor: AppColors.onSurfaceVariant,
                    iconBg: AppColors.outlineVariant.opacity(0.2),
                    title: "Listen & Repeat",
                    duration: "15 mins",
                    difficulty: "",
                    difficultyColor: .clear,
                    state: .locked
                )
            }
        }
    }
    
    enum TaskState {
        case done, current, locked
    }
    
    private func planTaskRow(icon: String, iconColor: Color, iconBg: Color, title: String, duration: String, difficulty: String, difficultyColor: Color, state: TaskState) -> some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(iconBg)
                    .frame(width: 48, height: 48)
                
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(iconColor)
            }
            
            // Text Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(AppColors.onSurface)
                
                HStack(spacing: 8) {
                    Text(duration)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.7))
                    
                    if !difficulty.isEmpty {
                        Circle()
                            .fill(AppColors.outlineVariant)
                            .frame(width: 4, height: 4)
                        
                        Text(difficulty)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(difficultyColor)
                    }
                }
            }
            
            Spacer()
            
            // Action Icon
            if state == .done {
                Image(systemName: "chevron.right")
                    .font(.system(size: 20))
                    .foregroundStyle(AppColors.outlineVariant)
            } else if state == .current {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(AppColors.primary)
            } else if state == .locked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
        }
        .padding(24)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(state == .locked ? AppColors.surfaceVariant.opacity(0.3) : Color(hex: 0xFAF9FE))
                .shadow(color: .black.opacity(state == .locked ? 0 : 0.04), radius: 12, x: 6, y: 6)
                .shadow(color: .white.opacity(state == .locked ? 0 : 0.8), radius: 12, x: -6, y: -6)
                .overlay(
                    Group {
                        if state == .current {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .stroke(AppColors.primary.opacity(0.2), lineWidth: 2)
                        }
                    }
                )
        }
        .overlay(
            Group {
                if state == .current {
                    HStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppColors.primary)
                            .frame(width: 6)
                            .padding(.vertical, 16)
                        Spacer()
                    }
                }
            }
        )
        .opacity(state == .locked ? 0.5 : 1.0)
        .saturation(state == .locked ? 0 : 1.0)
    }
    
    // MARK: - Motivation Quote
    
    private var motivationQuote: some View {
        Text("\"Progress is a marathon, not a sprint. You're doing great.\"")
            .font(.system(size: 15))
            .foregroundStyle(AppColors.onSurfaceVariant)
            .italic()
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .padding(.vertical, 24)
    }
    
    // MARK: - Continue Practice Button
    
    private var continuePracticeButton: some View {
        Button {
            // Action
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "play.fill")
                    .font(.system(size: 18))
                Text("Continue Practice")
                    .font(.system(size: 18, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background {
                LinearGradient(colors: [AppColors.primary, AppColors.tertiary], startPoint: .leading, endPoint: .trailing)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: AppColors.primary.opacity(0.3), radius: 12, x: 0, y: 6)
            }
        }
        .buttonStyle(ExerciseCardStyle())
    }
}

// Custom Button Style for Neumorphic pressing effect
struct ExerciseCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

#Preview {
    PracticeExercisesView()
}
