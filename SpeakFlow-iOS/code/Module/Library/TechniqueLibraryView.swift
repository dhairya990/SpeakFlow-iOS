//
//  TechniqueLibraryView.swift
//  SpeakFlow-iOS
//
//  Stitch screen: Technique Library
//

import SwiftUI

// MARK: - Models

enum TechniqueFilter: String, CaseIterable {
    case all = "All"
    case beginner = "Beginner"
    case advanced = "Advanced"
    case breathing = "Breathing"
}

enum TechniqueLevel: String {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    case foundation = "Foundation"

    var badgeBackground: Color {
        switch self {
        case .beginner: AppColors.secondaryFixed
        case .intermediate: AppColors.tertiaryFixed
        case .advanced: AppColors.tertiaryFixed
        case .foundation: AppColors.primaryFixed
        }
    }

    var badgeForeground: Color {
        switch self {
        case .beginner: AppColors.onSecondaryFixed
        case .intermediate: AppColors.onTertiaryFixedVariant
        case .advanced: AppColors.onTertiaryFixedVariant
        case .foundation: AppColors.onPrimaryFixed
        }
    }
}

struct SpeechTechnique: Identifiable {
    let id = UUID()
    let title: String
    let quote: String
    let benefit: String
    let icon: String
    let iconColor: Color
    let iconBackground: Color
    let level: TechniqueLevel
    let filterTags: Set<TechniqueFilter>
    let isHighlighted: Bool

    static let catalog: [SpeechTechnique] = [
        SpeechTechnique(
            title: "Easy Onset",
            quote: "Start your sentences with a gentle breath to reduce vocal cord tension.",
            benefit: "Reduces initial block pressure",
            icon: "wind",
            iconColor: AppColors.secondary,
            iconBackground: AppColors.secondaryContainer.opacity(0.30),
            level: .beginner,
            filterTags: [.all, .beginner],
            isHighlighted: false
        ),
        SpeechTechnique(
            title: "Stretched Syllables",
            quote: "Lightly lengthen the first vowel of words to maintain speech flow.",
            benefit: "Promotes rhythmic continuity",
            icon: "waveform",
            iconColor: AppColors.tertiary,
            iconBackground: AppColors.tertiaryContainer.opacity(0.20),
            level: .intermediate,
            filterTags: [.all, .advanced],
            isHighlighted: false
        ),
        SpeechTechnique(
            title: "Slow Speech",
            quote: "Consciously reducing your rate of speech to allow processing time.",
            benefit: "Lowers overall speech anxiety",
            icon: "gauge.with.dots.needle.33percent",
            iconColor: AppColors.secondary,
            iconBackground: AppColors.secondaryContainer.opacity(0.30),
            level: .beginner,
            filterTags: [.all, .beginner],
            isHighlighted: false
        ),
        SpeechTechnique(
            title: "Breathing Control",
            quote: "Diaphragmatic breathing to provide a steady column of air for voice.",
            benefit: "Stabilizes the vocal system",
            icon: "lungs.fill",
            iconColor: AppColors.primary,
            iconBackground: AppColors.primaryContainer.opacity(0.20),
            level: .foundation,
            filterTags: [.all, .breathing],
            isHighlighted: true
        ),
        SpeechTechnique(
            title: "Pausing",
            quote: "Strategically placing silences between thoughts to reset breath.",
            benefit: "Prevents 'rushing' during speech",
            icon: "pause.circle.fill",
            iconColor: AppColors.onTertiaryFixedVariant,
            iconBackground: AppColors.onTertiaryFixedVariant.opacity(0.10),
            level: .advanced,
            filterTags: [.all, .advanced],
            isHighlighted: false
        ),
    ]
}

// MARK: - Main view

struct TechniqueLibraryView: View {
    @State private var searchText = ""
    @State private var selectedFilter: TechniqueFilter = .all

