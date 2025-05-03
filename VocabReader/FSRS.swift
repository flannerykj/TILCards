//
//  FSRS.swift
//  VocabApp
//
//  Created by Flannery Jefferson on 2/2/25.
//

import SwiftFSRS
import SwiftUI


public typealias FSRSCard = Card
public typealias FSRSReviewLog = ReviewLog
public typealias FSRSRating = Rating
public typealias FSRSScheduler = SchedulerType
public typealias FSRSAlgorithm = SwiftFSRS.FSRSAlgorithm

extension FSRSRating: @retroactive CaseIterable {
    public static var allCases: [Rating] {
        [
            .again,
            .hard,
            .good,
            .easy
        ]
    }
}
/*
 public struct RecordLogItem: Codable, Equatable, Hashable {
     public var card: Card
     public var log: ReviewLog
     
     public init(card: Card, log: ReviewLog) {
         self.card = card
         self.log = log
     }
 }

 public typealias RecordLog = [Rating: RecordLogItem]
 
 public struct ReviewLog: Equatable, Codable, Hashable {
     public var rating: Rating          // Rating of the review (Again, Hard, Good, Easy)
     public var state: CardState?       // State of the review (New, Learning, Review, Relearning)
     public var due: Date?              // Date of the last scheduling
     public var stability: Double?      // Memory stability during the review
     public var difficulty: Double?     // Difficulty of the card during the review
     public var elapsedDays: Double     // Number of days elapsed since the last review
     public var lastElapsedDays: Double // Number of days between the last two reviews
     public var scheduledDays: Double   // Number of days until the next review
     public var review: Date            // Date of the review

 }
 */
extension FSRSRating {
    var label: String {
        switch self {
        case .again: return "Fail"
        case .hard: return "Bad"
        case .good: return "Good"
        case .easy: return "Pass"
//        case .manual: return "Manual"
        }
    }
    
    var color: Color {
        switch self {
        case .again:
            return .red
        case .hard:
            return .orange
        case .good:
            return .blue
        case .easy:
            return .green
//        case .manual:
//            return .gray
        }
    }
}
