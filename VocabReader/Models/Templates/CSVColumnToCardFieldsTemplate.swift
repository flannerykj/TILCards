
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData
import SwiftCSV

enum CSVToCardTemplate: String, CaseIterable, Identifiable {
    case TIL
    case languageReactor
    
    var id: String {
        self.rawValue
    }

    func buildCards(from content: String, for deck: LocalDeck) async  throws -> [Flashcard] {
        switch self {
        case .TIL:
            try KeyValueTemplate.buildCards(from: content, for: deck)
        case .languageReactor:
            try await LanguageReactorTemplate.buildCards(from: content, for: deck)
        }
    }
}
