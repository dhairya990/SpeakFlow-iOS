//
//  AssessmentImageCarousel.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct AssessmentImageCarousel: View {
    let imageNames: [String]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var currentIndex = 0

    var body: some View {
        VStack(spacing: 16) {
            TabView(selection: $currentIndex) {
                ForEach(Array(imageNames.enumerated()), id: \.offset) { index, name in
                    AssessmentIllustration(imageName: name)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 260)

            HStack(spacing: 8) {
                ForEach(imageNames.indices, id: \.self) { index in
                    Circle()
                        .fill(index == currentIndex ? AppColors.onSurface : AppColors.outline.opacity(0.4))
                        .frame(width: 8, height: 8)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Image \(currentIndex + 1) of \(imageNames.count)")
        }
        .task {
            guard imageNames.count > 1 else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                guard !Task.isCancelled else { return }
                if reduceMotion {
                    currentIndex = (currentIndex + 1) % imageNames.count
                } else {
                    withAnimation(.easeInOut) {
                        currentIndex = (currentIndex + 1) % imageNames.count
                    }
                }
            }
        }
    }
}
