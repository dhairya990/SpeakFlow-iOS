//
//  QuickTestComponents.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import SwiftUI

struct QuickTestCapsuleButton: View {
    let title: LocalizedStringKey
    let color: Color
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.title3)
                .foregroundStyle(.white)
                .padding(.horizontal, 22)
                .frame(minWidth: 80, minHeight: 44)
                .background(color.opacity(isEnabled ? 1 : 0.5), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct QuickTestRecordButton: View {
    let isRecording: Bool
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let side: CGFloat = 84

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .strokeBorder(Color.red, lineWidth: side * 0.05)

                RoundedRectangle(cornerRadius: isRecording ? 10 : side * 0.4, style: .continuous)
                    .fill(Color.red)
                    .frame(width: side * 0.8, height: side * 0.8)
                    .scaleEffect(isRecording ? 0.65 : 1)
            }
            .frame(width: side, height: side)
            .contentShape(Circle())
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: isRecording)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isRecording ? "Stop recording" : "Start recording")
    }
}
