//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import AVFoundation

public struct ReviewCard {
    let hint: String?
    let answer: String?
    let hintAudioFile: URL?
    let answerAudioFile: URL?
}

@Observable
class ReviewDeckViewModel: NSObject {
    public let responseWaitTime: Int = 1
    public let session = AVAudioSession.sharedInstance()

    public init(deck: Deck, reviewConfigs: ReviewConfigs) {
        self.deck = deck
        self.cardQueue = reviewConfigs.buildReviewQueue(from: deck)
    }
    
    var hint: String?
    var answerText: String?
    
    public var currentState: ReviewState = .initial
    
    public func start() async {
        do {
            try session.setCategory(.playback)
            try session.setActive(true)
            for card in cardQueue {
                try await practiceCard(card)
            }
            onCompleteReview()
        } catch {
            print(error)
        }
    }
    
    public var isPaused: Bool = false
    
    public func pause() {
        isPaused = true
        utterer.pause()
        mediaPlayer.pause()
        timer.pause()
    }
    
    public func resume() {
        isPaused = false
        utterer.resume()
        mediaPlayer.resume()
        timer.resume()
    }
    
    public enum ReviewState {
        case initial
        case inProgress(at: CardState)
        case finished
        
        enum CardState {
            case hint
            case wait
            case reveal
        }
    }
    
    // MARK: - Private
//    private var activeCard: ReviewCard?

    enum ReviewError: Error {
        case noActiveCard
    }
    
    private var currentPlayer: AVPlayer?
    private var cardQueue: [ReviewCard]
    private let deck: Deck
    
    // Managers of pauseable, async work
    private let utterer: SpeechUtterer = .init()
    private let mediaPlayer: MediaPlayer = .init()
    private let timer: Timer = .init()
    
    private func practiceCard(_ card: ReviewCard) async throws {
        try await hintCard(card)
        try await awaitAnswer()
        try await reveal(card)
    }
    
    private func hintCard(_ card: ReviewCard) async throws {
        currentState = .inProgress(at: .hint)
        hint = card.hint
        answerText = nil
        
        if let media = card.hintAudioFile {
            try await mediaPlayer.play(media: media)
        } else if let answer = card.hint {
            try await speak(answer, language: "en-US") // TODO -= make configureable
        } else {
            fatalError()
        }
    }
    
    private func awaitAnswer() async throws {
        currentState = .inProgress(at: .wait)
        try await timer.startTimer(seconds: responseWaitTime)
    }
    
    private func reveal(_ card: ReviewCard) async throws {
        currentState = .inProgress(at: .reveal)
        answerText = card.answer
        
        if let media = card.answerAudioFile {
            try await mediaPlayer.play(media: media)
        } else if let answer = card.answer {
            try await speak(answer, language: "fr") // TODO -= make configureable
        } else {
            fatalError()
        }
    }
    
    private func speak(_ text: String, language: String) async throws {
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.6
        utterance.voice = .init(language: language)
        try await utterer.speak(utterance: utterance)
    }
    
    private func onCompleteReview() {
        currentState = .finished
        print("Done!")
    }
}


class Timer: NSObject {
    var remainingSeconds: Int = 0
    
    private var continuation: CheckedContinuation<(), Error>?
    private var activeTask: Task<(), Error>?
    
    func startTimer(seconds: Int) async throws {

        try await withCheckedThrowingContinuation { c in
            continuation = c
            remainingSeconds = seconds
            resume()
        }
    }
    
    func pause() {
        activeTask?.cancel()
    }
    
    func resume() {
        activeTask = Task {
            while remainingSeconds > 0 {
                try await Task.sleep(for: .seconds(remainingSeconds))
                remainingSeconds -= 1
            }
            continuation?.resume(returning: ())
        }
    }
}

class MediaPlayer: NSObject, AVSpeechSynthesizerDelegate {
    
    func pause() {
        player.pause()
    }
    func resume() {
        player.play()
    }
    
    func play(media: URL) async throws {
        if let continuation {
            continuation.resume(throwing: MediaPlayerError.cancelled)
            self.continuation = nil
        }
        let item = AVPlayerItem(url: media)
        NotificationCenter.default
            .addObserver(self,
                         selector: #selector(playerDidFinishPlaying),
                         name: .AVPlayerItemDidPlayToEndTime,
                         object: item)

        try await withCheckedThrowingContinuation { c in
            continuation = c
            player.replaceCurrentItem(with: item)
            player.volume = 1.5
            player.play()
        }
    }
    
    @objc func playerDidFinishPlaying() {
        continuation?.resume(returning: ())
        continuation = nil
    }
    
    private var continuation: CheckedContinuation<(), Error>?
    private let player: AVPlayer = .init()
    private var currentItem: AVPlayerItem?

    enum MediaPlayerError: Error {
        case cancelled
    }
}

class SpeechUtterer: NSObject, AVSpeechSynthesizerDelegate {
    override init() {
        super.init()
        synthesizer.delegate = self
    }
    
    func pause() {
        synthesizer.pauseSpeaking(at: .immediate)
    }
    func resume() {
        synthesizer.continueSpeaking()
    }
    
    func speak(utterance: AVSpeechUtterance) async throws {
        currentUtterance = utterance
        
        if let continuation {
            continuation.resume(throwing: SpeechUttererError.cancelled)
            self.continuation = nil
        }
        
        try await withCheckedThrowingContinuation { c in
            continuation = c
        
            synthesizer.speak(utterance)
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        guard utterance == currentUtterance else { return }
        continuation?.resume(returning: ())
        continuation = nil
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        guard utterance == currentUtterance else { return }
        continuation?.resume(throwing: SpeechUttererError.cancelled)
        continuation = nil
    }
    
    enum SpeechUttererError: Error {
        case cancelled
    }
    
    private var continuation: CheckedContinuation<(), Error>?
    private var currentUtterance: AVSpeechUtterance?
    private let synthesizer = AVSpeechSynthesizer()
}
