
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
public typealias FSRSCardReview = SwiftFSRS.CardReview


extension FSRSRating: @retroactive CaseIterable {
    public static var allCases: [Rating] {
        [
            .again,
            .hard,
            .good,
            .easy
        ]
    }
    
    static var maxScore: Int {
        allCases.count - 1
    }
    
    var score: Int {
        switch self {
        case .again:
            return 0
        case .hard:
            return 1
        case .good:
            return 2
        case .easy:
            return 3
        }
    }
}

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
