
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI


struct ReviewDashboardView: View {
    let cards: [Flashcard]
    let stats: CardStats
    let totalHeight: CGFloat = 200

    init(cards: [Flashcard]) {
        self.cards = cards
        self.stats = CardStats.computeStats(cards: cards)
    }
        
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Grade")
                    .font(.headline)
                
                if let summaryScore = stats.summaryScore {
                    Spacer()
                    
                    Text("\(Int(summaryScore))% \(stats.letterGrade(for: summaryScore))")
                        .foregroundColor(stats.color(for: summaryScore))
                        .bold()
                }
            }
        
            HStack(alignment: .bottom, spacing: 12) {
                bar(count: stats.new.count, label: "", color: .purple)
                bar(count: stats.learning.count, label: "", color: .red)
                bar(count: stats.relearning.count, label: "", color: .orange)
                bar(count: stats.review.count, label: "", color: .yellow)
                bar(count: stats.mastered.count, label: "", color: .blue)
            }
            .frame(height: totalHeight)
        }
        .padding()
    }
    
    private func bar(count: Int, label: String, color: Color) -> some View {
        let maxCount = max(stats.new.count, stats.learning.count, stats.review.count, stats.mastered.count)
        let maxBarHeight: CGFloat = totalHeight - 40 // leave space for value and label
        let scaledHeight: CGFloat = maxCount > 0 ? (CGFloat(count) / CGFloat(maxCount)) * maxBarHeight : 0
        
        return VStack {
            Text("\(count)")
                .font(.caption)
            Rectangle()
                .fill(color)
                .frame(width: 24, height: scaledHeight)
                .cornerRadius(6)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
    }
}


class CardStats {
    init(allCards: [Flashcard], new: [Flashcard], learning: [Flashcard], relearning: [Flashcard], review: [Flashcard], mastered: [Flashcard]) {
        self.allCards = allCards
        self.new = new
        self.learning = learning
        self.relearning = relearning
        self.review = review
        self.mastered = mastered
    }
    
    let allCards: [Flashcard]
    let new: [Flashcard]
    let learning: [Flashcard]
    let relearning: [Flashcard]
    let review: [Flashcard]
    let mastered: [Flashcard]
    
    private lazy var averageStability: Double = allCards.reduce(0, { acc, next in acc + next.fsrsInfo.stability }) / Double(allCards.count)
    
    lazy var overallStability: Double = {
        min(averageStability, Double(Self.targetStability)) / Double(Self.targetStability) * 100
    }()
    
    static let targetStability: Double = 60
    lazy var averageLastScore: Double = {
        let lastScores = allCards.map { card -> Double in
            let stability = card.fsrsInfo.stability
            let normalizedStability = min(stability / Double(Self.targetStability), 1.0)
            let lastScore = Double(card.lastRating?.score ?? 0) / Double(FSRSRating.maxScore)
            return lastScore * normalizedStability
        }
        return lastScores.reduce(0, +) / Double(allCards.count) * 100
    }()
    
    // Not working
    lazy var summaryScore: Double? = {
        let masteryScores = allCards.compactMap { card -> Double? in
            let elapsedDays = card.fsrsInfo.elapsedDays
            let stability = card.fsrsInfo.stability
            guard let _ = card.lastRating?.score else { return nil }

            let retrievability = exp(-elapsedDays + 0.1 / stability)
            return retrievability
        }
        guard !masteryScores.isEmpty else { return nil }

        let avg = masteryScores.reduce(0, +) / Double(allCards.count)
        return (avg * 100)
    }()
    
    func letterGrade(for score: Double) -> Character {
        switch score {
        case 90...100:
            return "A"
        case 80..<90:
            return "B"
        case 70..<80:
            return "C"
        case 60..<70:
            return "D"
        default:
            return "F"
        }
    }
    
    func color(for score: Double) -> Color {
        switch score {
        case 90...100:
            return .green
        case 80..<90:
            return .blue
        case 70..<80:
            return .yellow
        case 60..<70:
            return .orange
        default:
            return .red
        }
    }
    
    static func computeStats(cards: [Flashcard]) -> CardStats {
        var new: [Flashcard] = []
        var learning: [Flashcard] = []
        var relearning: [Flashcard] = []
        var review: [Flashcard] = []
        var mastered: [Flashcard] = []
        
        for card in cards {
            switch card.fsrsInfo.status {
            case .new:
                new.append(card)
            case .learning:
                learning.append(card)
            case .relearning:
                relearning.append(card)
            case .review:
                // Custom rule: stable cards with scheduledDays > X are "mastered"
                if card.fsrsInfo.scheduledDays > 30 && card.fsrsInfo.stability > 5.0 {
                    mastered.append(card)
                } else {
                    review.append(card)
                }
            }
        }
        
        return CardStats(allCards: cards,
                         new: new,
                         learning: learning,
                         relearning: learning,
                         review: review,
                         mastered: mastered)
    }
    
    func retrievability(stability: Double, elapsedDays: Double) -> Double {
        return exp(-elapsedDays / stability)
    }
    
    func overallFSRSScore(cards: [FSRSCard]) -> Double {
        let scores = cards.map {
            retrievability(stability: $0.stability, elapsedDays: $0.elapsedDays)
        }
        return scores.reduce(0, +) / Double(scores.count)
    }
}
