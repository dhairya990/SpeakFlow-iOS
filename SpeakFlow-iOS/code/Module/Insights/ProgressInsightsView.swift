//
//  ProgressInsightsView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Progress Insights - Updated Theme
//

import SwiftUI

struct DailyFluency: Identifiable {
    let id = UUID()
    let day: String
    let score: CGFloat // 0.0 to 1.0
    let isActive: Bool
}

struct ProgressInsightsView: View {
    @State private var animateChart = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.4
    
    // Stitch Mock weekly data
    let weeklyData = [
        DailyFluency(day: "M", score: 0.65, isActive: false),
        DailyFluency(day: "T", score: 0.72, isActive: false),
        DailyFluency(day: "W", score: 0.60, isActive: false),
        DailyFluency(day: "T", score: 0.84, isActive: true),
        DailyFluency(day: "F", score: 0.0, isActive: false),
        DailyFluency(day: "S", score: 0.0, isActive: false),
        DailyFluency(day: "S", score: 0.0, isActive: false)
    ]
    
    var body: some View {
        ZStack(alignment: .top) {
            // Main Content Scrollable Area
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 24) {
                    // Empty space to push contents below the fixed top app bar
                    Color.clear.frame(height: 80)
                    
                    fluencyOverviewCard
                    
                    weeklyTrendsSection
                    
                    activityBreakdownSection
                    
                    recentAchievementsSection
                    
                    // Extra space at bottom to clear the floating bottom tab bar
                    Color.clear.frame(height: 120)
                }
                .padding(.horizontal, 20)
            }
            
