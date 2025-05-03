//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData


enum CardOrientation: String, CaseIterable, Hashable {
    case frontToBack
    case backToFront
    case mixed
    
    static let `default`: CardOrientation = .frontToBack

    var label: String {
        switch self {
        case .frontToBack:
            "Front-to-back"
        case .backToFront:
            "Back-to-front"
        case .mixed:
            "Mixed"
        }
    }
}
