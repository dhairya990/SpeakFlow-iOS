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
                    
                    // Empty space for top safe area
                    Color.clear.frame(height: 20)
                    
                    headerSection
                    
                    weeklyCalendar
                    
                    bentoGrid
                    
                    therapyPlanSection
                    
                    motivationQuote
                    
                    // Extra space at bottom to clear the fixed tab bar
                    Color.clear.frame(height: 120)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                if #available(iOS 16.0, *) {
                    Text("OCTOBER 2023")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .tracking(1.0)
                } else {
                    // Fallback on earlier versions
                }
                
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
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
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
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 14))
                    Text("AI COACH")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.5)
                }
                .foregroundStyle(AppColors.secondary)
                
                Text("Try a **5-min Breathing Warm-up** before your first session to relax.")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.onSurface)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                
                HStack {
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
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(hex: 0xFAF9FE))
                    .shadow(color: .black.opacity(0.04), radius: 12, x: 6, y: 6)
                    .shadow(color: .white.opacity(0.8), radius: 12, x: -6, y: -6)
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
                    .fixedSize(horizontal: false, vertical: true)
                    .lineLimit(nil)
                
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
        if #available(iOS 16.0, *) {
           return Text("\"Progress is a marathon, not a sprint. You're doing great.\"")
                .font(.system(size: 15))
                .foregroundStyle(AppColors.onSurfaceVariant)
                .italic()
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.vertical, 24)
        } else {
            // Fallback on earlier versions
        }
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
