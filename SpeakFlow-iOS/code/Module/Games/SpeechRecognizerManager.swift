//
//  SpeechRecognizerManager.swift
//  SpeakFlow-iOS
//
//  Manager for real-time speech recognition
//

import Foundation
import Speech
import AVFoundation
internal import Combine

@MainActor
class SpeechRecognizerManager: ObservableObject {
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioEngine = AVAudioEngine()
    
    @Published var recognizedText: String = ""
    @Published var isListening: Bool = false
    @Published var hasPermission: Bool = false
    
    private var lastProcessedText: String = ""
    
    init() {
        checkPermission()
    }
    
    func checkPermission() {
        let status = SFSpeechRecognizer.authorizationStatus()
        let audioStatus = AVCaptureDevice.authorizationStatus(for: .audio)
        
        if status == .authorized && audioStatus == .authorized {
            self.hasPermission = true
        } else {
            self.hasPermission = false
        }
    }
    
    func requestPermission() async -> Bool {
        let speechAuthorized = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        
        let audioAuthorized = await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { status in
                continuation.resume(returning: status)
            }
        }
        
        let success = speechAuthorized && audioAuthorized
        self.hasPermission = success
        return success
    }
    
    func startListening(onWordSpoken: @escaping (String) -> Void) {
        guard hasPermission else { return }
        
        // Stop any active session first
        stopListening()
        
        // Re-create the audio engine to bypass invalid reuse after initialization failure
        audioEngine = AVAudioEngine()
        
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
            guard let recognitionRequest = recognitionRequest else { return }
            
            let inputNode = audioEngine.inputNode
            recognitionRequest.shouldReportPartialResults = true
            
            lastProcessedText = ""
            recognizedText = ""
            
            recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
                guard let self = self else { return }
                
                if let result = result {
                    let formattedString = result.bestTranscription.formattedString
                    self.recognizedText = formattedString
                    self.processNewWords(formattedString, onWordSpoken: onWordSpoken)
                }
                
                if error != nil || result?.isFinal == true {
                    self.handleSessionEnded()
                }
            }
            
            let recordingFormat = inputNode.outputFormat(forBus: 0)
            
            // Safety guard: Make sure we have a valid format (non-zero sample rate and channels) to prevent crash
            guard recordingFormat.sampleRate > 0, recordingFormat.channelCount > 0 else {
                print("SpeechRecognizerManager: Microphone input format is invalid (sampleRate: \(recordingFormat.sampleRate), channels: \(recordingFormat.channelCount))")
                stopListening()
                return
            }
            
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
                recognitionRequest.append(buffer)
            }
            
            audioEngine.prepare()
            try audioEngine.start()
            isListening = true
            
        } catch {
            print("Audio Engine failed to start: \(error)")
            stopListening()
        }
    }
    
    func stopListening() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.reset()
        
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        
        recognitionRequest = nil
        recognitionTask = nil
        isListening = false
    }
    
    private func handleSessionEnded() {
        isListening = false
    }
    
    private func processNewWords(_ text: String, onWordSpoken: @escaping (String) -> Void) {
        let cleanedCurrent = text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedLast = lastProcessedText.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard cleanedCurrent != cleanedLast else { return }
        
        let currentWords = cleanedCurrent.components(separatedBy: .whitespacesAndNewlines)
        let lastWords = cleanedLast.components(separatedBy: .whitespacesAndNewlines)
        
        // Find newly added words
        if currentWords.count >= lastWords.count {
            let newWordsCount = currentWords.count - lastWords.count
            if newWordsCount > 0 {
                let suffixWords = currentWords.suffix(newWordsCount)
                for word in suffixWords {
                    let cleanedWord = word.components(separatedBy: CharacterSet.alphanumerics.inverted).joined()
                    if !cleanedWord.isEmpty {
                        onWordSpoken(cleanedWord)
                    }
                }
            } else if let lastWord = currentWords.last {
                // In case the last word was modified (partially recognized)
                let cleanedWord = lastWord.components(separatedBy: CharacterSet.alphanumerics.inverted).joined()
                if !cleanedWord.isEmpty {
                    onWordSpoken(cleanedWord)
                }
            }
        }
        
        lastProcessedText = text
    }
}
