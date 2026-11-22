//
//  ExerciseComponents.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import AVFoundation
import SwiftUI
import UIKit

struct ExerciseDaySelector: View {
    @Binding var selectedDay: Int
    let days: ClosedRange<Int>

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(days, id: \.self) { day in
                        Button {
                            selectedDay = day
                            withAnimation { proxy.scrollTo(day, anchor: .center) }
                        } label: {
                            Text("\(day)")
                                .font(.title2)
                                .foregroundStyle(day == selectedDay ? Color.white : Color(.darkGray))
                                .frame(minWidth: 60, minHeight: 60)
                                .background(
                                    day == selectedDay ? Color.blue : Color(.systemFill),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                )
                        }
                        .buttonStyle(.plain)
                        .id(day)
                        .accessibilityLabel("Day \(day)")
                        .accessibilityAddTraits(day == selectedDay ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
            }
        }
    }
}

struct ExerciseGreetingBanner: View {
    let greeting: DayGreeting

    var body: some View {
        Text(greeting.title)
            .font(.title3.weight(.semibold))
            .foregroundStyle(greeting == .evening ? Color.white : AppColors.onSurface)
            .shadow(color: greeting == .evening ? .black.opacity(0.5) : .clear, radius: 3)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 80)
            .background {
                Image(greeting.imageName)
                    .resizable()
                    .scaledToFill()
                    .accessibilityHidden(true)
            }
            .clipShape(RoundedRectangle(cornerRadius: 35, style: .continuous))
            .accessibilityAddTraits(.isHeader)
    }
}

struct ExerciseModuleRow: View {
    let module: ExerciseModule

    var body: some View {
        HStack(spacing: 16) {
            Text(module.duration)
                .font(.body)
                .foregroundStyle(AppColors.onSurface)
                .frame(minWidth: 64, alignment: .leading)

            HStack(spacing: 16) {
                Image(module.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 77)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .accessibilityHidden(true)

                Text(module.title)
                    .font(.body)
                    .foregroundStyle(AppColors.onSurface)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppColors.outline)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(AppColors.exerciseCard, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the \(module.title) lesson")
    }
}

struct ExerciseVideoLayer: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        uiView.playerLayer.player = player
    }

    final class PlayerContainerView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }
}
