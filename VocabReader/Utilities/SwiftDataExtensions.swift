//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData

extension PersistentModel {
    var isPersisted: Bool {
        persistentModelID.storeIdentifier != nil
    }
}
