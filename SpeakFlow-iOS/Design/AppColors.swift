//
//  AppColors.swift
//  SpeakFlow-iOS
//
//  App-wide color tokens (Stitch design system)
//

import SwiftUI

enum AppColors {
    // MARK: - Brand

    static let primary = Color(hex: 0x0058BC)
    static let primaryContainer = Color(hex: 0x0070EB)
    static let onPrimary = Color(hex: 0xFFFFFF)

    static let secondary = Color(hex: 0x006878)
    static let secondaryContainer = Color(hex: 0x74E7FF)
    static let onSecondary = Color(hex: 0xFFFFFF)

    static let tertiary = Color(hex: 0x8A2BB9)
    static let tertiaryContainer = Color(hex: 0xA649D5)
    static let onTertiary = Color(hex: 0xFFFFFF)

    static let primaryFixed = Color(hex: 0xD8E2FF)
    static let onPrimaryFixed = Color(hex: 0x001A41)
    static let secondaryFixed = Color(hex: 0xA5EEFF)
    static let onSecondaryFixed = Color(hex: 0x001F25)
    static let tertiaryFixed = Color(hex: 0xF6D9FF)
    static let onTertiaryFixedVariant = Color(hex: 0x7201A2)

    // MARK: - Surfaces

    static let background = Color(hex: 0xFAF9FE)
    static let surface = Color(hex: 0xFAF9FE)
    static let surfaceBright = Color(hex: 0xFAF9FE)
    static let surfaceDim = Color(hex: 0xDAD9DF)
    static let surfaceContainer = Color(hex: 0xEEEDF3)
    static let surfaceContainerLow = Color(hex: 0xF4F3F8)
    static let surfaceContainerHigh = Color(hex: 0xE9E7ED)
    static let surfaceContainerHighest = Color(hex: 0xE3E2E7)
    static let surfaceVariant = Color(hex: 0xE3E2E7)

    // MARK: - Content

    static let onBackground = Color(hex: 0x1A1B1F)
    static let onSurface = Color(hex: 0x1A1B1F)
    static let onSurfaceVariant = Color(hex: 0x414755)

    // MARK: - Borders & accents

    static let outline = Color(hex: 0x717786)
    static let outlineVariant = Color(hex: 0xC1C6D7)
    static let surfaceTint = Color(hex: 0x005BC1)

    // MARK: - Semantic

    static let error = Color(hex: 0xBA1A1A)
    static let errorContainer = Color(hex: 0xFFDAD6)
    static let onError = Color(hex: 0xFFFFFF)

    // MARK: - Background accents (gradients / blurs)

    static let gradientSky = Color(hex: 0xE0F2FE)
    static let gradientMint = Color(hex: 0xF0FDFA)

    // MARK: - Gradients

    static let primaryButton = LinearGradient(
        colors: [primary, secondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let primaryButtonHorizontal = LinearGradient(
        colors: [primary, primaryContainer],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let pageBackground = LinearGradient(
        colors: [gradientSky, gradientMint, background],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let premiumGradient = LinearGradient(
        colors: [primary, tertiary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let premiumPageBackground = RadialGradient(
        colors: [Color(hex: 0xF0F7FF), Color.white, Color(hex: 0xF9F5FF)],
        center: .topLeading,
        startRadius: 0,
        endRadius: 500
    )

    /// Technique Library screen background (#F2F4F7)
    static let libraryBackground = Color(hex: 0xF2F4F7)

    static let authSurface = Color(hex: 0xE5E5FA)
    static let authButton = Color(hex: 0x6F6FE6)
    static let authFieldBorder = Color(hex: 0xC7C7CC)
    static let assessmentBackground = Color(hex: 0xE5E5FC)
    static let assessmentButton = Color(hex: 0xF8F9FD)
    static let homeLavender = Color(hex: 0xE5E5FC)
    static let homePeach = Color(hex: 0xF9DDC1)
    static let exerciseCard = Color(hex: 0xF8F9FD)
    static let homeBackground = LinearGradient(
        colors: [Color(hex: 0xF9DDC1), Color(hex: 0xF2F2F7), Color.white],
        startPoint: .top,
        endPoint: .bottom
    )
    static let quickTestPlay = Color(hex: 0x9192F2)
    static let quickTestPredict = Color(hex: 0xFFAE1F)
    static let authWave = LinearGradient(
        colors: [Color(hex: 0x8C66FA), Color(hex: 0xB39DFF)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Hex initializer

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}
