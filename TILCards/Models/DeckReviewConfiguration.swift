
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData

@Model
public final class DeckReviewConfiguration {
    var rawCardOrientation: String
    var rawRevisionAlgorithm: String
    var rawPlayMode: Int 
    var numberOfCards: Int
    var speak: Bool = false
    
    init(cardOrientation: CardOrientation = .frontToBack,
         revisionAlgorithm: ReviewAlogorithm = .fsrs,
         numberOfCards: Int = 10,
         playMode: PlayMode = .manual,
         speak: Bool = false) {
        self.rawCardOrientation = cardOrientation.rawValue
        self.rawRevisionAlgorithm = revisionAlgorithm.rawValue
        self.numberOfCards = numberOfCards
        self.rawPlayMode = playMode.rawValue
        self.speak = speak
    }
    
    static let defaults = DeckReviewConfiguration()
    
    var cardOrientation: CardOrientation {
        get { CardOrientation(rawValue: rawCardOrientation) ?? .default }
        set { rawCardOrientation = newValue.rawValue }
    }
    
    var revisionAlgorithm: ReviewAlogorithm {
        get { ReviewAlogorithm(rawValue: rawRevisionAlgorithm) ?? .default }
        set { rawRevisionAlgorithm = newValue.rawValue }
    }
    
    var playMode: PlayMode {
        get { PlayMode(rawValue: rawPlayMode) }
        set { rawPlayMode = newValue.rawValue }
    }
}


enum ReviewAlogorithm: String, Hashable, CaseIterable {
    case fsrs
    case shuffled
    case manual
    
    var label: String {
        switch self {
        case .fsrs: "FSRS"
        case .shuffled: "Shuffled"
        case .manual: "Manual"
        }
    }
    
    static let `default`: ReviewAlogorithm = .fsrs
    
    func sort(_ cards: [Flashcard]) -> [Flashcard] {
        Logger.debug()
        switch self {
        case .shuffled:
            return cards.shuffled()
        case .fsrs:
            return cards.sorted(by: { (lhs, rhs) in
                print("fj says: lhs scheduledDays: \(lhs.fsrsInfo.due), rhs: \(rhs.fsrsInfo.due)")
                return lhs.fsrsInfo.due < rhs.fsrsInfo.due
            })
        case .manual:
            return cards
        }
    }
}
