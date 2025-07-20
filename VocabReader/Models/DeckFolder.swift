
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData


@Model
public final class DeckFolder {
    
    var name: String
    var createdAt: Date = Date()
    
    @Relationship
    var decks: [LocalDeck]?
    
    init(name: String, decks: [LocalDeck]? = nil) {
        self.name = name
        self.decks = decks
        self.createdAt = .init()
    }
}
