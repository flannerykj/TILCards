//
//  File.swift
//  VocabApp
//
//  Created by Flannery Jefferson on 1/27/25.
//

import Foundation
import SwiftData



// Data models

@Model
public final class FlashcardReviewLog: Identifiable {
    
    @Relationship
    var card: Flashcard?
    
    var review: FSRSReviewLog?
    
    init(card: Flashcard, review: FSRSReviewLog) {
        self.card = card
        self.review = review
    }
}
