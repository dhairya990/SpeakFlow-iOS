//
//  QuickTestRecorder.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import AVFoundation
internal import Combine
import Foundation
import Speech

@MainActor
final class QuickTestRecorder: NSObject, ObservableObject {
    static let listeningPrompt = "Say something, I'm listening!"

    @Published private(set) var statusText = ""
    @Published private(set) var transcript = QuickTestRecorder.listeningPrompt
    @Published private(set) var isRecording = false
    @Published private(set) var isPlaying = false
    @Published private(set) var hasRecording = false

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let recordingURL = FileManager.default.temporaryDirectory.appendingPathComponent("quick-test-recording.caf")
    private var audioEngine: AVAudioEngine?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioPlayer: AVAudioPlayer?

    func toggleRecording() async {
        if isRecording {
            stopRecording()
        } else {
            await startRecording()
        }
    }

    func play() {
        guard hasRecording, !isRecording else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            let player = try AVAudioPlayer(contentsOf: recordingURL)
            player.delegate = self
            player.play()
            audioPlayer = player
            isPlaying = true
            statusText = "Playing audio"
        } catch {
            isPlaying = false
            statusText = "Playback failed"
        }
    }

    func predict() {
        statusText = "Prediction isn't available yet."
    }

    func stopAll() {
        if isRecording {
            stopRecording()
        }
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func startRecording() async {
        audioPlayer?.stop()
        isPlaying = false

        guard await Self.requestMicrophonePermission() else {
            statusText = "Microphone access denied"
            return
        }
        guard await Self.requestSpeechPermission() else {
            statusText = "Speech recognition access denied"
            return
        }
        guard let speechRecognizer, speechRecognizer.isAvailable else {
            statusText = "Speech recognition isn't available right now"
            return
        }

        tearDownCapture()

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let engine = AVAudioEngine()
            let inputNode = engine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                statusText = "Failed to setup audio session"
                return
            }

            try? FileManager.default.removeItem(at: recordingURL)
            let file = try AVAudioFile(forWriting: recordingURL, settings: format.settings)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true

            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                request.append(buffer)
                try? file.write(from: buffer)
            }

            recognitionTask = speechRecognizer.recognitionTask(with: request) { result, error in
                let text = result?.bestTranscription.formattedString
                let didFail = error != nil
                Task { @MainActor in
                    self.handleRecognition(text: text, didFail: didFail)
                }
            }

            engine.prepare()
            try engine.start()

            audioEngine = engine
            recognitionRequest = request
            transcript = Self.listeningPrompt
            isRecording = true
            hasRecording = false
            statusText = "Recording in progress"
        } catch {
            tearDownCapture()
            statusText = "Failed to setup audio session"
        }
    }

    private func stopRecording() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        audioEngine = nil
        recognitionRequest = nil
        isRecording = false
        hasRecording = FileManager.default.fileExists(atPath: recordingURL.path)
        statusText = "Recording stopped"
    }

    private func tearDownCapture() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
    }

    private func handleRecognition(text: String?, didFail: Bool) {
        if let text, !text.isEmpty {
            transcript = text
        }
        if didFail {
            recognitionTask = nil
        }
    }

    private static func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            if #available(iOS 17.0, *) {
                AVAudioApplication.requestRecordPermission { continuation.resume(returning: $0) }
            } else {
                AVAudioSession.sharedInstance().requestRecordPermission { continuation.resume(returning: $0) }
            }
        }
    }

    private static func requestSpeechPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }
}

extension QuickTestRecorder: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            self.isPlaying = false
            self.statusText = "Playback finished"
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            self.isPlaying = false
            self.statusText = "Playback failed"
        }
    }
}
