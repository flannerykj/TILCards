
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI
import AVFoundation
import SwiftData

public struct ReviewCard: Equatable, Hashable {
    let hint: String?
    let answer: String?
    let hintAudioFile: URL?
    let answerAudioFile: URL?
    let uuid: String
}

public enum ReviewState {
    case initial
    case inProgress(at: CardState)
    case finished
    
    public enum CardState {
        case hint
        case awaitFlip
        case reveal
        case awaitScore
    }
}

@Observable
class ReviewDeckViewModel: NSObject {
    private let modelContext: ModelContext
    public let reviewConfigs: DeckReviewConfiguration
    
    public var hint: String?
    
    public var answerText: String?
    
    public var currentState: ReviewState = .initial
    
    public func start() async throws {
        try session.setCategory(.playback)
        try session.setActive(true)
        
        for card in cardQueue {
            try await practiceCard(card)
        }
        
        currentState = .finished
        try cleanup()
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
    
    
    public func flip() {
        flipContinuation?.resume()
        flipContinuation = nil
    }

    public func score(_ score: FSRSRating) throws {
        guard let scoreContinuation else {
            fatalError()
        }
        scoreContinuation.resume(returning: score)
    }
    
    public func finish() {
        pause()
    }
    
    public init(cardQueue: [ReviewCard],
                reviewConfigs: DeckReviewConfiguration,
                modelContext: ModelContext) {
        Logger.debug()
        self.modelContext = modelContext
        self.cardQueue = cardQueue
        self.reviewConfigs = reviewConfigs
    }
    
    
    // MARK: - Private

    enum ReviewError: Error {
        case noActiveCard
    }
    
    private var currentPlayer: AVPlayer?
    private var cardQueue: [ReviewCard]
    
    // Managers of pauseable, async work
    private let utterer: SpeechUtterer = .init()
    private let mediaPlayer: MediaPlayer = .init()
    private let timer: Timer = .init()
    private var flipContinuation: CheckedContinuation<Void, Never>?
    private var scoreContinuation: CheckedContinuation<FSRSRating, Never>?
    
    private var currentReviewCard: ReviewCard?
    private let responseWaitTime: Int = 1
    private let session = AVAudioSession.sharedInstance()
    
    private func practiceCard(_ card: ReviewCard) async throws {
        currentState = .inProgress(at: .hint)
        try await hintCard(card)
        
        currentState = .inProgress(at: .awaitFlip)
        if reviewConfigs.playMode.contains(PlayMode.manualFlip) {
            try await awaitFlip()
        } else {
            try await timer.startTimer(seconds: responseWaitTime)
        }
        
        currentState = .inProgress(at: .reveal)
        try await reveal(card)
        
        currentState = .inProgress(at: .awaitScore)
        if reviewConfigs.playMode.contains(PlayMode.manualScore) {
            let score = try await awaitScore()
            try saveScore(score, for: card.uuid)
        }
    }
    
    private func hintCard(_ card: ReviewCard) async throws {
        hint = card.hint
        answerText = nil
        
        if reviewConfigs.speak {
            if let media = card.hintAudioFile {
                try await mediaPlayer.play(media: media)
            } else if let answer = card.hint {
                try await speak(answer, language: "en-US") // TODO -= make configureable
            } else {
                fatalError()
            }
        }
    }
    

    private func reveal(_ card: ReviewCard) async throws {
        answerText = card.answer
        
        if reviewConfigs.speak {
            if let media = card.answerAudioFile {
                try await mediaPlayer.play(media: media)
            } else if let answer = card.answer {
                try await speak(answer, language: "fr") // TODO -= make configureable
            } else {
                fatalError()
            }
        }
    }
    
    private func speak(_ text: String, language: String) async throws {
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.6
        utterance.voice = .init(language: language)
        try await utterer.speak(utterance: utterance)
    }
    
    
    private func awaitFlip() async throws {
        flipContinuation = nil
        await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
            flipContinuation = c
        }
    }

    private func awaitScore() async throws -> FSRSRating {
        scoreContinuation = nil
        let score = await withCheckedContinuation { (c: CheckedContinuation<FSRSRating, Never>) in
            scoreContinuation = c
        }
        return score
    }
    
    private func saveScore(_ score: FSRSRating, for cardUUID: String) throws {
        
        let descriptor = FetchDescriptor<Flashcard>(
            predicate: #Predicate { $0.content.uuid == cardUUID }
        )
        
        guard let card = try modelContext.fetch(descriptor).first else {
            fatalError()
        }
        let cardReview = FSRSScheduler.shortTerm.implementation
            .schedule(card: card.fsrsInfo,
                      algorithm: FSRSAlgorithm.v5,
                      reviewRating: score,
                      reviewTime: Date())
        let newCardReviews = (card.reviews ?? []) + [cardReview]
        card.reviews = newCardReviews
        try modelContext.save()
    }
    
    func cleanup() throws {
        try session.setActive(false)
    }
}
