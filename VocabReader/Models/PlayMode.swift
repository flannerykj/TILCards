//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation


struct PlayMode: OptionSet, Hashable {
    let rawValue: Int
    
    static let manualFlip = PlayMode(rawValue: 1 << 0)
    static let manualScore = PlayMode(rawValue: 1 << 1)
    
    static let manual: PlayMode = [.manualFlip, .manualScore]
    static let allAuto: PlayMode = []

    var label: String {
        switch self {
        case .manualFlip:
            "Manual Flip"
        case .manualScore:
            "Manual Score"
        case .allAuto:
            "Auto Flip & Score"
        case .manual:
            "Manual Flip & Score"
        default:
            fatalError()
        }
    }
    public static let `default`: PlayMode = .manual
    public static let allCases: [PlayMode] = [
        .manualFlip,
        .manualScore,
        .manual,
        .allAuto
    ]
}
