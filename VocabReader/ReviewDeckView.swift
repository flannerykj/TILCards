//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import AVFoundation


@Observable class ReviewDeckViewModel: NSObject {
    let nsWaitTime: UInt64 = 1_000_000_000
    let session = AVAudioSession.sharedInstance()

    init(deck: Deck) {
        self.deck = deck
        self.cardQueue = deck.cards?.shuffled() ?? []
    }
    
    var hint: String?
    var answerText: String?
    
    enum ReviewState {
        case hint
        case reveal
        case finished
    }

    var currentState: ReviewState? = nil {
        didSet {
            switch currentState {
            case .hint:
                hint = activeCard?.hint
                answerText = nil
            case .reveal:
                answerText = activeCard?.answer
            case .finished:
                hint = nil
                answerText = nil
            case Optional.none:
                break
            }
        }
    }
    
    
    public func start() async {
        do {
            try session.setCategory(.playback)
            try session.setActive(true)
            try await nextCard()
        } catch {
            print(error)
        }
        print("Done!")
    }
    
    private var activeCard: Card?
    
    private func nextCard() async throws {
        guard !cardQueue.isEmpty else {
            self.currentState = .finished
            return
        }
        activeCard = cardQueue.removeFirst()
        currentState = .hint
        try await speak(activeCard?.hint ?? "", language: "en-US")
        try await Task.sleep(nanoseconds: nsWaitTime)
        try await reveal()
        try await nextCard()
    }
    
    enum ReviewError: Error {
        case noActiveCard
    }
    
    private var currentPlayer: AVPlayer?
    private var cardQueue: [Card]
    private let deck: Deck
    private let utterer: SpeechUtterer = .init()
    private let mediaPlayer: MediaPlayer = .init()
    
    private func reveal() async throws {
        guard let activeCard else {
            throw ReviewError.noActiveCard
        }
        currentState = .reveal
        if let media = activeCard.backAudioFileURL {
            try await mediaPlayer.play(media: media)
        } else if let answer = activeCard.answer {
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

}

class MediaPlayer: NSObject, AVSpeechSynthesizerDelegate {
    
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


struct ReviewDeckView: View {
    @State var model: ReviewDeckViewModel
    
    init(deck: Deck) {
        self._model = .init(initialValue: ReviewDeckViewModel(deck: deck))
    }
    
    var body: some View {
        VStack {
            GeometryReader { geo in
                VStack(alignment: .leading) {
                    Text(model.hint ?? "")
                        .frame(height: geo.size.height/2)
                    
                    Divider()
                    
                    Text(model.answerText ?? "")
                        .frame(height: geo.size.height/2)
                }
                .padding()
            }
            
//            HStack {
//                if model.currentState == .hint {
//                    Button(action: {
//                        model.
//                    }, label: <#T##() -> View#>)
//                }
//            }
        }
        .task() {
            await model.start()
        }
    }
}


extension Card {
    var hint: String? {
        back
    }
    
    var answer: String? {
        front
    }
}
