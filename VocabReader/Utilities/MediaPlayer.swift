//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import AVFoundation

class MediaPlayer: NSObject, AVSpeechSynthesizerDelegate {
    
    func pause() {
        player.pause()
    }
    
    func resume() {
        player.play()
    }
    
    func play(media: URL) async throws {
        Logger.shared.debug()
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
        NotificationCenter.default.removeObserver(self,
                                                  name: .AVPlayerItemDidPlayToEndTime,
                                                  object: currentItem)
    }
    
    // MARK: Private
    
    private var continuation: CheckedContinuation<(), Error>?
    private let player: AVPlayer = .init()
    private var currentItem: AVPlayerItem?

    enum MediaPlayerError: Error {
        case cancelled
    }
}
