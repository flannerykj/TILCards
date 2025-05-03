//
//  Copyright © Uber Technologies, Inc. All rights reserved.
//


import Foundation
import SwiftUI
import SwiftData

struct RootView: View {
    
    @State private var navigationManager: NavigationManager
    @State private var deckDataManager: DeckDataManager
    @State private var alertsManager: GlobalAlertManager
    
    init(modelContext: ModelContext) {
        navigationManager = NavigationManager()
        deckDataManager = DeckDataManager(modelContext: modelContext)
        alertsManager = GlobalAlertManager()
    }
    
    var body: some View {
        Group {
            NavigationStack(path: $navigationManager.path) {
                DeckListView()
                    .navigationDestination(for: NavigationDestination.self) { destination in
                        switch destination {
                        case .deckDetail(let deck):
                            DeckDetailView(deck: deck)
                        case .reviewDeck(let deck):
                            ReviewDeckView(deck: deck,
                                           reviewConfigs: deck.reviewConfigs ?? .defaults,
                                           deckDataManager: deckDataManager)
                        case .deckDetailCards(let deck):
                            CardListView(cards: deck.cards)
                        }
                    }
            }
        }
        .environment(navigationManager)
        .environment(deckDataManager)
        .environment(alertsManager)
    }
}
