//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData

@Model
public final class Flashcard: Identifiable, @unchecked Sendable {
    @Relationship
    var parentDeck: LocalDeck?
    
    var frontFace: Cardface?
    var backFace: Cardface?
    
    var isIgnored: Bool = false
        
    var fsrsInfo: FSRSCard = FSRSCard()
    
    @Relationship
    var deck: LocalDeck?
    
    
    init(frontFace: Cardface, backFace: Cardface, deck: LocalDeck?, fsrsInfo: FSRSCard) {
        self.frontFace = frontFace
        self.backFace = backFace
        self.deck = deck
        self.isIgnored = false
        self.fsrsInfo = fsrsInfo
    }
    
    // MARK: Helpers
    
    func isMatchFor(_ searchText: String) -> Bool {
        let searchText = searchText.lowercased()
        
        if self.frontText.lowercased().contains(searchText) { return true }
        if self.backText.lowercased().contains(searchText) { return true }
        
        return false
    }

    
    var backAudioFileURL: URL? {
        guard let audioFilename = backFace?.audioFilename, !audioFilename.isEmpty else {
            return nil
        }
        guard let deck else {
            return nil
        }
        return deck.mediaLibURL.appendingPathComponent(audioFilename)
    }
    
    var frontAudioFileURL: URL? {
        guard let audioFilename = frontFace?.audioFilename, !audioFilename.isEmpty else {
            return nil
        }
        guard let deck else {
            return nil
        }
        return deck.mediaLibURL.appendingPathComponent(audioFilename)
    }

    var frontText: String {
        frontFace?.token ?? ""
    }
    
    var backText: String {
        backFace?.token ?? ""
    }
}
