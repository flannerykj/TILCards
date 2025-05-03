//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation




extension CardOrientation {
    func buildReviewCard(from card: Flashcard) -> ReviewCard {
        switch self {
        case .frontToBack:
            return .init(hint: card.frontText,
                         answer: card.backText,
                         hintAudioFile: card.frontAudioFileURL,
                         answerAudioFile: card.backAudioFileURL,
                         source: card)
        case .backToFront:
            return .init(hint: card.backText,
                         answer: card.frontText,
                         hintAudioFile: card.backAudioFileURL,
                         answerAudioFile: card.frontAudioFileURL,
                         source: card)
        case .mixed:
            let options: [CardOrientation] = [.backToFront, .frontToBack]
            let randomIndex = Int.random(in: 0...options.count)
            return options[randomIndex].buildReviewCard(from: card)
        }
    }
}

extension DeckReviewConfiguration {
    func buildReviewQueue(from deck: LocalDeck) -> [ReviewCard] {
        let cardsToReview = (self.revisionAlgorithm)
            .sort(deck.cards)
            .prefix(self.numberOfCards)
        
        let orientedCards = cardsToReview.map((self.cardOrientation).buildReviewCard(from:))
        return orientedCards
    }
}
