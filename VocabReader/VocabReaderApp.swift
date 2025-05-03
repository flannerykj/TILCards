//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import SwiftUI
import SwiftData

@main
struct VocabReaderApp: App {

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            LocalDeck.self,
            DeckSyncInfo.self,
            Flashcard.self,
            Cardface.self,
            DeckReviewConfiguration.self,
            FlashcardReviewLog.self,
            DeckSyncInfo.self
            
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView(modelContext: sharedModelContainer.mainContext)
        }
        .modelContainer(sharedModelContainer)
    }
}
