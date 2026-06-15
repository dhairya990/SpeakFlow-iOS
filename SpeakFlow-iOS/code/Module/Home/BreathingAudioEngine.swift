//
//  BreathingAudioEngine.swift
//  SpeakFlow-iOS
//

import AVFoundation

enum BreathingAudioPhase {
    case inhale
    case hold
    case exhale
    case rest
}

@MainActor
final class BreathingAudioEngine {
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private var playbackFormat: AVAudioFormat?
    private var isConfigured = false

    func prepareSession() {
        guard !isConfigured else { return }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)

            engine.attach(playerNode)

            let mixerFormat = engine.mainMixerNode.outputFormat(forBus: 0)
            let sampleRate = mixerFormat.sampleRate > 0 ? mixerFormat.sampleRate : 44_100
            let channels = AVAudioChannelCount(max(mixerFormat.channelCount, 1))

            guard let format = AVAudioFormat(
                standardFormatWithSampleRate: sampleRate,
                channels: channels
            ) else { return }

            playbackFormat = format
            engine.connect(playerNode, to: engine.mainMixerNode, format: format)
            try engine.start()
            isConfigured = true
        } catch {
            playbackFormat = nil
            isConfigured = false
        }
    }

    func play(phase: BreathingAudioPhase, duration: TimeInterval, enabled: Bool) {
        guard enabled else {
            stop()
            return
        }

        prepareSession()

        switch phase {
        case .inhale:
            playTone(fromFrequency: 220, toFrequency: 340, duration: duration)
        case .exhale:
            playTone(fromFrequency: 340, toFrequency: 180, duration: duration)
        case .hold, .rest:
            stop()
        }
    }

    func stop() {
        playerNode.stop()
    }

    func tearDown() {
        stop()
        engine.stop()
        playbackFormat = nil
        isConfigured = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func playTone(fromFrequency: Double, toFrequency: Double, duration: TimeInterval) {
        guard isConfigured, let format = playbackFormat else { return }

        playerNode.stop()

        let sampleRate = format.sampleRate
        let channelCount = Int(format.channelCount)
        let frameCount = AVAudioFrameCount(sampleRate * duration)

        guard
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
            let channelData = buffer.floatChannelData
        else { return }

        buffer.frameLength = frameCount

        var phaseAccumulator = 0.0
        let totalFrames = Int(frameCount)

        for frame in 0..<totalFrames {
            let progress = Double(frame) / Double(max(totalFrames - 1, 1))
            let frequency = fromFrequency + (toFrequency - fromFrequency) * progress
            phaseAccumulator += (2.0 * .pi * frequency) / sampleRate

            let attackRelease = sin(progress * .pi)
            let sample = Float(sin(phaseAccumulator) * 0.11 * attackRelease)

            for channel in 0..<channelCount {
                channelData[channel][frame] = sample
            }
        }

        playerNode.scheduleBuffer(buffer, at: nil, options: .interrupts)
        playerNode.play()
    }
}