            // Fixed Top App Bar
            headerView
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.75).delay(0.1)) {
                animateChart = true
            }
        }
    }
    
    // MARK: - Top App Bar
    
    private var headerView: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Insights")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(AppColors.premiumGradient)
                
                Spacer()
                
                HStack(spacing: 8) {
                    Button {
                        // Calendar Action
                    } label: {
                        Image(systemName: "calendar")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppColors.primary)
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(0.45))
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                            )
                    }
                    
                    Button {
                        // Share Action
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(AppColors.primary)
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(0.45))
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background {
                Color.white.opacity(0.5)
                    .background(.ultraThinMaterial)
                    .ignoresSafeArea(edges: .top)
            }
            
            Divider()
                .opacity(0.1)
        }
    }
    
    // MARK: - Fluency Overview Card
    
    private var fluencyOverviewCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Overall Fluency")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                
                Spacer()
                
                // Trend badge: green
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                    Text("+5%")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundStyle(Color(hex: 0x15803D)) // green-700
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color(hex: 0xDCFCE7)) // green-100
                .clipShape(Capsule())
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("84%")
                        .font(.system(size: 54, weight: .black))
                        .foregroundStyle(AppColors.premiumGradient)
                    
                    Text("Target: 90%")
                        .font(.system(size: 14, weight: .semibold))
                        .italic()
                        .foregroundStyle(AppColors.onSurfaceVariant.opacity(0.6))
                }
            }
            
            Text("You've reached your highest weekly fluency score yet! Consistent practice with Easy Onsets is paying off.")
                .font(.system(size: 14))
                .lineSpacing(4)
                .foregroundStyle(AppColors.onSurfaceVariant)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.white.opacity(0.45))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                )
                .shadow(color: AppColors.primary.opacity(0.03), radius: 32, y: 8)
        }
        .overlay(alignment: .topTrailing) {
            // Soft pulsing glow in the background
            Circle()
                .fill(AppColors.primary.opacity(0.1))
                .frame(width: 140, height: 140)
                .blur(radius: 24)
                .offset(x: 30, y: -30)
                .scaleEffect(pulseScale)
                .opacity(pulseOpacity)
                .allowsHitTesting(false)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
                pulseScale = 1.15
                pulseOpacity = 0.5
            }
        }
    }
    
    // MARK: - Weekly Trends Chart
    
    private var weeklyTrendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Weekly Trends")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(AppColors.onSurface)
                
                Spacer()
                
                if #available(iOS 16.0, *) {
                    Text("LAST 7 DAYS")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(AppColors.primary)
                        .tracking(0.5)
                } else {
                    // Fallback on earlier versions
                }
            }
            
            VStack(spacing: 16) {
                // Bars container
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(weeklyData) { item in
                        VStack(spacing: 8) {
                            GeometryReader { barGeom in
                                ZStack(alignment: .bottom) {
                                    // Background track
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(item.isActive ? AppColors.primary.opacity(0.1) : AppColors.primary.opacity(0.05))
                                    
                                    // Filled bar
                                    if item.score > 0 {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(AppColors.premiumGradient)
                                            .frame(height: barGeom.size.height * (animateChart ? item.score : 0))
                                            .overlay {
                                                if item.isActive {
                                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                        .stroke(AppColors.primary.opacity(0.2), lineWidth: 2)
                                                        .padding(-2)
                                                }
                                            }
                                    } else {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .fill(AppColors.onSurfaceVariant.opacity(0.1))
                                            .frame(height: barGeom.size.height * (animateChart ? 0.02 : 0))
                                    }
                                }
                            }
                            .frame(height: 128)
                            
                            // Day label
                            Text(item.day)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(item.isActive ? AppColors.primary : AppColors.onSurfaceVariant.opacity(0.5))
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                
                Divider()
                    .opacity(0.1)
                
                // Legend
                HStack(spacing: 6) {
                    Circle()
                        .fill(AppColors.premiumGradient)
                        .frame(width: 8, height: 8)
                    
                    Text("Daily Fluency %")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
            }
            .padding(20)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.white.opacity(0.45))
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                    )
                    .shadow(color: .black.opacity(0.02), radius: 8, y: 4)
            }
        }
    }
    
    // MARK: - Activity Breakdown Section
    
    private var activityBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Activity Breakdown")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(AppColors.onSurface)
            
            VStack(spacing: 12) {
                ActivityBreakdownItem(
                    iconName: "waveform.path.ecg",
                    iconColor: Color(hex: 0x2563EB), // blue-600
                    iconBgColor: Color(hex: 0xDBEAFE), // blue-100
                    title: "Easy Onset",
                    duration: "42m",
                    progress: 0.75
                )
                
                ActivityBreakdownItem(
                    iconName: "hand.tap.fill",
                    iconColor: Color(hex: 0x9333EA), // purple-600
                    iconBgColor: Color(hex: 0xF3E8FF), // purple-100
                    title: "Light Contact",
                    duration: "28m",
                    progress: 0.45
                )
                
                ActivityBreakdownItem(
                    iconName: "pause.circle.fill",
                    iconColor: Color(hex: 0x0D9488), // teal-600
                    iconBgColor: Color(hex: 0xCCFBF1), // teal-100
                    title: "Pausing",
                    duration: "15m",
                    progress: 0.30
                )
            }
        }
    }
    
    // MARK: - Recent Achievements Section
    
    private var recentAchievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Achievements")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(AppColors.onSurface)
                
                Spacer()
                
                Button {
                    // See All action
                } label: {
                    Text("SEE ALL")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(AppColors.primary)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    AchievementCard(
                        iconName: "star.fill",
                        iconColor: Color(hex: 0xD97706), // amber-600
                        iconBgColor: Color(hex: 0xFEF3C7), // amber-100
                        title: "7-Day Streak"
                    )
                    
                    AchievementCard(
                        iconName: "sparkles",
                        iconColor: AppColors.primary,
                        iconBgColor: AppColors.primary.opacity(0.1),
                        title: "Fluency Peak"
                    )
                    
                    AchievementCard(
                        iconName: "book.fill",
                        iconColor: Color(hex: 0x9333EA), // purple-600
                        iconBgColor: Color(hex: 0xF3E8FF), // purple-100
                        title: "Deep Practice"
                    )
                }
                .padding(.vertical, 4)
            }
        }
    }
}

// MARK: - Helper Components

struct ActivityBreakdownItem: View {
    let iconName: String
    let iconColor: Color
    let iconBgColor: Color
    let title: String
    let duration: String
    let progress: CGFloat
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(iconBgColor)
                    .frame(width: 40, height: 40)
                
                Image(systemName: iconName)
                    .font(.system(size: 20))
                    .foregroundStyle(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(AppColors.onSurface)
                    
                    Spacer()
                    
                    Text(duration)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
                
                // Custom progress bar
                GeometryReader { geom in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(iconColor.opacity(0.12))
                            .frame(height: 6)
                        
                        Capsule()
                            .fill(iconColor)
                            .frame(width: geom.size.width * progress, height: 6)
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.45))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.01), radius: 8, y: 4)
        }
    }
}

struct AchievementCard: View {
    let iconName: String
    let iconColor: Color
    let iconBgColor: Color
    let title: String
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(iconBgColor)
                    .frame(width: 48, height: 48)
                
                Image(systemName: iconName)
                    .font(.system(size: 20))
                    .foregroundStyle(iconColor)
            }
            
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(AppColors.onSurface)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 104)
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color.white.opacity(0.45))
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.01), radius: 8, y: 4)
        }
    }
}

#Preview {
    ZStack {
        AppColors.pageBackground
            .ignoresSafeArea()
        ProgressInsightsView()
    }
}
