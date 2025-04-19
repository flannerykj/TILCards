//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation


public struct ReviewConfigs {
    let reviewMode: ReviewMode
    let numberOfCards: Int
    let cardOrientation: CardOrientation
    
    enum ReviewMode {
        case shuffled
        case manual
    }
    
    enum CardOrientation: Int, CaseIterable {
        case frontToBack
        case backToFront
        case mixed
    }
}

extension ReviewConfigs.ReviewMode {
    func sortCards(from deck: Deck) -> [Card] {
        switch self {
        case .shuffled:
            return deck.cards?.shuffled() ?? []
        case .manual:
            return deck.cards ?? []
        }
    }
}

extension ReviewConfigs.CardOrientation {
    func buildReviewCard(from card: Card) -> ReviewCard {
        switch self {
        case .frontToBack:
            return .init(hint: card.front,
                         answer: card.back,
                         hintAudioFile: card.backAudioFileURL,
                         answerAudioFile: nil)
        case .backToFront:
            return .init(hint: card.back,
                         answer: card.front,
                         hintAudioFile: nil,
                         answerAudioFile: card.backAudioFileURL)
        case .mixed:
            let orientation = ReviewConfigs.CardOrientation(rawValue: Int.random(in: 0...ReviewConfigs.CardOrientation.allCases.count))!
            return orientation.buildReviewCard(from: card)
        }
    }
}

extension ReviewConfigs {
    func buildReviewQueue(from deck: Deck) -> [ReviewCard] {
        let cardsToReview = self.reviewMode.sortCards(from: deck).prefix(self.numberOfCards)
        let orientedCards = cardsToReview.map(self.cardOrientation.buildReviewCard(from:))
        return orientedCards
    }
}
