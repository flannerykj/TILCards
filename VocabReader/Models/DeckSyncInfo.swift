//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData


@Model
public final class DeckSyncInfo {
    var lastSyncedAt: Date?
    var syncURLString: String = ""
    var templateID: String = ""
    
    init(syncURLString: String, template: CSVToCardTemplate) {
        self.templateID = template.rawValue
        self.syncURLString = syncURLString
    }
}
