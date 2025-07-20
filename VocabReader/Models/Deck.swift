
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData


@Model
public final class LocalDeck {
    var uuid: UUID
    var name: String = "Unnamed"
    var createdAt: Date = Date.now
    var modifiedAt: Date = Date.now
    
    var syncInfo: DeckSyncInfo?
    
    @Relationship
    var _cards: [Flashcard]?
    
    @Relationship
    var folder: DeckFolder?

    var reviewConfigs: DeckReviewConfiguration?

    init(name: String,
         createdAt: Date = .init(),
         modifiedAt: Date = .init(),
         syncInfo: DeckSyncInfo? = nil,
         cards: [Flashcard] = [],
         reviewConfigs: DeckReviewConfiguration = .defaults) {
        self.name = name
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.syncInfo = syncInfo
        self._cards = cards
        self.reviewConfigs = reviewConfigs
        self.uuid = .init()
    }
}

extension LocalDeck {
    var isSyncedDeck: Bool {
        syncInfo != nil
    }
    
    var cards: [Flashcard] {
        get {
            _cards ?? []
        }
        
        set {
            _cards = newValue
        }
    }
    
    var mediaLibURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent(uuid.uuidString)
    }
}

