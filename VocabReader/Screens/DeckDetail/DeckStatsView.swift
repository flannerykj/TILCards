//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI


struct ReviewDashboardView: View {
    let cards: [Flashcard]
    let stats: CardStats
    let totalHeight: CGFloat = 200

    init(cards: [Flashcard]) {
        self.cards = cards
        self.stats = Self.computeStats(cards: cards.map { $0.fsrsInfo })
    }
        
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("Grade")
                    .font(.headline)
                Spacer()
                Text("\(completionPercent)% C")
                    .foregroundColor(.yellow)
                    .bold()
            }
            
            // Bar chart
            HStack(alignment: .bottom, spacing: 12) {
                bar(count: stats.new, label: "New", color: .purple)
                bar(count: stats.learning, label: "Learning", color: .orange)
                bar(count: stats.review, label: "Reviewing", color: .yellow)
                bar(count: stats.mastered, label: "Mastered", color: .blue)
            }
            .frame(height: totalHeight)
        }
        .padding()
    }
    
    private func bar(count: Int, label: String, color: Color) -> some View {
        let maxCount = max(stats.new, stats.learning, stats.review, stats.mastered)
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
    
    
    private var completionPercent: Int {
        guard stats.total > 0 else { return 0 }
        let reviewed = stats.total - stats.new
        return Int((Double(reviewed) / Double(stats.total)) * 100)
    }
    
    static func computeStats(cards: [FSRSCard]) -> CardStats {
        var stats = CardStats()
        
        for card in cards {
            stats.total += 1
            switch card.status {
            case .new:
                stats.new += 1
            case .learning, .relearning:
                stats.learning += 1
            case .review:
                // Custom rule: stable cards with scheduledDays > X are "mastered"
                if card.scheduledDays > 30 && card.stability > 5.0 {
                    stats.mastered += 1
                } else {
                    stats.review += 1
                }
            }
        }
        
        return stats
    }
}


struct CardStats {
    var new: Int = 0
    var learning: Int = 0
    var review: Int = 0
    var mastered: Int = 0
    var total: Int = 0
}
