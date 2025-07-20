
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData

public struct FlashcardTag: Codable {
    let name: String
}

public struct CardContent: Codable, Hashable, Sendable {
    let uuid: String
    var frontFace: Cardface
    var backFace: Cardface
    
    init(uuid: String, frontFace: Cardface, backFace: Cardface) {
        self.uuid = uuid
        self.frontFace = frontFace
        self.backFace = backFace
    }
}

@Model
public final class Flashcard: Identifiable {
    var uuid: String {
        content.uuid
    }
    
    var frontFace: Cardface {
        get {
            content.frontFace
        }
        set {
            content.frontFace = newValue
        }
    }
    
    var backFace: Cardface {
        get {
            content.backFace
        }
        set {
            content.backFace = newValue
        }
    }
    
    var content: CardContent = CardContent(uuid: .init(),
                                           frontFace: .init(token: ""),
                                           backFace: .init(token: ""))
    var isIgnored: Bool = false
        
    @Relationship
    var deck: LocalDeck?

    var reviews: [FSRSCardReview]?

    var tags: [FlashcardTag]?
    
    
    // MARK: - Init
    
    init(uuid: String? = nil,
         frontFace: Cardface,
         backFace: Cardface,
         deck: LocalDeck?,
         reviews: [FSRSCardReview],
         tags: [FlashcardTag]?) {
        self.content = CardContent(uuid: uuid ?? .init(), frontFace: frontFace, backFace: backFace)
        self.deck = deck
        self.isIgnored = false
        self.reviews = reviews
        self.tags = tags
    }
    
    @ObservationIgnored
    var fsrsInfo: FSRSCard {
        reviews?.last?.postReviewCard ?? .init()
    }
    
    var lastRating: FSRSRating? {
        reviews?.last?.reviewLog.rating
    }
    
    // MARK: Helpers

    
    func isMatchFor(_ searchText: String) -> Bool {
        let searchText = searchText.lowercased()
        
        if self.frontText.lowercased().contains(searchText) { return true }
        if self.backText.lowercased().contains(searchText) { return true }
        
        return false
    }

    
    var backAudioFileURL: URL? {
        guard let audioFilename = content.backFace.audioFilename, !audioFilename.isEmpty else {
            return nil
        }
        guard let deck else {
            return nil
        }
        return deck.mediaLibURL.appendingPathComponent(audioFilename)
    }
    
    var frontAudioFileURL: URL? {
        guard let audioFilename = content.frontFace.audioFilename, !audioFilename.isEmpty else {
            return nil
        }
        guard let deck else {
            return nil
        }
        return deck.mediaLibURL.appendingPathComponent(audioFilename)
    }

    var frontText: String {
        content.frontFace.token ?? ""
    }
    
    var backText: String {
        content.backFace.token ?? ""
    }
    
    func copyContentsOf(_ otherCard: Flashcard) {
        self.content = otherCard.content
    }
    
}
