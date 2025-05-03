//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData


@Model
public final class DeckSyncInfo {
    var lastSyncedAt: Date?
    var syncURLString: String?
    
    init(syncURLString: String) {
        self.syncURLString = syncURLString
    }
}
