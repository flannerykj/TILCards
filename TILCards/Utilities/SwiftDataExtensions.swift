
//
//  Created by Flannery Jefferson on 2/2/25.
//


import Foundation
import SwiftData

extension PersistentModel {
    var isPersisted: Bool {
        persistentModelID.storeIdentifier != nil
    }
}
