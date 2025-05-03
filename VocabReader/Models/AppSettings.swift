//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftData


@Model
class AppSettings {
    var uuid: UUID
    
    @Relationship
    var defaultImportTemplate: CSVColumnToCardFieldsTemplate?
    
    init() {
        self.uuid = .init()
    }
}
