
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import AVFoundation

class MediaPlayer: NSObject, AVSpeechSynthesizerDelegate {
    func setup() throws {
        #if os(iOS)
        try session.setCategory(.playback)
        try session.setActive(true)
        #elseif os(macOS)
        fatalError("TODO")
        #endif
    }
    
    func pause() {
        player.pause()
    }
    
    func resume() {
        player.play()
    }
    
    func stop() throws {
        #if os(iOS)
        try session.setActive(false)
        #elseif os(macOS)
        fatalError("TODO")
        #endif
    }
    
    func play(media: URL) async throws {

        Logger.debug()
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
    
    #if os(iOS)
    private lazy var session = AVAudioSession.sharedInstance()
    #elseif os(macOS)
    private lazy var engine = AVAudioEngine()
    #endif
    
    enum MediaPlayerError: Error {
        case cancelled
    }
}
