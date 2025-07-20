
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftUI

struct ReviewDeckBottomBar: View, ErrorPresenting {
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
                            presentingErrors {
                                try model.score(score)
                            }
                        }
                    }
                    
                }
                .frame(maxWidth: .infinity)
                .background(Material.bar)
            }
        }
    }
}
