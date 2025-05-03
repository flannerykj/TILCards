//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData

@Observable class DeckDataManager {
    private var modelContext: ModelContext
    private let fsrs = FSRSScheduler.shortTerm.implementation

    init(modelContext: ModelContext) {
        self.modelContext = modelContext

    }

    func toggleCardIgnored(_ card: Flashcard) throws {
        card.isIgnored = !card.isIgnored
        try modelContext.save()
    }
    
    func scoreCard(_ card: Flashcard, score: FSRSRating) throws {
        let fsrsCard = card.fsrsInfo
        let reviewLog = fsrs.schedule(card: card.fsrsInfo, algorithm: FSRSAlgorithm.v5, reviewRating: score, reviewTime: Date())
        
//        let log: FSRSReviewLog = reviewLog.log
        let ratedCard: FSRSCard = reviewLog.postReviewCard
        
//        print("fj says: after creating log: ", ratedCard.due)
        let allLogs: [FSRSReviewLog] = try modelContext
            .fetch(FetchDescriptor<FlashcardReviewLog>())
            .compactMap { (reviewLog: FlashcardReviewLog) in
                reviewLog.review
            }
        card.fsrsInfo = ratedCard
        try modelContext.save()
    }
}
