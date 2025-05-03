//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import SwiftData


@Observable
class AppSettingsManager {
    
    @ObservationIgnored
    private let modelContext: ModelContext
    
    private(set) var settingsData: AppSettings
    
    init(modelContext: ModelContext) throws {
        self.modelContext = modelContext
        let appSettings = try modelContext.fetch(FetchDescriptor<AppSettings>())
        
        settingsData = try {
            if let existing = appSettings.first {
                return existing
            } else {
                let new = AppSettings()
                modelContext.insert(new)
                try modelContext.save()
                return new
            }
        }()
    }
}
