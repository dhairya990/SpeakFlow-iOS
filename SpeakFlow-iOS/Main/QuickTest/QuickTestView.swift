//
//  QuickTestView.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct QuickTestView: View {
    @StateObject private var recorder = QuickTestRecorder()

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 20) {
                        Text(recorder.statusText)
                            .font(.body)
                            .foregroundStyle(AppColors.onSurface)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity, minHeight: 43)
                            .accessibilityHidden(recorder.statusText.isEmpty)

                        Image("QuickTestChild")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 260, maxHeight: 220)
                            .accessibilityHidden(true)

                        Text(recorder.transcript)
                            .font(.subheadline)
                            .foregroundStyle(AppColors.onSurface)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: 280, minHeight: 100, alignment: .top)

                        Spacer(minLength: 16)

                        HStack {
                            QuickTestCapsuleButton(title: "Play", color: AppColors.quickTestPlay) {
                                recorder.play()
                            }
                            .disabled(!recorder.hasRecording || recorder.isRecording)

                            Spacer(minLength: 24)

                            QuickTestCapsuleButton(title: "Predict", color: AppColors.quickTestPredict) {
                                recorder.predict()
                            }
                            .disabled(recorder.isRecording)
                        }
                        .padding(.horizontal, 36)

                        QuickTestRecordButton(isRecording: recorder.isRecording) {
                            Task { await recorder.toggleRecording() }
                        }
                        .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
            }
            .background(Color.white.ignoresSafeArea())
            .navigationTitle("Quick Test")
            .navigationBarTitleDisplayMode(.large)
            .onDisappear { recorder.stopAll() }
        }
    }
}
