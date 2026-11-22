//
//  ExercisePlayerView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct ExercisePlayerView: View {
    let selection: ExerciseSelection

    @StateObject private var model: ExercisePlayerModel

    init(selection: ExerciseSelection) {
        self.selection = selection
        _model = StateObject(wrappedValue: ExercisePlayerModel(clipNames: selection.module.clipNames(forDay: selection.day)))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Group {
                    if model.isClipUnavailable {
                        Label("This lesson video isn't available.", systemImage: "exclamationmark.triangle")
                            .font(.body)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ExerciseVideoLayer(player: model.player)
                            .accessibilityLabel("\(selection.module.title) lesson video")
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 420)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                if model.clipCount > 1 {
                    Text("Part \(model.currentIndex + 1) of \(model.clipCount)")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                VStack(spacing: 20) {
                    Button(model.isPlaying ? "Pause" : "Play") {
                        model.togglePlayback()
                    }
                    .font(.title3.weight(.semibold))
                    .disabled(model.isClipUnavailable)

                    Button("Next") {
                        model.next()
                    }
                    .font(.title3)
                    .disabled(model.clipCount < 2)
                }
                .foregroundStyle(Color.blue)
            }
            .padding(24)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .background(AppColors.homeLavender.ignoresSafeArea())
        .navigationTitle("Day \(selection.day) · \(selection.module.title)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .onDisappear { model.stop() }
    }
}
