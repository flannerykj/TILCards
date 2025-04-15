//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData

@Model
final class Card {
    var timestamp: Date = Date()
    var front: String? = ""
    var back: String? = ""
    var back_audio_filename: String? = ""
    
    @Relationship var deck: Deck?
    
    init(front: String, back: String, back_audio_filename: String?) {
        self.timestamp = .init()
        self.front = front
        self.back = back
        self.back_audio_filename = back_audio_filename
    }
    
    var backAudioFileURL: URL? {
        guard let back_audio_filename, !back_audio_filename.isEmpty else {
            
            return nil
        }
        guard let deck else {
            return nil
        }
        return deck.mediaLibURL.appendingPathComponent(back_audio_filename)
    }
}


@Model
final class Deck {
    var name: String
    var timestamp: Date
    
    @Relationship
    var cards: [Card]?
    
    init(name: String, cards: [Card] = []) {
        self.timestamp = .init()
        self.name = name
        self.cards = cards
    }
    
    var mediaLibURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent(name)
    }
}
