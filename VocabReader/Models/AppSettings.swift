//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData


@Model
class AppSettings {
    var uuid: UUID
    

    init() {
        self.uuid = .init()
    }
}
