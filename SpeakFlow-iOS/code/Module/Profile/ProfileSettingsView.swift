//
//  ProfileSettingsView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Profile & Settings
//

import SwiftUI

struct ProfileSettingsView: View {
    @State private var speechSensitivity: Double = 75.0
    @State private var hapticFeedbackEnabled: Bool = true
    @State private var darkModeEnabled: Bool = false
    
    var body: some View {
        if #available(iOS 16.0, *) {
            ZStack(alignment: .top) {
                // Screen Background
                AppColors.pageBackground
                    .ignoresSafeArea()
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 24) {
                        profileHeroSection
                        
                        therapyGoalsSection
                        
                        speechSettingsSection
                        
                        appearanceSettingsSection
                        
                        signOutButton
                        
                        // Version info
                        if #available(iOS 16.0, *) {
                            Text("Version 2.4.0 (Build 452)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(AppColors.outlineVariant)
                                .textCase(.uppercase)
                                .tracking(1.0)
                                .padding(.top, 16)
                        } else {
                            // Fallback on earlier versions
                        }
                        
                        // Extra space at bottom to clear the floating bottom tab bar
                        Color.clear.frame(height: 120)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        } else {
            // Fallback on earlier versions
        }
    }
    
    // MARK: - Profile Hero
    
    private var profileHeroSection: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                // Gradient ring around avatar
                Circle()
                    .fill(AppColors.premiumGradient)
                    .frame(width: 96, height: 96)
                
