
//
//  Created by Flannery Jefferson on 2/2/25.
//


import SwiftUI
import SwiftData

@main
struct TILCardsApp: App {
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            LocalDeck.self,
            DeckSyncInfo.self,
            Flashcard.self,
            DeckReviewConfiguration.self,
            DeckSyncInfo.self
            
        ])
        
        var modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            let c = try ModelContainer(for: schema, configurations: [modelConfiguration])
            c.mainContext.autosaveEnabled = false
            return c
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