    private var filteredTechniques: [SpeechTechnique] {
        SpeechTechnique.catalog.filter { technique in
            let matchesFilter = selectedFilter == .all || technique.filterTags.contains(selectedFilter)
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !query.isEmpty else { return matchesFilter }
            let matchesSearch =
                technique.title.lowercased().contains(query)
                || technique.quote.lowercased().contains(query)
                || technique.benefit.lowercased().contains(query)
            return matchesFilter && matchesSearch
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                heroSection
                    .padding(.bottom, 32)

                searchAndFiltersSection
                    .padding(.bottom, 32)

                techniquesSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 120)
        }
        .background {
            AppColors.libraryBackground
                .ignoresSafeArea()
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Technique Library")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(AppColors.onSurface)

            Text("Master these scientifically-backed speech techniques at your own pace.")
                .font(.system(size: 15))
                .foregroundStyle(AppColors.onSurfaceVariant)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Search & filters

    private var searchAndFiltersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18))
                    .foregroundStyle(AppColors.outline)

                TextField("Search techniques...", text: $searchText)
                    .font(.system(size: 15))
                    .foregroundStyle(AppColors.onSurface)
            }
            .padding(.horizontal, 20)
            .frame(height: 48)
            .background {
                Capsule()
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.04), radius: 4, x: 2, y: 2)
                    .overlay(
                        Capsule()
                            .stroke(Color.black.opacity(0.03), lineWidth: 0.5)
                    )
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(TechniqueFilter.allCases, id: \.self) { filter in
                        FilterChip(
                            title: filter.rawValue,
                            isSelected: selectedFilter == filter
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedFilter = filter
                            }
                        }
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    // MARK: - Techniques list

    private var techniquesSection: some View {
        VStack(spacing: 16) {
            ForEach(filteredTechniques) { technique in
                TechniqueCard(technique: technique)
            }
        }
    }
}

// MARK: - Filter chip

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isSelected ? AppColors.onPrimary : AppColors.onSurfaceVariant)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background {
                    Capsule()
                        .fill(isSelected ? AppColors.primary : AppColors.surfaceContainerHigh)
                }
        }
        .buttonStyle(LibraryPressStyle())
    }
}

// MARK: - Technique card

private struct TechniqueCard: View {
    let technique: SpeechTechnique

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                Image(systemName: technique.icon)
                    .font(.system(size: 28))
                    .foregroundStyle(technique.iconColor)
                    .frame(width: 48, height: 48)
                    .background(technique.iconBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                Spacer()

                Text(technique.level.rawValue)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(technique.level.badgeForeground)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(technique.level.badgeBackground, in: Capsule())
            }

            VStack(alignment: .leading, spacing: 12) {
                Text(technique.title)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(AppColors.onSurface)

                Text("\"\(technique.quote)\"")
                    .font(.system(size: 15))
                    .italic()
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(AppColors.primary)
                    Text(technique.benefit)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AppColors.primary)
                }
            }

            Button {
                // Learn & Practice action
            } label: {
                HStack(spacing: 8) {
                    Text("Learn & Practice")
                        .font(.system(size: 13, weight: .medium))
                    Image(systemName: "arrow.forward")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundStyle(AppColors.onPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: AppColors.primary.opacity(0.20), radius: 6, y: 3)
            }
            .buttonStyle(LibraryPressStyle())
        }
        .padding(24)
        .background {
            NeumorphicCardBackground()
        }
        .modifier(PulseAccentModifier(isActive: technique.isHighlighted))
    }
}

// MARK: - Neumorphic card

private struct NeumorphicCardBackground: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(Color.white)
            .shadow(color: .black.opacity(0.04), radius: 8, x: 8, y: 8)
            .shadow(color: .white, radius: 8, x: -8, y: -8)
    }
}

// MARK: - Pulse accent (Breathing Control)

private struct PulseAccentModifier: ViewModifier {
    let isActive: Bool
    @State private var pulseOpacity: Double = 0.1

    func body(content: Content) -> some View {
        content
            .overlay {
                if isActive {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(AppColors.primary.opacity(pulseOpacity), lineWidth: 2)
                }
            }
            .onAppear {
                guard isActive else { return }
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    pulseOpacity = 0.35
                }
            }
    }
}

// MARK: - Press style

private struct LibraryPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

#Preview {
    if #available(iOS 16.0, *) {
        NavigationStack {
            TechniqueLibraryView()
        }
    }
}
