
//
//  Created by Flannery Jefferson on 2/2/25.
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
                         uuid: card.content.uuid)
        case .backToFront:
            return .init(hint: card.backText,
                         answer: card.frontText,
                         hintAudioFile: card.backAudioFileURL,
                         answerAudioFile: card.frontAudioFileURL,
                         uuid: card.content.uuid)
        case .mixed:
            let options: [CardOrientation] = [.backToFront, .frontToBack]
            let randomIndex = Int.random(in: 0..<options.count)
            return options[randomIndex].buildReviewCard(from: card)
        }
    }
}

extension DeckReviewConfiguration {
   
    func buildReviewQueue(from cards: [Flashcard]) -> [ReviewCard] {
        Logger.debug()
        let cardsToReview = (revisionAlgorithm)
            .sort(cards)
            .prefix(numberOfCards)
        
        return cardsToReview.map((cardOrientation).buildReviewCard(from:))
    }
}
