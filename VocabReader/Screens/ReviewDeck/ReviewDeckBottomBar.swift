//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI

struct ReviewDeckBottomBar: View {
    let state: ReviewState.CardState
    let model: ReviewDeckViewModel
    
    @Environment(GlobalAlertManager.self) var globalAlertManager

    var body: some View {
        switch state {
        case .hint:
            Text("...")
        case .awaitFlip:
            if model.reviewConfigs.playMode.contains(.manualFlip) {
                CustomButton(label: "Flip", color: .purple) {
                    model.flip()
                }
            }
        case .reveal:
            Text("...")
        case .awaitScore:
            if model.reviewConfigs.playMode.contains(.manualScore) {
                HStack(spacing: 8) {
                    ForEach(FSRSRating.allCases, id: \.rawValue) { score in
                        CustomButton(label: score.label,  color: score.color) {
                            do {
                                try model.score(score)
                            } catch {
                                globalAlertManager.error("Failed to save card score: \(error.localizedDescription)")
                            }
                        }
                    }
                    
                }
                .frame(maxWidth: .infinity)
                .background(Material.bar)
                .padding(.bottom, 20) // Add padding to stay above safe area
            }
        }
    }
}
