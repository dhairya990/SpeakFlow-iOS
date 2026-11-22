//
//  HomeComponents.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct HomeHeader: View {
    let userName: String?
    let onProfile: () -> Void

    private var greeting: String {
        guard let userName, !userName.isEmpty else { return "Hii," }
        return "Hii, \(userName)"
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(.body)
                    .foregroundStyle(AppColors.onSurface)
                Text("Let's get started")
                    .font(.title2.weight(.medium))
                    .foregroundStyle(AppColors.onSurface)
            }
            .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            Button(action: onProfile) {
                Image("HomeProfileAvatar")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .background(AppColors.homeLavender)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile")
        }
        .padding(.top, 8)
    }
}

struct HomeDailyExerciseCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 8) {
                Text("Start your Daily Exercise")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(AppColors.onSurface)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image("HomeDailyExercise")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 170, maxHeight: 150)
                    .accessibilityHidden(true)
            }
            .padding(.leading, 20)
            .padding(.trailing, 8)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, minHeight: 170)
            .background {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(AppColors.homeLavender)
                    .shadow(color: .black.opacity(0.15), radius: 10, y: 10)
            }
            .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the Daily Exercise tab")
    }
}

struct HomeFeatureTile: View {
    let feature: HomeFeature
    let background: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(feature.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 70)
                    .accessibilityHidden(true)

                Text(feature.title)
                    .font(.body)
                    .foregroundStyle(AppColors.onSurface)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 130)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(background)
                    .shadow(color: .gray.opacity(0.15), radius: 5, y: 5)
            }
            .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
