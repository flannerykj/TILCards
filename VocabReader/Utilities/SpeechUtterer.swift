//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import AVFoundation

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
        Logger.shared.debug()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        guard utterance == currentUtterance else { return }
        continuation?.resume(throwing: SpeechUttererError.cancelled)
        continuation = nil
        Logger.shared.debug()

    }
    
    enum SpeechUttererError: Error {
        case cancelled
    }
    
    private var continuation: CheckedContinuation<(), Error>?
    private var currentUtterance: AVSpeechUtterance?
    private let synthesizer = AVSpeechSynthesizer()
}