                // Avatar image
                AsyncImage(url: URL(string: "https://lh3.googleusercontent.com/aida-public/AB6AXuDVisRPg93e27yxEf0bXaxz6qDrBLnSisBRzkbn9SXFMmltGj1JWENX7CSq-H_THCTluOJuKw3hOQTFvxnINe6sEEjXJJySHpnbsJKUvzhbcZAUdXJWT0J7co30ygb4cb5JrVjqduQUnSi4St4_b0_ql9X-icK7etMVtjok3iAOUZr896ukKHv8Cl58eaW6O1bPJP7ygPbbxYy7zpAsH9MPQRFFGaXx8XytzIcbteyaXoX6LmYfrtRiCnTuD3Pfe7NqPNl3S3ssSCY")) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        Color.white
                    }
                }
                .frame(width: 88, height: 88)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                
                // Edit button
                Button {
                    // Edit action
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(AppColors.primary)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(AppColors.pageBackground, lineWidth: 2))
                }
                .offset(x: 4, y: 4)
            }
            .padding(.bottom, 8)
            
            Text("Julian Walters")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(AppColors.onSurface)
            
            Text("Premium Member • Since Jan 2024")
                .font(.system(size: 15))
                .foregroundStyle(AppColors.onSurfaceVariant)
        }
    }
    
    // MARK: - Therapy Goals
    
    private var therapyGoalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if #available(iOS 16.0, *) {
                Text("THERAPY GOALS")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .tracking(1.0)
            } else {
                // Fallback on earlier versions
            }
            
            HStack(spacing: 12) {
                // Goal 1
                neumorphicGoalCard(
                    icon: "mic.circle.fill",
                    color: AppColors.primary,
                    title: "Daily Practice",
                    value: "15m"
                )
                
                // Goal 2
                neumorphicGoalCard(
                    icon: "sparkles",
                    color: AppColors.tertiary,
                    title: "AI Feedback",
                    value: "Real-time"
                )
            }
        }
    }
    
    private func neumorphicGoalCard(icon: String, color: Color, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(color)
            
            Spacer(minLength: 0)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                Text(value)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(AppColors.onSurface)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 128)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(hex: 0xFAF9FE)) // Matches surface
                .shadow(color: .black.opacity(0.04), radius: 12, x: 6, y: 6)
                .shadow(color: .white.opacity(0.8), radius: 12, x: -6, y: -6)
        }
    }
    
    // MARK: - Speech Settings
    
    private var speechSettingsSection: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 8) {
                Image(systemName: "waveform")
                    .font(.system(size: 18))
                Text("SPEECH CALIBRATION")
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(0.5)
                Spacer()
            }
            .foregroundStyle(AppColors.onSurfaceVariant)
            .padding(24)
            
            Divider().opacity(0.3)
            
            // Slider Content
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .bottom) {
                    Text("Speech Sensitivity")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppColors.onSurface)
                    Spacer()
                    Text("\(Int(speechSensitivity))%")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppColors.primary)
                }
                
                Slider(value: $speechSensitivity, in: 0...100)
                    .tint(AppColors.primary)
                
                Text("Adjust how strictly the AI detects pauses and prolongations during your practice sessions.")
                    .font(.system(size: 12))
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .lineSpacing(2)
            }
            .padding(24)
            
            // Haptic Feedback Toggle
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color(hex: 0x74E7FF).opacity(0.3)) // secondary-container/30
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "iphone.radiowaves.left.and.right")
                        .font(.system(size: 18))
                        .foregroundStyle(AppColors.secondary)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Haptic Feedback")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(AppColors.onSurface)
                    Text("Gentle nudges during speech blocks")
                        .font(.system(size: 12))
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
                
                Spacer()
                
                Toggle("", isOn: $hapticFeedbackEnabled)
                    .labelsHidden()
                    .tint(AppColors.primary)
            }
            .padding(24)
        }
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(hex: 0xFAF9FE))
                .shadow(color: .black.opacity(0.04), radius: 12, x: 6, y: 6)
                .shadow(color: .white.opacity(0.8), radius: 12, x: -6, y: -6)
        }
    }
    
    // MARK: - Appearance & App Settings
    
    private var appearanceSettingsSection: some View {
        VStack(spacing: 0) {
            // Dark Mode
            settingsRow(
                icon: "moon.fill",
                iconColor: AppColors.primary,
                iconBg: AppColors.primary.opacity(0.1),
                title: "Dark Mode"
            ) {
                Toggle("", isOn: $darkModeEnabled)
                    .labelsHidden()
                    .tint(AppColors.primary)
            }
            
            Divider().opacity(0.2)
            
            // Reminders
            settingsRow(
                icon: "bell.fill",
                iconColor: AppColors.tertiary,
                iconBg: AppColors.tertiary.opacity(0.1),
                title: "Reminders"
            ) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.outlineVariant)
            }
            
            Divider().opacity(0.2)
            
            // Privacy
            settingsRow(
                icon: "lock.fill",
                iconColor: AppColors.error,
                iconBg: AppColors.errorContainer.opacity(0.3),
                title: "Privacy & Security"
            ) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.outlineVariant)
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(hex: 0xFAF9FE))
                .shadow(color: .black.opacity(0.04), radius: 12, x: 6, y: 6)
                .shadow(color: .white.opacity(0.8), radius: 12, x: -6, y: -6)
        }
    }
    
    private func settingsRow<Content: View>(
        icon: String,
        iconColor: Color,
        iconBg: Color,
        title: String,
        @ViewBuilder trailingAction: () -> Content
    ) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(iconBg)
                    .frame(width: 32, height: 32)
                
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(iconColor)
            }
            
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(AppColors.onSurface)
            
            Spacer()
            
            trailingAction()
        }
        .padding(24)
    }
    
    // MARK: - Sign Out Button
    
    private var signOutButton: some View {
        Button {
            // Sign Out Action
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 16, weight: .semibold))
                Text("Sign Out")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(AppColors.error)
            .padding(24)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color(hex: 0xFAF9FE))
                    .shadow(color: .black.opacity(0.04), radius: 12, x: 6, y: 6)
                    .shadow(color: .white.opacity(0.8), radius: 12, x: -6, y: -6)
            }
        }
    }
}

#Preview {
    ProfileSettingsView()
}
