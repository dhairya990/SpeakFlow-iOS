//
//  ExercisePlayerModel.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import AVFoundation
internal import Combine
import Foundation

@MainActor
final class ExercisePlayerModel: ObservableObject {
    @Published private(set) var currentIndex = 0
    @Published private(set) var isPlaying = false
    @Published private(set) var isClipUnavailable = false

    let player = AVPlayer()
    let clipCount: Int

    private let clipURLs: [URL?]
    private var endObserver: AnyCancellable?

    init(clipNames: [String], bundle: Bundle = .main) {
        clipURLs = clipNames.map { bundle.url(forResource: $0, withExtension: "mp4") }
        clipCount = clipNames.count
        loadCurrentClip()
    }

    func togglePlayback() {
        guard !isClipUnavailable else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try? AVAudioSession.sharedInstance().setActive(true)
            player.play()
            isPlaying = true
        }
    }

    func next() {
        guard clipCount > 0 else { return }
        currentIndex = (currentIndex + 1) % clipCount
        loadCurrentClip()
    }

    func stop() {
        player.pause()
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func loadCurrentClip() {
        player.pause()
        isPlaying = false
        endObserver = nil

        guard clipURLs.indices.contains(currentIndex), let url = clipURLs[currentIndex] else {
            player.replaceCurrentItem(with: nil)
            isClipUnavailable = true
            return
        }

        isClipUnavailable = false
        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)
        endObserver = NotificationCenter.default
            .publisher(for: .AVPlayerItemDidPlayToEndTime, object: item)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isPlaying = false
                self?.player.seek(to: .zero)
            }
    }
}
